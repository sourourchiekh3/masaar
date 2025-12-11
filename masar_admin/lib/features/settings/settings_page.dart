import 'package:flutter/material.dart';
import '../../auth/login_page.dart';
import '../../core/lang.dart';
import '../../data/supa.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(S.t('logout')),
        content: Text(S.t('logout_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(S.t('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(S.t('confirm')),
          ),
        ],
      ),
    );

    if (ok != true) return;

    await AuthStorage.clear();

    // ignore: use_build_context_synchronously
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Lang>(
      valueListenable: AppLang.notifier,
      builder: (_, lang, __) {
        return Scaffold(
          appBar: AppBar(title: Text(S.t('settings_title'))),
          body: ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(S.t('language')),
                subtitle: Text(
                  lang == Lang.ar ? S.t('lang_ar') : S.t('lang_en'),
                ),
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (_) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            title: Text(S.t('lang_ar')),
                            onTap: () {
                              AppLang.set(Lang.ar);
                              Navigator.of(context).pop();
                            },
                          ),
                          ListTile(
                            title: Text(S.t('lang_en')),
                            onTap: () {
                              AppLang.set(Lang.en);
                              Navigator.of(context).pop();
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: Text(
                  S.t('logout'),
                  style: const TextStyle(color: Colors.red),
                ),
                onTap: () => _logout(context),
              ),
            ],
          ),
        );
      },
    );
  }
}
