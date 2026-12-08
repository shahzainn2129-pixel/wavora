import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../widgets/bottom_nav.dart';
import 'devices_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'statistics_screen.dart';

class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = AppScope.of(context).tab;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: tab,
          children: const [HomeScreen(), DevicesScreen(), StatisticsScreen(), ProfileScreen()],
        ),
      ),
      bottomNavigationBar: const BottomNav(),
    );
  }
}
