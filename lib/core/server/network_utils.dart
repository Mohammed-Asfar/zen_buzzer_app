import 'package:network_info_plus/network_info_plus.dart';

/// Utility class for detecting the device's WiFi IP address.
class NetworkUtils {
  static final NetworkInfo _networkInfo = NetworkInfo();

  /// Returns the device's WiFi IP address, or null if unavailable.
  static Future<String?> getWifiIpAddress() async {
    try {
      final ip = await _networkInfo.getWifiIP();
      return ip;
    } catch (e) {
      return null;
    }
  }

  /// Returns the full join URL for players.
  static Future<String> getJoinUrl(int port) async {
    final ip = await getWifiIpAddress();
    if (ip != null && ip.isNotEmpty) {
      return 'http://$ip:$port';
    }
    return 'http://localhost:$port';
  }
}
