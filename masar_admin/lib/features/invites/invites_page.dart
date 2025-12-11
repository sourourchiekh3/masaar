import 'package:flutter/material.dart';
import '../../core/lang.dart';
import '../../data/supa.dart';

class InvitesPage extends StatefulWidget {
  const InvitesPage({super.key});

  @override
  State<InvitesPage> createState() => _InvitesPageState();
}

class _InvitesPageState extends State<InvitesPage> {
  final _email = TextEditingController();
  String _role = 'coach';
  bool _sending = false;

  Future<void> _sendInvite() async {
    setState(() => _sending = true);
    try {
      await api.post(
        '/admin/invites',
        data: {
          'email': _email.text.trim(),
          'role': _role, // 'coach' or 'admin'
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('invite_sent'))),
      );
      _email.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t('something_went_wrong'))),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Lang>(
      valueListenable: AppLang.notifier,
      builder: (_, __, ___) {
        return Scaffold(
          appBar: AppBar(title: Text(S.t('invites_title'))),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.t('invites_sub'),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: S.t('email'),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _role,
                  items: [
                    DropdownMenuItem(
                      value: 'coach',
                      child: Text(S.t('coach')),
                    ),
                    DropdownMenuItem(
                      value: 'admin',
                      child: Text(S.t('admin')),
                    ),
                  ],
                  onChanged: (v) => setState(() => _role = v ?? 'coach'),
                  decoration: InputDecoration(labelText: S.t('role')),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _sending ? null : _sendInvite,
                    child: _sending
                        ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                        : Text(S.t('send_invite')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
