import 'package:tarea4/firebase_options.dart';
import 'package:tarea4/providers/listeners/value_listener.dart';
import 'package:tarea4/providers/themes/light_theme_app.dart';
import 'package:tarea4/providers/themes/dark_theme_app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:tarea4/ui/screens/login_screen.dart';
import 'package:tarea4/ui/screens/main_screen.dart';

Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ValueListener.isDarkMode,
      builder: (context, value, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home: LoginScreen(),
          routes: {
            "/login": (context) => const LoginScreen(),
            "/main": (context) => const MainScreen(),
          },
          darkTheme: DarkThemeApp.theme,
          theme: LightThemeApp.theme,
          themeMode: ThemeMode.system,
        );
      }
    );
  }
}
