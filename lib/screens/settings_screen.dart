import 'package:flutter/material.dart';

import '../widgets/bottom_nav.dart';
import '../widgets/common.dart';
import '../state/app_state.dart';
import 'info_screen.dart';
import 'router_info.dart';

const appVersion = '1.2.0';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    Widget admin(IconData icon, String title) =>
        MenuRow(icon: icon, title: title, subtitle: 'Opens router page', onTap: () => openRouterPage(context));
    Widget page(IconData icon, String title, Widget target) =>
        MenuRow(icon: icon, title: title, onTap: () => push(context, target));

    return Scaffold(
      bottomNavigationBar: const BottomNav(),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const PageHeader(title: 'Settings'),
          const SizedBox(height: 12),
          admin(Icons.wifi, 'WiFi Name & Password'),
          admin(Icons.router_outlined, 'Router Settings'),
          admin(Icons.system_update_outlined, 'Update Firmware'),
          const MenuRow(
              icon: Icons.notifications_none,
              title: 'Notifications',
              subtitle: 'Not available in this version',
              trailing: SizedBox()),
          page(Icons.lan_outlined, 'Network Information', const RouterInfoScreen()),
          page(
              Icons.privacy_tip_outlined,
              'Privacy Settings',
              const InfoScreen('Privacy', {
                'Storage': 'Your data stays encrypted on this phone.',
                'Internet': 'Only the speed test contacts an outside server (Cloudflare).',
              })),
          MenuRow(
            icon: Icons.delete_outline,
            title: 'Delete saved data',
            onTap: () async {
              await state.clearData();
              if (context.mounted) toast(context, 'Saved data deleted.');
            },
          ),
          page(Icons.info_outline, 'About App',
              const InfoScreen('About App', {'WAVORA': 'SMART NETWORK. SIMPLE CONTROL.'})),
          const MenuRow(icon: Icons.tag, title: 'App Version', trailing: Text(appVersion, style: mutedStyle)),
        ]),
      ),
    );
  }
}
