import 'package:flutter/material.dart';
import 'api.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Session.load();
  runApp(const TrioApp());
}

class TrioApp extends StatelessWidget {
  const TrioApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Trio',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: Session.token == null ? const LoginScreen() : const HomeShell(),
      );
}
