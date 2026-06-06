import 'dart:io';

// Returns the base URL for the backend depending on the running platform.
String getServerUrl() {
  // Android emulator (AVD) must use 10.0.2.2 to reach host localhost
  try {
    if (Platform.isAndroid) return 'http://10.0.2.2:3000';
  } catch (_) {
    // If Platform is unavailable for some reason, fallthrough to localhost
  }
  // Default for iOS simulator, desktop, and development web served from same machine
  return 'http://127.0.0.1:3000';
}
