import 'dart:io';

class NetworkHelper {
  // Method to detect if running on emulator
  static bool get isEmulator {
    // Check if running on emulator by looking at device characteristics
    return Platform.isAndroid &&
        (Platform.environment['ANDROID_EMULATOR'] == 'true' ||
            Platform.environment['FLUTTER_TEST'] == 'true');
  }

  // Method to get the correct base URL
  static String getBaseUrl() {
    if (isEmulator) {
      return 'http://10.0.2.2:8080/api';
    } else {
      // For physical devices, use your computer's IP
      // You need to replace this with your actual IP address
      return 'http://192.168.1.100:8080/api'; // Change this IP!
    }
  }

  // Method to test connectivity
  static Future<bool> testConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }
}