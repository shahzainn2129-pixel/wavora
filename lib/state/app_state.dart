import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/platform_network.dart';
import '../data/secret_store.dart';
import '../data/speed_test.dart';
import '../domain/models.dart';
import '../domain/usage_log.dart';

class AppState extends ChangeNotifier {
  AppState(this.network, this.secrets);

  final NetworkService network;
  final SecretStore secrets;

  WifiInfo? wifi;
  List<Device> devices = [];
  List<SavedRouter> routers = [];
  List<SpeedResult> history = [];
  final usage = UsageLog();
  final Map<String, List<dynamic>> _labels = {}; // ip -> [name, type index]
  String userName = 'Your name';
  String? routerHint;
  String? speedError;
  String? publicIp, server;
  int weeks = 1;
  int tab = 0;
  bool loading = false, scanning = false, testing = false;
  double live = 0;
  String phase = '';

  int get onlineCount => devices.where((d) => d.online).length;
  SpeedResult? get lastSpeed => history.isEmpty ? null : history.last;

  SavedRouter? get currentSaved {
    for (final r in routers) {
      if (r.ip == wifi?.gateway) return r;
    }
    return null;
  }

  Future<void> start() async {
    await _restore();
    try {
      await network.askPermission();
    } catch (_) {
      // The app still works without the WiFi name.
    }
    await refresh();
    await scan();
  }

  Future<void> _restore() async {
    try {
      final raw = await secrets.read('data');
      if (raw == null) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      userName = json['user'] as String;
      routers = [for (final r in json['routers'] as List) SavedRouter(r['ip'] as String, r['name'] as String)];
      history = [
        for (final h in json['history'] as List) SpeedResult.fromJson(h as List)
      ];
      usage.restore(json['usage'] as Map<String, dynamic>);
      (json['labels'] as Map<String, dynamic>).forEach((k, v) => _labels[k] = v as List);
    } catch (_) {
      // Unreadable data: start fresh.
    }
  }

  Future<void> _save() => secrets.write(
        'data',
        jsonEncode({
          'user': userName,
          'routers': routers,
          'history': history,
          'usage': usage,
          'labels': _labels,
        }),
      );

  Future<void> refresh() async {
    loading = true;
    notifyListeners();
    try {
      final previous = wifi?.gateway;
      wifi = await network.wifi();
      if (wifi?.gateway != previous) {
        devices = [];
        routerHint = null;
        final gateway = wifi?.gateway;
        if (gateway != null) routerHint = await network.identifyRouter(gateway);
      }
      final counters = await network.traffic();
      if (counters != null) {
        usage.add(counters.$1, counters.$2, DateTime.now());
        await _save();
      }
    } catch (_) {
      wifi = null;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> scan() async {
    final ip = wifi?.ip;
    if (ip == null || scanning) return;
    scanning = true;
    notifyListeners();
    try {
      final found = await network.scan(ip, wifi?.gateway);
      final seen = {for (final d in found) d.ip};
      devices = [
        for (final d in found) _labelled(d),
        for (final d in devices)
          if (!seen.contains(d.ip)) d.copyWith(online: false),
      ];
    } finally {
      scanning = false;
      notifyListeners();
    }
  }

  Device _labelled(Device d) {
    final label = _labels[d.ip];
    return label == null ? d : d.copyWith(name: label[0] as String, type: DeviceType.values[label[1] as int]);
  }

  Future<void> labelDevice(String ip, String name, DeviceType type) async {
    _labels[ip] = [name, type.index];
    devices = [for (final d in devices) d.ip == ip ? d.copyWith(name: name, type: type) : d];
    notifyListeners();
    await _save();
  }

  Future<void> runSpeedTest() async {
    if (testing) return;
    testing = true;
    speedError = null;
    void progress(double v) {
      live = v;
      notifyListeners();
    }

    try {
      final test = SpeedTest();
      phase = 'Checking ping…';
      progress(0);
      final (ip, colo) = await test.connectionInfo();
      publicIp = ip;
      server = colo;
      final (ping, jitter) = await test.latency();
      final loss = await test.packetLoss();
      phase = 'Testing download…';
      progress(0);
      final down = await test.download(progress);
      phase = 'Testing upload…';
      progress(0);
      final up = await test.upload(progress);
      history = [...history, SpeedResult(DateTime.now(), down, up, ping: ping, jitter: jitter, loss: loss)];
      if (history.length > 30) history = history.sublist(history.length - 30);
      await _save();
    } catch (_) {
      speedError = 'Speed test failed. Check your internet and try again.';
    }
    testing = false;
    notifyListeners();
    await refresh();
  }

  /// Saves a router only if something answers at [ip].
  Future<bool> addRouter(String ip, String name, String password) async {
    if (!await network.reachable(ip)) return false;
    routers = [...routers.where((r) => r.ip != ip), SavedRouter(ip, name)];
    if (password.isNotEmpty) await secrets.write('pw_$ip', password);
    await _save();
    notifyListeners();
    return true;
  }

  Future<void> removeRouter(String ip) async {
    routers = [...routers.where((r) => r.ip != ip)];
    await secrets.write('pw_$ip', '');
    await _save();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    history = [];
    notifyListeners();
    await _save();
  }

  void setWeeks(int value) {
    weeks = value;
    notifyListeners();
  }

  void setTab(int value) {
    tab = value;
    notifyListeners();
  }

  Future<void> rename(String value) async {
    userName = value;
    notifyListeners();
    await _save();
  }

  Future<void> clearData() async {
    await secrets.clear();
    routers = [];
    history = [];
    _labels.clear();
    usage.days.clear();
    userName = 'Your name';
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
