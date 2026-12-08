import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import '../domain/models.dart';

/// Everything that touches the phone or the network.
abstract class NetworkService {
  Future<WifiInfo?> wifi();
  Future<(int, int)?> traffic();
  Future<void> askPermission();
  Future<void> open(String url);
  Future<void> share(String text);
  Future<List<Device>> scan(String ownIp, String? gateway);
  Future<bool> reachable(String ip);
  Future<bool> portOpen(String ip, int port);
  Future<String?> identifyRouter(String ip);
}

class PlatformNetwork implements NetworkService {
  static const _channel = MethodChannel('wavora/device');

  @override
  Future<WifiInfo?> wifi() async {
    final m = await _channel.invokeMapMethod<String, Object?>('wifi');
    if (m == null) return null;
    return WifiInfo(
      ssid: m['ssid'] as String?,
      rssi: m['rssi'] as int,
      linkSpeed: m['linkSpeed'] as int,
      frequency: m['frequency'] as int,
      ip: m['ip'] as String?,
      gateway: m['gateway'] as String?,
      security: m['security'] as int,
    );
  }

  @override
  Future<(int, int)?> traffic() async {
    final m = await _channel.invokeMapMethod<String, int>('traffic');
    return m == null ? null : (m['rx']!, m['tx']!);
  }

  @override
  Future<void> askPermission() => _channel.invokeMethod('askPermission');

  @override
  Future<void> open(String url) => _channel.invokeMethod('open', url);

  @override
  Future<void> share(String text) => _channel.invokeMethod('share', text);

  @override
  Future<bool> portOpen(String ip, int port) async {
    try {
      final socket = await Socket.connect(ip, port, timeout: const Duration(milliseconds: 700));
      socket.destroy();
      return true;
    } on SocketException {
      return false;
    }
  }

  @override
  Future<bool> reachable(String ip) async {
    try {
      final ping = await Process.run('/system/bin/ping', ['-c', '1', '-W', '1', ip]);
      if (ping.exitCode == 0) return true;
    } on ProcessException {
      // Fall back to TCP below.
    }
    final results = await Future.wait([for (final p in [80, 443, 53, 22, 8008, 62078]) portOpen(ip, p)]);
    return results.contains(true);
  }

  /// Checks the 254 addresses of the phone's /24 network.
  @override
  Future<List<Device>> scan(String ownIp, String? gateway) async {
    final base = ownIp.substring(0, ownIp.lastIndexOf('.'));
    final found = <Device>[];
    for (var start = 1; start < 255; start += 32) {
      await Future.wait([
        for (var i = start; i < start + 32 && i < 255; i++)
          () async {
            final ip = '$base.$i';
            if (ip == ownIp) {
              found.add(Device(ip: ip, name: 'This phone', type: DeviceType.phone));
            } else if (ip == gateway) {
              found.add(Device(ip: ip, name: 'Router', type: DeviceType.router));
            } else if (await reachable(ip)) {
              found.add(Device(ip: ip, name: await _hostName(ip), type: DeviceType.other));
            }
          }(),
      ]);
    }
    int last(Device d) => int.parse(d.ip.split('.').last);
    return found..sort((a, b) => last(a).compareTo(last(b)));
  }

  Future<String> _hostName(String ip) async {
    try {
      final result = await InternetAddress(ip).reverse().timeout(const Duration(seconds: 1));
      if (result.host != ip) return result.host;
    } catch (_) {
      // Many devices publish no name.
    }
    return 'Unknown device';
  }

  /// Reads the admin page title / server header as a brand hint.
  @override
  Future<String?> identifyRouter(String ip) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
    try {
      final request = await client.getUrl(Uri.parse('http://$ip/'));
      final response = await request.close().timeout(const Duration(seconds: 4));
      final body = await response
          .transform(const Utf8Decoder(allowMalformed: true))
          .join()
          .timeout(const Duration(seconds: 4));
      final title = RegExp(r'<title[^>]*>([^<]*)</title>', caseSensitive: false).firstMatch(body)?.group(1)?.trim();
      final server = response.headers.value('server');
      final hints = [if (title != null && title.isNotEmpty) title, if (server != null) server];
      return hints.isEmpty ? null : hints.join(' • ');
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}
