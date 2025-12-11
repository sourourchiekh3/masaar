import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'backend/backend.dart';
import 'backend/token_store.dart';
import 'core/app_state.dart';
import 'boot_splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // يقرى ملف الـ ENV من سطر الأوامر: --dart-define=ENV=.env
  await dotenv.load(
    fileName: const String.fromEnvironment('ENV', defaultValue: '.env'),
  );
  Backend.init(
    baseUrl: '${dotenv.env['API_BASE_URL']?.trim()}/api',
    getToken: () => TokenStore.read(),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BootSplash(),
    );
  }
}
