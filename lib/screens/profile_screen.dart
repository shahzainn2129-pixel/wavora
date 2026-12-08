import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/validators.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/form_dialog.dart';
import 'info_screen.dart';
import 'security_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    Widget page(IconData icon, String title, Widget target) =>
        MenuRow(icon: icon, title: title, onTap: () => push(context, target));

    return Column(children: [
      const PageHeader(title: 'Profile'),
      Expanded(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: AppColors.soft,
              child: Icon(Icons.person, size: 52, color: AppColors.ink),
            ),
          ),
          const SizedBox(height: 10),
          Text(state.userName, style: titleStyle, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          MenuRow(
            icon: Icons.edit_outlined,
            title: 'Edit name',
            onTap: () async {
              final result = await showFormDialog(
                  context, 'Your name', [FormSpec('Name', state.userName, Validators.name)]);
              if (result != null) await state.rename(result.first.trim());
            },
          ),
          page(Icons.shield_outlined, 'Security', const SecurityScreen()),
          page(Icons.settings_outlined, 'Settings', const SettingsScreen()),
          page(
              Icons.help_outline,
              'Help & Support',
              const InfoScreen('Help & Support', {
                'Add a router': 'Tap the black + button, then Scan Device.',
                'WiFi name missing': 'Allow location permission and turn GPS on.',
              })),
          page(
              Icons.privacy_tip_outlined,
              'Privacy',
              const InfoScreen('Privacy', {'Your data': 'Stored only on this phone.'})),
          page(
              Icons.info_outline,
              'App information',
              const InfoScreen('WAVORA', {'Version': appVersion, 'Cost': 'Free'})),
        ]),
      ),
    ]);
  }
}
