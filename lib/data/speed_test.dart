import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Real throughput test against Cloudflare's free public speed endpoints.
/// Data is capped so one run uses at most about 85 MB.
class SpeedTest {
  static const _host = 'speed.cloudflare.com';
  static const _limit = Duration(seconds: 8);

  /// Median round-trip time and jitter (ms) over a reused HTTPS connection.
  Future<(double, double)> latency() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final samples = <double>[];
      for (var i = 0; i < 11; i++) {
        final watch = Stopwatch()..start();
        final request = await client.getUrl(Uri.https(_host, '/__down', {'bytes': '0'}));
        final response = await request.close().timeout(_limit);
        await response.drain<void>();
        // The first request includes connection setup, so skip it.
        if (i > 0) samples.add(watch.elapsedMicroseconds / 1000);
      }
      return summarize(samples);
    } finally {
      client.close(force: true);
    }
  }

  static (double, double) summarize(List<double> samples) {
    var change = 0.0;
    for (var i = 1; i < samples.length; i++) {
      change += (samples[i] - samples[i - 1]).abs();
    }
    final sorted = [...samples]..sort();
    return (sorted[sorted.length ~/ 2], samples.length < 2 ? 0 : change / (samples.length - 1));
  }

  /// Percentage of lost pings, or null when the network blocks ping.
  Future<double?> packetLoss() async {
    try {
      final result = await Process.run('/system/bin/ping', ['-c', '20', '-i', '0.2', '-W', '1', '1.1.1.1'])
          .timeout(const Duration(seconds: 12));
      final match = RegExp(r'([\d.]+)% packet loss').firstMatch('${result.stdout}');
      final loss = match == null ? null : double.tryParse(match.group(1)!);
      return loss == 100 ? null : loss;
    } catch (_) {
      return null;
    }
  }

  /// Public IP and the test server's location code.
  Future<(String?, String?)> connectionInfo() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final request = await client.getUrl(Uri.https(_host, '/cdn-cgi/trace'));
      final response = await request.close().timeout(_limit);
      final body = await response.transform(utf8.decoder).join().timeout(_limit);
      final values = {
        for (final line in body.split('\n'))
          if (line.contains('=')) line.split('=').first: line.split('=').last
      };
      return (values['ip'], values['colo']);
    } catch (_) {
      return (null, null);
    } finally {
      client.close(force: true);
    }
  }

  Future<double> download(void Function(double) progress) => _run(progress, 60 * 1000000, (client, add) async {
        final request = await client.getUrl(Uri.https(_host, '/__down', {'bytes': '5000000'}));
        final response = await request.close();
        if (response.statusCode != 200) throw const HttpException('Speed server refused the test');
        await for (final chunk in response) {
          if (!add(chunk.length)) break;
        }
      });

  Future<double> upload(void Function(double) progress) {
    final data = Uint8List(500000);
    return _run(progress, 25 * 1000000, (client, add) async {
      final request = await client.postUrl(Uri.https(_host, '/__up'));
      request.contentLength = data.length;
      request.add(data);
      final response = await request.close();
      await response.drain<void>();
      if (response.statusCode != 200) throw const HttpException('Speed server refused the test');
      add(data.length);
    });
  }

  Future<double> _run(
    void Function(double) progress,
    int cap,
    Future<void> Function(HttpClient, bool Function(int)) transfer,
  ) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    final watch = Stopwatch()..start();
    var bytes = 0;
    var micros = 0;
    Object? failure;
    double mbps(int time) => time == 0 ? 0 : bytes * 8 / time;
    bool running() => watch.elapsed < _limit && bytes < cap;
    bool add(int n) {
      bytes += n;
      micros = watch.elapsedMicroseconds;
      return running();
    }

    final timer = Timer.periodic(const Duration(milliseconds: 300), (_) => progress(mbps(watch.elapsedMicroseconds)));
    try {
      await Future.wait([
        for (var i = 0; i < 4; i++)
          () async {
            try {
              while (running()) {
                await transfer(client, add);
              }
            } catch (e) {
              failure = e;
            }
          }(),
      ]).timeout(_limit + const Duration(seconds: 12));
    } on TimeoutException catch (e) {
      failure = e;
    } finally {
      timer.cancel();
      client.close(force: true);
    }
    if (bytes == 0) throw failure ?? const SocketException('No data transferred');
    return mbps(micros);
  }
}
