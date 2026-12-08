import 'package:flutter/material.dart';

import 'app.dart';
import 'data/platform_network.dart';
import 'data/secret_store.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final state = AppState(PlatformNetwork(), SecureSecretStore())..start();
  runApp(WavoraApp(state: state));
}
