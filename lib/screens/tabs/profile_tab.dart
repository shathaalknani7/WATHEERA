import 'package:material_ui/material_ui.dart';

import '../../app_state.dart';
import '../../models/watheera_models.dart';
import '../../widgets/common.dart';

/// Profile tab: language, sound alerts, automatic start, sync, privacy,
/// log out and delete account.
class ProfileTab extends StatefulWidget {
  final int? score;
  final List<Map<String, dynamic>> trips;
  final Future<void> Function() onLogout;
  final VoidCallback onDeleted;
  final Future<void> Function() onSynced;

  const ProfileTab({
    super.key,
    required this.score,
    required this.trips,
    required this.onLogout,
    required this.onDeleted,
    required this.onSynced,
  });

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  bool _syncing = false;

  int get _pending =>
      widget.trips.where((t) => t['sync_status'] != 'synced').length;

  Future<void> _syncNow() async {
    final app = AppState.instance;
    setState(() => _syncing = true);
    try {
      await app.sync.syncPending();
      await widget.onSynced();
    } catch (e) {
      if (mounted) showMessage(context, '${app.t('error')}: $e', error: true);
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  void _showPrivacy() {
    final app = AppState.instance;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(app.t('privacyTitle'),
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            for (final k in ['privacy1', 'privacy2', 'privacy3'])
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 3),
                      child: Icon(Icons.check_circle,
                          size: 18, color: AppColors.primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(app.t(k),
                            style: const TextStyle(height: 1.5))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete() async {
    final app = AppState.instance;
    final user = app.currentUser;
    if (user == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(app.t('deleteAccount')),
        content: Text(app.t('deleteConfirm')),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(app.t('cancel'))),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.alert),
            child: Text(app.t('delete')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await app.auth.deleteAccount(user);
      app.currentUser = null;
      widget.onDeleted();
    } catch (e) {
      if (mounted) showMessage(context, '${app.t('error')}: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    final user = app.currentUser;
    final name = user?.fullName ?? '';
    final initial = name.isEmpty ? 'و' : name.substring(0, 1);
    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        Container(
          decoration: const BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(initial,
                        style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        Text(user?.mobileNumber ?? '',
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                                fontSize: 14, color: AppColors.mint)),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0x14FFFFFF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(widget.score == null ? '--' : '${widget.score}',
                            style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                        Text(app.t('myScore'),
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.mint)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              FadeSlideIn(
                child: _Group(children: [
                  _Row(
                    icon: Icons.language,
                    label: app.t('languageLabel'),
                    trailing: SegmentedButton<Language>(
                      showSelectedIcon: false,
                      style: SegmentedButton.styleFrom(
                        selectedBackgroundColor: AppColors.ink,
                        selectedForegroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                      ),
                      segments: const [
                        ButtonSegment(
                            value: Language.arabic, label: Text('العربية')),
                        ButtonSegment(
                            value: Language.english, label: Text('English')),
                      ],
                      selected: {app.language.value},
                      onSelectionChanged: (s) => app.setLanguage(s.first),
                    ),
                  ),
                  _Row(
                    icon: Icons.volume_up_outlined,
                    label: app.t('soundAlerts'),
                    trailing: Switch(
                      value: user?.soundAlertsOn ?? true,
                      activeTrackColor: AppColors.primary,
                      onChanged: user == null
                          ? null
                          : (v) => setState(() => user.setSoundAlerts(v)),
                    ),
                  ),
                  _Row(
                    icon: Icons.directions_car_outlined,
                    label: app.t('autoStart'),
                    trailing: Switch(
                      value: app.autoStartOn,
                      activeTrackColor: AppColors.primary,
                      onChanged: (v) => setState(() => app.autoStartOn = v),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                delay: const Duration(milliseconds: 120),
                child: _Group(children: [
                  _Row(
                    icon: _pending == 0
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_upload_outlined,
                    iconColor:
                        _pending == 0 ? AppColors.success : AppColors.warning,
                    label: app.t('sync'),
                    subtitle: _pending == 0
                        ? app.t('syncAllDone')
                        : '$_pending ${app.t('syncPending')}',
                    trailing: _pending == 0
                        ? null
                        : TextButton(
                            onPressed: _syncing ? null : _syncNow,
                            child: _syncing
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2))
                                : Text(app.t('syncNow')),
                          ),
                  ),
                ]),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                delay: const Duration(milliseconds: 240),
                child: _Group(children: [
                  _Row(
                    icon: Icons.shield_outlined,
                    label: app.t('privacyTitle'),
                    onTap: _showPrivacy,
                    trailing: const Icon(Icons.chevron_right,
                        color: AppColors.muted),
                  ),
                  _Row(
                    icon: Icons.logout,
                    label: app.t('logout'),
                    onTap: widget.onLogout,
                    trailing: const Icon(Icons.chevron_right,
                        color: AppColors.muted),
                  ),
                  _Row(
                    icon: Icons.delete_outline,
                    iconColor: AppColors.alert,
                    label: app.t('deleteAccount'),
                    labelColor: AppColors.alert,
                    onTap: _delete,
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              Text(app.t('version'),
                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(const Divider(height: 1, indent: 52, color: Color(0xFFEDF1EF)));
      }
      items.add(children[i]);
    }
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Column(children: items),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color iconColor;
  final Color labelColor;

  const _Row({
    required this.icon,
    required this.label,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor = AppColors.primary,
    this.labelColor = AppColors.text,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(fontSize: 15, color: labelColor)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
