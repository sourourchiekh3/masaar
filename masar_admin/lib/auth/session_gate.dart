import 'package:flutter/material.dart';

import '../core/push_notifications.dart';
import '../data/supa.dart'; // AuthStorage

class SessionGate extends StatefulWidget {
  final Widget child;
  const SessionGate({super.key, required this.child});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  bool _loading = true;
  bool _allowed = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _goToLogin() async {
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/login');
  }

  Future<void> _check() async {
    // On lit le token + rôle stockés au login
    final token = await AuthStorage.getToken();
    final role  = await AuthStorage.getRole();

    if (!mounted) return;

    // Pas connecté
    if (token == null || token.isEmpty || role == null) {
      setState(() {
        _loading = false;
        _allowed = false;
      });
      await _goToLogin();
      return;
    }

    final allowed = role == 'admin' || role == 'coach';

    if (!allowed) {
      await AuthStorage.clear();
      setState(() {
        _loading = false;
        _allowed = false;
      });
      await _goToLogin();
      return;
    }

    // connecté + rôle OK
    setState(() {
      _loading = false;
      _allowed = true;
    });

    // Enregistrer le token FCM pour cet user
    await PushNotifications.registerTokenToBackend();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_allowed) {
      // on est en train de rediriger vers /login
      return const SizedBox.shrink();
    }

    return widget.child;
  }
}
