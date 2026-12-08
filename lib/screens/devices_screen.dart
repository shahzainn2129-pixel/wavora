import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/validators.dart';
import '../domain/models.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/form_dialog.dart';
import 'router_info.dart';

IconData deviceIcon(DeviceType type) => switch (type) {
      DeviceType.phone => Icons.smartphone_outlined,
      DeviceType.laptop => Icons.laptop_mac_outlined,
      DeviceType.tv => Icons.tv_outlined,
      DeviceType.console => Icons.sports_esports_outlined,
      DeviceType.tablet => Icons.tablet_mac_outlined,
      DeviceType.router => Icons.router_outlined,
      DeviceType.other => Icons.devices_other_outlined,
    };

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final query = _query.toLowerCase();
    final shown = state.devices.where((d) => d.name.toLowerCase().contains(query) || d.ip.contains(query));
    final online = state.onlineCount;

    return Column(children: [
      PageHeader(
        title: 'Connected Devices',
        subtitle: Text('${state.devices.length} found • $online online • ${state.devices.length - online} offline',
            style: mutedStyle),
        trailing: CircleButton(
          icon: Icons.refresh,
          label: 'Scan again',
          onTap: () async {
            await state.refresh();
            await state.scan();
          },
        ),
      ),
      SizedBox(height: 2, child: state.scanning ? const LinearProgressIndicator() : null),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(hintText: 'Search devices', prefixIcon: Icon(Icons.search)),
        ),
      ),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 12), children: [
          if (shown.isEmpty)
            Text(
              state.scanning ? 'Scanning your network…' : 'No devices. Connect to WiFi and tap refresh.',
              style: mutedStyle,
              textAlign: TextAlign.center,
            ),
          for (final d in shown)
            MenuRow(
              icon: deviceIcon(d.type),
              title: d.name,
              subtitle: '${d.ip} • ${d.online ? 'Online' : 'Offline'}',
              onTap: () => push(context, DeviceDetailsScreen(ip: d.ip)),
            ),
          const Text('Sleeping or protected devices may not answer the scan.',
              style: mutedStyle, textAlign: TextAlign.center),
        ]),
      ),
    ]);
  }
}

class DeviceDetailsScreen extends StatelessWidget {
  const DeviceDetailsScreen({super.key, required this.ip});
  final String ip;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final matches = state.devices.where((d) => d.ip == ip);
    if (matches.isEmpty) {
      return const Scaffold(body: SafeArea(child: PageHeader(title: 'Device unavailable')));
    }
    final device = matches.first;

    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const PageHeader(title: 'Device Details'),
          Icon(deviceIcon(device.type), size: 96),
          const SizedBox(height: 12),
          Text(device.name, style: titleStyle, textAlign: TextAlign.center),
          Text('${device.ip} • ${device.online ? 'Online' : 'Offline'}',
              style: mutedStyle, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          MenuRow(
            icon: Icons.edit_outlined,
            title: 'Rename device',
            onTap: () async {
              final result = await showFormDialog(
                  context, 'Rename device', [FormSpec('Name', device.name, Validators.name)]);
              if (result != null) await state.labelDevice(ip, result.first.trim(), device.type);
            },
          ),
          MenuRow(
            icon: Icons.category_outlined,
            title: 'Device type',
            subtitle: 'Tap to change',
            trailing: Icon(deviceIcon(device.type), color: AppColors.grey),
            onTap: () => state.labelDevice(
                ip, device.name, DeviceType.values[(device.type.index + 1) % DeviceType.values.length]),
          ),
          MenuRow(
            icon: Icons.block,
            title: 'Block / unblock',
            subtitle: 'Not supported by the app for this router. Opens router page.',
            onTap: () => openRouterPage(context),
          ),
        ]),
      ),
    );
  }
}
