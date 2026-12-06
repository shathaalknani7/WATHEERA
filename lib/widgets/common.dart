import 'package:material_ui/material_ui.dart';

import '../app_state.dart';

/// Rebuilds its child when the language changes.
class LangBuilder extends StatelessWidget {
  final WidgetBuilder builder;
  const LangBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: AppState.instance.language,
      builder: (context, _, __) => builder(context),
    );
  }
}

/// Switches the whole app between Arabic and English.
class LanguageButton extends StatelessWidget {
  const LanguageButton({super.key});

  // Listens to the language itself: screens build it with `const`, and a
  // const widget is not rebuilt when its parent rebuilds.
  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return LangBuilder(
      builder: (context) => TextButton.icon(
        onPressed: app.toggleLanguage,
        icon: const Icon(Icons.language, color: AppColors.primary),
        label: Text(app.t('language'),
            style: const TextStyle(color: AppColors.primary)),
      ),
    );
  }
}

/// The WATHEERA logo text with the tagline.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    // Listens to the language itself (built with `const` on the login screen).
    return LangBuilder(builder: (context) => Column(
      children: [
        const Icon(Icons.shield_outlined, size: 64, color: AppColors.primary),
        const SizedBox(height: 8),
        Text(app.t('appName'),
            style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: AppColors.primary)),
        const SizedBox(height: 4),
        Text(app.t('tagline'),
            style: TextStyle(fontSize: 15, color: Colors.grey.shade700)),
      ],
    ));
  }
}

void showMessage(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(text),
    backgroundColor: error ? AppColors.alert : AppColors.dark,
  ));
}

/// A rounded card with an icon, a value and a label (trip screens).
class StatTile extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const StatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.light,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
          ],
        ),
      ),
    );
  }
}
