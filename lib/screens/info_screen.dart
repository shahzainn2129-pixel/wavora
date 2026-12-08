import 'package:flutter/material.dart';

import '../widgets/common.dart';

/// Read-only label/value page used by several menu entries.
class InfoScreen extends StatelessWidget {
  const InfoScreen(this.title, this.rows, {super.key});
  final String title;
  final Map<String, String> rows;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          PageHeader(title: title),
          const SizedBox(height: 16),
          for (final row in rows.entries)
            SoftCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(row.key, style: mutedStyle),
                const SizedBox(height: 4),
                Text(row.value, style: strongStyle),
              ]),
            ),
        ]),
      ),
    );
  }
}
