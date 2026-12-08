import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import 'router_info.dart';
import 'security_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _menu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      builder: (sheet) {
        Widget row(IconData icon, String title, Widget page) => MenuRow(
              icon: icon,
              title: title,
              onTap: () {
                Navigator.pop(sheet);
                push(context, page);
              },
            );
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              row(Icons.shield_outlined, 'Security', const SecurityScreen()),
              row(Icons.settings_outlined, 'Settings', const SettingsScreen()),
            ]),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final wifi = state.wifi;
    final today = state.usage.on(DateTime.now());
    final downs = [for (final h in state.history) h.download];
    final ups = [for (final h in state.history) h.upload];

    Widget speed(IconData icon, String label, double? value, List<double> trend) => Expanded(
          child: SoftCard(
            onTap: () => state.setTab(2),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, size: 18),
              const SizedBox(height: 8),
              Text(value == null ? '— Mbps' : '${value.toStringAsFixed(1)} Mbps', style: titleStyle),
              Text(label, style: mutedStyle),
              const SizedBox(height: 8),
              Sparkline(points: trend),
            ]),
          ),
        );

    return Column(children: [
      PageHeader(
        title: 'My Wifi Routers',
        subtitle: Text('Saved ${state.routers.length}', style: mutedStyle),
        leading: CircleButton(icon: Icons.grid_view_outlined, label: 'Menu', onTap: () => _menu(context)),
        trailing: CircleButton(icon: Icons.refresh, label: 'Refresh', onTap: state.refresh),
      ),
      SizedBox(height: 2, child: state.loading ? const LinearProgressIndicator() : null),
      Expanded(
        child: RefreshIndicator(
          onRefresh: state.refresh,
          child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 16), children: [
            SizedBox(
              height: 240,
              child: Opacity(
                opacity: wifi == null ? 0.35 : 1,
                child: Image.asset('assets/images/router_main.png'),
              ),
            ),
            Text(state.currentSaved?.name ?? wifi?.ssid ?? (wifi == null ? 'No WiFi' : 'WiFi network'),
                style: titleStyle),
            const SizedBox(height: 4),
            Row(children: [
              Icon(Icons.circle, size: 8, color: wifi == null ? AppColors.faint : AppColors.online),
              const SizedBox(width: 6),
              Text(
                wifi == null ? 'Connect to WiFi, then refresh' : 'Connected • ${wifi.strength} (${wifi.rssi} dBm)',
                style: mutedStyle,
              ),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              speed(Icons.arrow_downward, 'Download', state.lastSpeed?.download, downs),
              const SizedBox(width: 12),
              speed(Icons.arrow_upward, 'Upload', state.lastSpeed?.upload, ups),
            ]),
            MenuRow(
              icon: Icons.router_outlined,
              title: 'Router information',
              subtitle: wifi?.gateway ?? 'Not available',
              onTap: () => push(context, const RouterInfoScreen()),
            ),
            MenuRow(
              icon: Icons.devices_outlined,
              title: state.scanning ? 'Scanning devices…' : '${state.onlineCount} devices found',
              onTap: () => state.setTab(1),
            ),
            MenuRow(
              icon: Icons.data_usage,
              title: '${((today[0] + today[1]) / 1e6).toStringAsFixed(0)} MB today',
              subtitle: "This phone's WiFi data",
              onTap: () => state.setTab(2),
            ),
          ]),
        ),
      ),
    ]);
  }
}
