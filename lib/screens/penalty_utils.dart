/// Points a cancellation adds, based on time left before the appointment.
/// Only call this for appointments that were already APPROVED.
int calculateCancellationPenalty(DateTime appointmentAt, {DateTime? now}) {
  final DateTime currentTime = now ?? DateTime.now();
  final Duration remaining = appointmentAt.difference(currentTime);

  if (remaining.inHours >= 24) return 0;
  if (remaining.inHours >= 12) return 1;
  if (remaining.inHours >= 6) return 2;
  if (remaining.inHours >= 2) return 3;
  return 5;
}

/// Points added when the salon marks an appointment as a no-show.
const int noShowPenalty = 8;

const int firstBlockThresholdPoints = 8;   // 8–14  -> 7 day block
const int secondBlockThresholdPoints = 15; // 15+   -> 30 day block

/// Returns the date the user should be blocked until, given their NEW total,
/// or null if this total doesn't trigger a block (0–7 points).
DateTime? calculateBlockedUntil(int totalPoints, {DateTime? now}) {
  final DateTime currentTime = now ?? DateTime.now();
  if (totalPoints >= secondBlockThresholdPoints) {
    return currentTime.add(const Duration(days: 30));
  }
  if (totalPoints >= firstBlockThresholdPoints) {
    return currentTime.add(const Duration(days: 7));
  }
  return null;
}