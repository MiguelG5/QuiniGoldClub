import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:temp_pickwin/deposit_screen.dart';
import 'firebase_options.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'home_screen.dart';
import 'perfil_screen.dart';
import 'admin_upload_screen.dart';
import 'quinielas_usuario_screen.dart';
import 'resultados_screen.dart';
import 'ranking_screen.dart';
import 'pagos_screen.dart';
import 'QuinielasParticipantesScreen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa Firebase
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print("✅ Firebase inicializado correctamente.");
  } catch (e) {
    print("❌ Error inicializando Firebase: $e");
  }

  // Inicializa App Check en modo de PRODUCCIÓN (Play Integrity para Android)
  try {
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.debug,
      webProvider: null,
    );
    print("✅ App Check activado en modo PRODUCCIÓN.");
  } catch (e) {
    print("❌ Error activando App Check: $e");
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PickWin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Color(0xFFB28735)),
        scaffoldBackgroundColor: Colors.black,
      ),
      home: const LoginScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/profile': (context) => const PerfilScreen(),
        '/admin_upload': (context) => const AdminUploadScreen(),
        '/quinielasusuario': (context) => const QuinielasUsuarioScreen(),
        '/resultados': (context) => const ResultadosScreen(),
        '/ranking': (context) => const RankingScreen(),
        '/deposit': (context) => DepositScreen(),
        '/pagos': (context) => const PagosScreen(),
        '/quinielas': (context) => const QuinielasParticipantesScreen(),
      },
    );
  }
}
