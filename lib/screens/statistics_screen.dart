import 'dart:math';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import '../widgets/gauge.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final last = state.lastSpeed;
    final shown = state.testing ? state.live : (last?.download ?? 0);
    final gaugeMax = [60.0, 120.0, 300.0, 600.0].firstWhere((m) => shown <= m, orElse: () => 1200);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day, 12);
    final weekly = state.weeks == 1;
    final buckets = <List<DateTime>>[
      if (weekly)
        for (var i = 1; i <= 7; i++) [today.add(Duration(days: i - today.weekday))]
      else
        for (var w = 3; w >= 0; w--) [for (var d = 0; d < 7; d++) today.subtract(Duration(days: w * 7 + d))],
    ];
    int sum(List<DateTime> days, int i) => days.fold(0, (a, d) => a + state.usage.on(d)[i]);
    final values = [for (final b in buckets) (sum(b, 0) + sum(b, 1)) / 1e6];
    final down = buckets.fold<int>(0, (a, b) => a + sum(b, 0));
    final up = buckets.fold<int>(0, (a, b) => a + sum(b, 1));

    return Column(children: [
      PageHeader(
        title: 'Wifi Statistics',
        subtitle: Text(state.currentSaved?.name ?? state.wifi?.ssid ?? 'Internet speed', style: mutedStyle),
        leading: CircleButton(icon: Icons.arrow_back, label: 'Back', onTap: () => state.setTab(0)),
      ),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 20), children: [
          SpeedGauge(value: min(shown, gaugeMax), max: gaugeMax),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            Text('Download: ${last?.download.toStringAsFixed(1) ?? '—'} Mbps', style: mutedStyle),
            Text('Upload: ${last?.upload.toStringAsFixed(1) ?? '—'} Mbps', style: mutedStyle),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _Metric('Ping', last?.ping, 'ms'),
            _Metric('Jitter', last?.jitter, 'ms'),
            _Metric('Loss', last?.loss, '%'),
          ]),
          const SizedBox(height: 4),
          PrimaryButton(label: 'Start speed test', busy: state.testing, onPressed: state.runSpeedTest),
          const SizedBox(height: 8),
          Text(
            state.testing ? state.phase : state.speedError ?? 'Real test via Cloudflare. Uses up to about 85 MB.',
            style: mutedStyle,
            textAlign: TextAlign.center,
          ),
          if (last != null) ...[
            const SizedBox(height: 16),
            MenuRow(
              icon: Icons.ondemand_video_outlined,
              title: 'Video: ${last.videoQuality}',
              subtitle: 'Estimate from download speed',
              trailing: const SizedBox(),
            ),
            if (state.publicIp != null)
              MenuRow(
                icon: Icons.dns_outlined,
                title: 'Server: Cloudflare ${state.server ?? ''}',
                subtitle: 'Your public IP: ${state.publicIp}',
                trailing: const SizedBox(),
              ),
            MenuRow(
              icon: Icons.share_outlined,
              title: 'Share result',
              onTap: () => state.network.share('WAVORA speed test\n'
                  'Download: ${last.download.toStringAsFixed(1)} Mbps\n'
                  'Upload: ${last.upload.toStringAsFixed(1)} Mbps\n'
                  'Ping: ${last.ping?.round() ?? '—'} ms'),
            ),
          ],
          const SizedBox(height: 24),
          Row(children: [
            const Expanded(child: Text('Usage Statistics', style: titleStyle)),
            for (final (value, label) in const [(1, 'Weekly'), (4, 'Monthly')])
              TextButton(
                onPressed: () => state.setWeeks(value),
                child: Text(label,
                    style: TextStyle(color: state.weeks == value ? AppColors.ink : AppColors.faint)),
              ),
          ]),
          UsageBarChart(
            values: values,
            labels: weekly
                ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                : const ['W1', 'W2', 'W3', 'W4'],
            highlight: weekly ? today.weekday - 1 : 3,
            unit: 'MB',
          ),
          const SizedBox(height: 8),
          Text('Download ${(down / 1e6).toStringAsFixed(0)} MB • Upload ${(up / 1e6).toStringAsFixed(0)} MB',
              style: strongStyle),
          const Text(
            "This phone's WiFi only, collected from first install. Per-device usage needs router support.",
            style: mutedStyle,
          ),
          const SizedBox(height: 20),
          Row(children: [
            const Expanded(child: Text('Speed test history', style: strongStyle)),
            if (state.history.isNotEmpty) TextButton(onPressed: state.clearHistory, child: const Text('Clear')),
          ]),
          const SizedBox(height: 12),
          if (state.history.isEmpty) const Text('No tests yet.', style: mutedStyle),
          for (final h in state.history.reversed.take(10))
            MenuRow(
              icon: Icons.speed,
              title: '↓ ${h.download.toStringAsFixed(1)}   ↑ ${h.upload.toStringAsFixed(1)} Mbps',
              subtitle: '${h.time.day}/${h.time.month}  ${h.time.hour}:${h.time.minute.toString().padLeft(2, '0')}'
                  '${h.ping == null ? '' : '  •  ping ${h.ping!.round()} ms'}',
              trailing: const SizedBox(),
            ),
        ]),
      ),
    ]);
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, this.unit);
  final String label, unit;
  final double? value;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Column(children: [
          Text(value == null ? '—' : '${value!.round()} $unit', style: strongStyle),
          Text(label, style: mutedStyle),
          const SizedBox(height: 12),
        ]),
      );
}
