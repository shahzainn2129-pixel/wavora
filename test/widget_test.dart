import 'package:flutter_test/flutter_test.dart';
import 'package:wavora/core/validators.dart';
import 'package:wavora/data/speed_test.dart';
import 'package:wavora/domain/models.dart';
import 'package:wavora/domain/usage_log.dart';

void main() {
  test('router address must be local', () {
    expect(Validators.routerIp('192.168.1.1'), isNull);
    expect(Validators.routerIp('8.8.8.8'), isNotNull);
    expect(Validators.routerIp('hello'), isNotNull);
  });

  test('ping summary and old history entries', () {
    expect(SpeedTest.summarize([10, 20, 12]), (12.0, 9.0));
    expect(SpeedResult.fromJson([0, 5, 2]).ping, isNull);
  });

  test('usage counts differences and survives a reboot', () {
    final log = UsageLog();
    final day = DateTime(2026, 1, 1);
    log.add(100, 10, day);
    log.add(150, 30, day);
    log.add(20, 5, day);
    expect(log.on(day), [70, 25]);
  });
}
