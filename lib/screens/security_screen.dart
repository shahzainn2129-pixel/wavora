import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/common.dart';
import 'router_info.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  /// Null while checking or when not connected.
  List<(String, String, bool)>? _checks;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    final state = AppScope.of(context);
    setState(() => _checks = null);
    await state.refresh();
    final wifi = state.wifi;
    final gateway = wifi?.gateway;
    if (wifi == null || gateway == null) return;
    final ports = await Future.wait([
      state.network.portOpen(gateway, 23),
      state.network.portOpen(gateway, 21),
      state.network.portOpen(gateway, 443),
    ]);
    if (!mounted) return;
    setState(() => _checks = [
          if (wifi.security >= 0) ('WiFi encryption', wifi.securityName, wifi.security > 1),
          ('Telnet on router', ports[0] ? 'Open: turn it off' : 'Closed', !ports[0]),
          ('FTP on router', ports[1] ? 'Open: turn it off if unused' : 'Closed', !ports[1]),
          ('Secure admin page (HTTPS)', ports[2] ? 'Available' : 'Not available', ports[2]),
        ]);
  }

  @override
  Widget build(BuildContext context) {
    final checks = _checks;
    final issues = checks?.where((c) => !c.$3).length ?? 0;
    final title = checks == null
        ? (AppScope.of(context).wifi == null ? 'Not connected' : 'Checking…')
        : issues == 0
            ? 'Basic checks passed'
            : '$issues item(s) to review';

    return Scaffold(
      bottomNavigationBar: const BottomNav(),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          PageHeader(
              title: 'Security',
              trailing: CircleButton(icon: Icons.refresh, label: 'Check again', onTap: _run)),
          const Center(
            child: Stack(alignment: Alignment.center, children: [
              Icon(Icons.shield, size: 130, color: AppColors.ink),
              Icon(Icons.lock_outline, size: 46, color: AppColors.white),
            ]),
          ),
          const SizedBox(height: 8),
          Text(title, style: titleStyle, textAlign: TextAlign.center),
          const Text('These checks do not prove a network is fully secure.',
              style: mutedStyle, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          for (final c in checks ?? const <(String, String, bool)>[])
            MenuRow(
              icon: c.$3 ? Icons.check_circle_outline : Icons.error_outline,
              title: c.$1,
              subtitle: c.$2,
              trailing: const SizedBox(),
            ),
          for (final (icon, name) in const [
            (Icons.local_fire_department_outlined, 'Firewall'),
            (Icons.family_restroom, 'Parental Control'),
            (Icons.wifi_tethering, 'Guest Network'),
            (Icons.block, 'Blocked Devices'),
            (Icons.password, 'Password Security'),
          ])
            MenuRow(
              icon: icon,
              title: name,
              subtitle: 'Manage on router page',
              onTap: () => openRouterPage(context),
            ),
        ]),
      ),
    );
  }
}
