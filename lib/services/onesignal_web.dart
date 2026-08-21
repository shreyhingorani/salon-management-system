@JS()
library;

import 'dart:js_interop';

@JS('oneSignalLogin')
external void _oneSignalLogin(JSString uid);

@JS('oneSignalLogout')
external void _oneSignalLogout();

@JS('oneSignalRequestPermission')
external JSPromise<JSBoolean> _oneSignalRequestPermission();

@JS('oneSignalNotificationsPermission')
external JSPromise<JSBoolean> _oneSignalNotificationsPermission();

@JS('oneSignalPushSubscriptionStatus')
external JSPromise<JSBoolean> _oneSignalPushSubscriptionStatus();

void webOneSignalLogin(String uid) {
  _oneSignalLogin(uid.toJS);
}

void webOneSignalLogout() {
  _oneSignalLogout();
}

Future<bool> webOneSignalRequestPermission() async {
  final result = await _oneSignalRequestPermission().toDart;
  return result.toDart;
}

Future<bool> webOneSignalNotificationsPermission() async {
  final result = await _oneSignalNotificationsPermission().toDart;
  return result.toDart;
}

Future<bool> webOneSignalPushSubscriptionStatus() async {
  final result = await _oneSignalPushSubscriptionStatus().toDart;
  return result.toDart;
}
