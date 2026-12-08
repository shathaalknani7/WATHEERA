import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../services/auth_service.dart';
import '../widgets/common.dart';
import 'consent_screen.dart';

/// UC-01 Register Account, step 1 of 4 (PB-01).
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
  bool _hidden = true;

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
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            children: [
              const StepHeader(step: 1),
              const SizedBox(height: 28),
              FadeSlideIn(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(app.t('register'),
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(app.t('createSub'),
                        style: const TextStyle(
                            fontSize: 15, color: AppColors.muted)),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _name,
                      decoration: InputDecoration(
                        labelText: app.t('fullName'),
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _mobile,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: app.t('mobile'),
                        hintText: app.t('mobileHint'),
                        prefixIcon: const Icon(Icons.phone_iphone),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _password,
                      obscureText: _hidden,
                      decoration: InputDecoration(
                        labelText: app.t('password'),
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: app.t('password'),
                          onPressed: () => setState(() => _hidden = !_hidden),
                          icon: Icon(_hidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                        ),
                      ),
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      child: _error == null
                          ? const SizedBox(width: double.infinity)
                          : Container(
                              margin: const EdgeInsets.only(top: 14),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFDECEA),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline,
                                      color: AppColors.alert, size: 20),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(_error!,
                                        style: const TextStyle(
                                            color: AppColors.alert)),
                                  ),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(height: 26),
                    ElevatedButton(
                        onPressed: _continue, child: Text(app.t('continue'))),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(app.t('haveAccount')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
