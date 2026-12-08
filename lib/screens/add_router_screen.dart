import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/validators.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class AddRouterScreen extends StatefulWidget {
  const AddRouterScreen({super.key});

  @override
  State<AddRouterScreen> createState() => _AddRouterScreenState();
}

class _AddRouterScreenState extends State<AddRouterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(text: 'My Wifi Router');
  final _ip = TextEditingController();
  final _password = TextEditingController();
  final _nameFocus = FocusNode();
  bool _hidden = true, _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _ip.dispose();
    _password.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    final state = AppScope.of(context);
    await state.refresh();
    if (!mounted) return;
    final gateway = state.wifi?.gateway;
    if (gateway == null) return toast(context, 'No router found. Connect to WiFi first.');
    _ip.text = gateway;
    toast(context, 'Router found at $gateway');
  }

  Future<void> _connect() async {
    final nameError = Validators.name(_name.text);
    if (nameError != null) return toast(context, nameError);
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    var ok = false;
    try {
      ok = await AppScope.of(context).addRouter(_ip.text.trim(), _name.text.trim(), _password.text);
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: AppColors.white,
        icon: Icon(ok ? Icons.check_circle_outline : Icons.error_outline, size: 48),
        title: Text(ok ? 'Router saved' : 'No answer'),
        content: Text(
          ok
              ? 'The address answered. The password is stored on this phone but not checked with the router.'
              : 'Nothing answered at this address. Check that you are on that WiFi.',
          textAlign: TextAlign.center,
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('OK'))],
      ),
    );
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Form(
            key: _form,
            child: Column(children: [
              const PageHeader(title: 'Add Router'),
              SizedBox(
                height: 220,
                child: Stack(alignment: Alignment.center, children: [
                  Image.asset('assets/images/router_front.png', height: 200),
                  Positioned(
                    bottom: 0,
                    child: IconButton.filled(tooltip: 'Scan', onPressed: _scan, icon: const Icon(Icons.add)),
                  ),
                ]),
              ),
              TextFormField(
                controller: _name,
                focusNode: _nameFocus,
                textAlign: TextAlign.center,
                style: titleStyle,
                decoration: InputDecoration(
                  suffixIcon: IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18), onPressed: _nameFocus.requestFocus),
                ),
              ),
              TextFormField(
                controller: _ip,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: Validators.routerIp,
                decoration: const InputDecoration(hintText: 'Router IP address'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                obscureText: _hidden,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(
                  hintText: 'Admin password (optional)',
                  suffixIcon: IconButton(
                    icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(label: 'Connect To Device', busy: _busy, onPressed: _connect),
              TextButton.icon(
                  onPressed: _scan, icon: const Icon(Icons.wifi_find_outlined), label: const Text('Scan Device')),
              for (final r in state.routers)
                MenuRow(
                  icon: Icons.router_outlined,
                  title: r.name,
                  subtitle: r.ip,
                  trailing: IconButton(
                    tooltip: 'Remove',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => state.removeRouter(r.ip),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
