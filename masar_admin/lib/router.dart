import 'package:go_router/go_router.dart';
import 'package:flutter/widgets.dart';
import 'features/home/admin_welcome.dart';
import 'auth/login_page.dart';    // إن وُجدت

final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, __) => const AdminWelcomePage()),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()), // أو صفحة مؤقتة
  ],
);
