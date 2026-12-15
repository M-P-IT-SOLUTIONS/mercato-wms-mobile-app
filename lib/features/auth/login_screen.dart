import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/app_services.dart';
import '../../app/auth_service.dart';
import '../../ui/formatting.dart';

/// Login to an Open Mercato server, or try the app on demo data.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _url;
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final services = context.read<AppServices>();
    _url = TextEditingController(
      text: services.auth.session?.baseUrl ?? services.config.defaultBaseUrl,
    );
    _email.text = services.auth.session?.email ?? '';
  }

  @override
  void dispose() {
    _url.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    final services = context.read<AppServices>();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await services.auth.login(
        baseUrl: _url.text,
        email: _email.text,
        password: _password.text,
      );
      await services.onLoggedIn();
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _demo() async {
    final services = context.read<AppServices>();
    await services.auth.startDemo();
    await services.onLoggedIn();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final services = context.read<AppServices>();
    final hasQueue = services.auth.session != null;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.warehouse_outlined,
                      size: 64,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'WMS Mobile',
                      style: theme.textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      'Magazyn offline-first dla Open Mercato',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    TextFormField(
                      controller: _url,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Adres serwera',
                        prefixIcon: Icon(Icons.dns_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Podaj adres serwera'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      autofillHints: const [AutofillHints.username],
                      decoration: const InputDecoration(
                        labelText: 'E-mail',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) => (v == null || !v.contains('@'))
                          ? 'Podaj poprawny e-mail'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      autofillHints: const [AutofillHints.password],
                      decoration: InputDecoration(
                        labelText: 'Hasło',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure ? Icons.visibility : Icons.visibility_off,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Podaj hasło' : null,
                      onFieldSubmitted: (_) => _login(),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _busy ? null : _login,
                      child: _busy
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Zaloguj'),
                    ),
                    if (hasQueue)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          'Zmiany zapisane na urządzeniu zostaną wysłane po zalogowaniu.',
                          style: theme.textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _demo,
                      icon: const Icon(Icons.science_outlined),
                      label: const Text('Wypróbuj na danych demo'),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tryb demo działa bez serwera, na przykładowym magazynie.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: () => showSnack(
                        context,
                        'Emulator Androida widzi komputer pod adresem 10.0.2.2.',
                      ),
                      child: const Text('Jaki adres wpisać?'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
