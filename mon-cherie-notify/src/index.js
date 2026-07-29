/**
 * Mon Chérie — notification proxy (Cloudflare Worker)
 *
 * The Flutter apps never talk to OneSignal directly and never carry the
 * OneSignal REST API key. Instead they POST here with:
 *   { idToken, appointmentId, action }
 * where action is one of: "created" | "approved" | "rejected" | "rescheduling"
 *
 * This Worker re-reads the appointment doc from Firestore USING THE
 * CALLER'S OWN Firebase ID token, so your existing firestore.rules do all
 * the authorization work. If the doc's real status doesn't match the
 * claimed action, nothing is sent. There is no generic "send anything"
 * endpoint — only these four fixed, pre-written messages.
 *
 * Required secrets (set with `wrangler secret put <NAME>`):
 *   FIREBASE_PROJECT_ID     e.g. "mon-cherie-12345"
 *   ONESIGNAL_APP_ID
 *   ONESIGNAL_REST_API_KEY
 *   ADMIN_EXTERNAL_ID       the salon admin's Firebase Auth uid
 */

export default {
  async fetch(request, env) {
    if (request.method !== 'POST') {
      return new Response('Method not allowed', { status: 405 });
    }

    let body;
    try {
      body = await request.json();
    } catch {
      return new Response('Invalid JSON', { status: 400 });
    }

    const { idToken, appointmentId, action } = body;
    const validActions = ['created', 'approved', 'rejected', 'rescheduling', 'cancelled'];

    if (!idToken || !appointmentId || !validActions.includes(action)) {
      return new Response('Missing or invalid fields', { status: 400 });
    }

    // 1. Read the appointment doc AS the caller. Firestore itself enforces
    //    your firestore.rules here — if the token is invalid, expired, or
    //    the caller isn't allowed to see this doc, this request fails.
    const firestoreUrl =
      `https://firestore.googleapis.com/v1/projects/${env.FIREBASE_PROJECT_ID}` +
      `/databases/(default)/documents/appointments/${appointmentId}`;

    const docRes = await fetch(firestoreUrl, {
      headers: { Authorization: `Bearer ${idToken}` },
    });

    if (!docRes.ok) {
      return new Response('Not authorized', { status: 403 });
    }

    const doc = await docRes.json();
    const fields = doc.fields || {};
    const status = fields.status?.stringValue;
    const userId = fields.userId?.stringValue;

    // 2. The claimed action must match the appointment's REAL status.
    //    Only an admin can ever set status to approved/rejected/
    //    rescheduling (enforced in firestore.rules), so a matching status
    //    here is proof the action genuinely happened server-side already.
    const expectedStatus = {
      created: 'pending',
      approved: 'approved',
      rejected: 'rejected',
      rescheduling: 'rescheduling',
      cancelled: 'cancelled',
    }[action];

    if (status !== expectedStatus) {
      return new Response('Status mismatch — refusing to notify', { status: 409 });
    }

    // "cancelled" only ever notifies the admin for a cancellation of an
    // appointment that had already been approved — matches the exact
    // Firestore rule path that sets cancelledFromStatus: 'approved'.
    if (action === 'cancelled' && fields.cancelledFromStatus?.stringValue !== 'approved') {
      return new Response('Not an approved-then-cancelled appointment', { status: 409 });
    }

    // 3. Work out who gets notified and what the fixed message says.
    let targetExternalId;
    let heading;
    let content;

    if (action === 'created' || action === 'cancelled') {
      targetExternalId = env.ADMIN_EXTERNAL_ID;
      heading = action === 'created' ? 'New Appointment Request' : 'Appointment Cancelled';
      content = action === 'created'
        ? 'A customer has requested a new appointment.'
        : 'An approved appointment was cancelled by the customer.';
    } else {
      targetExternalId = userId;
      if (action === 'approved') {
        heading = 'Appointment Approved';
        content = 'Your appointment has been approved!';
      } else if (action === 'rejected') {
        heading = 'Appointment Update';
        content = 'Your appointment request was not accepted.';
      } else {
        heading = 'Reschedule Requested';
        content = 'The salon has asked you to pick a new time.';
      }
    }

    if (!targetExternalId) {
      return new Response('No target for notification', { status: 400 });
    }

    // 4. Send via OneSignal — the only place the REST API key ever lives.
    const oneSignalRes = await fetch('https://api.onesignal.com/notifications', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Key ${env.ONESIGNAL_REST_API_KEY}`,
      },
      body: JSON.stringify({
        app_id: env.ONESIGNAL_APP_ID,
        target_channel: 'push',
        include_aliases: { external_id: [targetExternalId] },
        headings: { en: heading },
        contents: { en: content },
        data: { type: action, appointmentId },
      }),
    });

    if (!oneSignalRes.ok) {
      const errText = await oneSignalRes.text();
      return new Response(`OneSignal error: ${errText}`, { status: 502 });
    }

    return new Response('OK', { status: 200 });
  },
};