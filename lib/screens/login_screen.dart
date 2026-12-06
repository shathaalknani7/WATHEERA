import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../widgets/common.dart';
import 'home_screen.dart';
import 'register_screen.dart';

/// UC-02 Log In (PB-01).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _mobile = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  Future<void> _login() async {
    final app = AppState.instance;
    if (!app.firebaseReady) {
      showMessage(context, app.t('firebaseMissing'), error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final user = await app.auth.login(_mobile.text, _password.text);
      app.currentUser = user;
      app.language.value = user.language;
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()));
    } catch (e) {
      if (mounted) showMessage(context, '${app.t('error')}: $e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return LangBuilder(
      builder: (context) => Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: LanguageButton()),
              const SizedBox(height: 24),
              const BrandHeader(),
              const SizedBox(height: 40),
              Text(app.t('login'),
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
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
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _busy ? null : _login,
                child: _busy
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(app.t('login')),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const RegisterScreen())),
                child: Text(app.t('noAccount'),
                    style: const TextStyle(color: AppColors.primary)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
