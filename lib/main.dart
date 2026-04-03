import 'package:provider/provider.dart';
import 'package:tarea4/firebase_options.dart';
import 'package:tarea4/providers/cart.dart';
import 'package:tarea4/providers/category.dart';
//import 'package:tarea4/providers/listeners/value_listener.dart';
import 'package:tarea4/providers/themes/light_theme_app.dart';
import 'package:tarea4/providers/themes/dark_theme_app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:tarea4/ui/screens/login_screen.dart';
import 'package:tarea4/ui/screens/main_screen.dart';
import 'package:tarea4/services/notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initialize();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization caught: $e');
  }

  runApp(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
      ],
      child: const MyApp(),
    )
  );
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const LoginScreen(),
      routes: {
        "/login": (context) => const LoginScreen(),
        "/main": (context) => const MainScreen(),
      },
      darkTheme: DarkThemeApp.theme,
      theme: LightThemeApp.theme,
      themeMode: ThemeMode.system,
    );
  }
}
