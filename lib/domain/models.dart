enum DeviceType { phone, laptop, tv, console, tablet, router, other }

class WifiInfo {
  const WifiInfo({this.ssid, required this.rssi, required this.linkSpeed, required this.frequency, this.ip, this.gateway, this.security = -1});
  final String? ssid, ip, gateway;
  final int rssi, linkSpeed, frequency, security;

  String get band => frequency >= 5925 ? '6 GHz' : (frequency >= 4900 ? '5 GHz' : '2.4 GHz');

  String get strength => rssi >= -55
      ? 'Excellent'
      : rssi >= -67
          ? 'Good'
          : rssi >= -75
              ? 'Fair'
              : 'Weak';

  /// Values of Android's WifiInfo.SECURITY_TYPE_* constants (Android 12+).
  String get securityName => switch (security) {
        0 => 'Open (no password)',
        1 => 'WEP (unsafe)',
        2 => 'WPA/WPA2 Personal',
        3 || 9 => 'Enterprise',
        4 => 'WPA3 Personal',
        6 => 'Enhanced Open',
        _ => 'Not reported by this phone',
      };
}

class Device {
  const Device({required this.ip, required this.name, required this.type, this.online = true});
  final String ip, name;
  final DeviceType type;
  final bool online;

  Device copyWith({String? name, DeviceType? type, bool? online}) =>
      Device(ip: ip, name: name ?? this.name, type: type ?? this.type, online: online ?? this.online);
}

class SavedRouter {
  const SavedRouter(this.ip, this.name);
  final String ip, name;

  Map<String, String> toJson() => {'ip': ip, 'name': name};
}

class SpeedResult {
  const SpeedResult(this.time, this.download, this.upload);
  final DateTime time;
  final double download, upload; // Mbps

  List<Object> toJson() => [time.millisecondsSinceEpoch, download, upload];
}
