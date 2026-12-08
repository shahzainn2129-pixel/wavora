import 'package:flutter/material.dart';

import '../domain/router_adapter.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

Future<void> openRouterPage(BuildContext context) async {
  final state = AppScope.of(context);
  final gateway = state.wifi?.gateway;
  if (gateway == null) return toast(context, 'Connect to your WiFi first.');
  try {
    await state.network.open('http://$gateway/');
  } catch (_) {
    if (context.mounted) toast(context, 'Could not open a browser.');
  }
}

class RouterInfoScreen extends StatelessWidget {
  const RouterInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final wifi = state.wifi;
    Widget info(IconData icon, String label, String? value) =>
        MenuRow(icon: icon, title: value ?? 'Not available', subtitle: label, trailing: const SizedBox());

    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const PageHeader(title: 'Router Information'),
          const SizedBox(height: 16),
          info(Icons.wifi, 'WiFi name (needs location permission and GPS on)', wifi?.ssid),
          info(Icons.router_outlined, 'Router address', wifi?.gateway),
          info(Icons.smartphone_outlined, "This phone's address", wifi?.ip),
          info(Icons.network_wifi, 'Signal', wifi == null ? null : '${wifi.rssi} dBm • ${wifi.strength}'),
          info(Icons.speed, 'Link speed (phone to router)', wifi == null ? null : '${wifi.linkSpeed} Mbps'),
          info(Icons.settings_input_antenna, 'Band', wifi?.band),
          info(Icons.info_outline, 'Brand hint from admin page', state.routerHint),
          info(Icons.extension_outlined, 'App management support',
              wifi?.gateway == null ? null : adapterFor(wifi!.gateway!).label),
          PrimaryButton(label: 'Open router admin page', onPressed: () => openRouterPage(context)),
        ]),
      ),
    );
  }
}
