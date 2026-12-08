import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../screens/add_router_screen.dart';
import '../state/app_state.dart';
import 'common.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    Widget item(int index, IconData icon, IconData active, String label) => Expanded(
          child: IconButton(
            tooltip: label,
            icon: Icon(state.tab == index ? active : icon,
                color: state.tab == index ? AppColors.ink : AppColors.faint),
            onPressed: () {
              state.setTab(index);
              Navigator.of(context).popUntil((r) => r.isFirst);
            },
          ),
        );

    return Material(
      color: AppColors.white,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 76,
          child: Row(children: [
            item(0, Icons.home_outlined, Icons.home, 'Home'),
            item(1, Icons.devices_outlined, Icons.devices, 'Devices'),
            Expanded(
              child: Center(
                child: Tooltip(
                  message: 'Add',
                  child: Material(
                    color: AppColors.ink,
                    shape: const CircleBorder(),
                    elevation: 4,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => push(context, const AddRouterScreen()),
                      child: const SizedBox(
                          width: 58, height: 58, child: Icon(Icons.add, color: AppColors.white, size: 28)),
                    ),
                  ),
                ),
              ),
            ),
            item(2, Icons.insert_chart_outlined, Icons.insert_chart, 'Statistics'),
            item(3, Icons.person_outline, Icons.person, 'Profile'),
          ]),
        ),
      ),
    );
  }
}

