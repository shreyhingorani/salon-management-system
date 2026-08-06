@JS()
library;

import 'dart:js_interop';

@JS('oneSignalLogin')
external void _oneSignalLogin(JSString uid);

@JS('oneSignalLogout')
external void _oneSignalLogout();

@JS('oneSignalRequestPermission')
external void _oneSignalRequestPermission();

void webOneSignalLogin(String uid) {
  _oneSignalLogin(uid.toJS);
}

void webOneSignalLogout() {
  _oneSignalLogout();
}

void webOneSignalRequestPermission() {
  _oneSignalRequestPermission();
}