import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'consent_screen.dart';

/// UC-01 Register Account, step 1 of 3 (PB-01).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _mobile = TextEditingController();
  final _password = TextEditingController();
  String? _error;

  void _continue() {
    final error = AuthService.validateRegistration(
      fullName: _name.text,
      mobile: _mobile.text,
      password: _password.text,
    );
    setState(() => _error = error);
    if (error != null) return;
    final app = AppState.instance;
    app.pendingName = _name.text.trim();
    app.pendingMobile = _mobile.text.trim();
    app.pendingPassword = _password.text;
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ConsentScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return LangBuilder(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: Text(app.t('register')),
          actions: const [LanguageButton()],
        ),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextField(
              controller: _name,
              decoration: InputDecoration(
                labelText: app.t('fullName'),
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _mobile,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: app.t('mobile'),
                hintText: app.t('mobileHint'),
                prefixIcon: const Icon(Icons.phone_iphone),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: InputDecoration(
                labelText: app.t('password'),
                prefixIcon: const Icon(Icons.lock_outline),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: AppColors.alert)),
            ],
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _continue, child: Text(app.t('continue'))),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(app.t('haveAccount'),
                  style: const TextStyle(color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }
}
