import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/common.dart';
import 'shell_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(children: [
            Expanded(child: Image.asset('assets/images/logo.png')),
            const Text('WAVORA', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: 6)),
            const Text('SMART NETWORK. SIMPLE CONTROL.', style: TextStyle(color: AppColors.grey)),
            const Spacer(),
            const Text('Connect • Control • Secure', style: strongStyle),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Get Started',
              onPressed: () => Navigator.of(context)
                  .pushReplacement(MaterialPageRoute<void>(builder: (_) => const ShellScreen())),
            ),
          ]),
        ),
      ),
    );
  }
}
