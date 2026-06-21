import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:workmanager/workmanager.dart';

import 'features/home/presentation/views/main_menu_page.dart';
import 'features/usuarios/presentation/providers/auth_provider.dart';
import 'features/usuarios/presentation/views/login_page.dart';
import 'features/alertas/presentation/providers/notificacion_service.dart';
import 'features/alertas/presentation/providers/notificacion_agendador.dart';
import 'firebase_options.dart';
import 'core/theme/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  bool isFirebaseInitialized = false;
  String errorMessage = '';

  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    isFirebaseInitialized = true;
    _seedAdminUser();
  } catch (e) {
    errorMessage = e.toString();
  }

  if (isFirebaseInitialized) {
    try {
      await initNotifications();
      await Workmanager().initialize(notificacionCallbackDispatcher);
      await registerPeriodicTask();
    } catch (_) {}
  }
  
  runApp(
    ProviderScope(
      child: isFirebaseInitialized 
          ? const CMMSApp() 
          : FirebaseErrorApp(error: errorMessage),
    ),
  );
}

void _seedAdminUser() async {
  try {
    final firestore = FirebaseFirestore.instance;
    final query = await firestore
        .collection('usuarios')
        .where('usuario', isEqualTo: 'admin')
        .get();

    if (query.docs.isEmpty) {
      await firestore.collection('usuarios').add({
        'usuario': 'admin',
        'contrasena': '1234',
        'idEmpresa': <String>[],
        'idSucursal': <String>[],
        'permisos': ['ADMIN'],
      });
      debugPrint('Admin user seeded successfully');
    }
  } catch (e) {
    debugPrint('Error seeding admin user: $e');
  }
}

class CMMSApp extends ConsumerWidget {
  const CMMSApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final currentUser = ref.watch(currentUserProvider);

    return MaterialApp(
      title: 'CMMS Activos',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary:     Color(0xFF005FB8),
          onPrimary:   Color(0xFFFFFFFF),
          secondary:   Color(0xFF005FB8),
          onSecondary: Color(0xFFFFFFFF),
          error:       Color(0xFFC42B1C),
          onError:     Color(0xFFFFFFFF),
          surface:     Color(0xFFFFFFFF),
          onSurface:   Color(0xFF1A1A1A),
        ),
        scaffoldBackgroundColor: const Color(0xFFF3F3F3),
        useMaterial3: true,
        textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFFFFF),
          foregroundColor: Color(0xFF1A1A1A),
          elevation: 0,
          scrolledUnderElevation: 1,
          centerTitle: false,
          iconTheme: IconThemeData(color: Color(0xFF1A1A1A)),
          titleTextStyle: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0,
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFFFFFFFF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4.0),
            side: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
          ),
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
        dividerTheme: const DividerThemeData(
          color: Color(0xFFE0E0E0),
          thickness: 1,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: false,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: Color(0xFFCCCCCC)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: Color(0xFFCCCCCC)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: Color(0xFF005FB8), width: 2),
          ),
          labelStyle: const TextStyle(color: Color(0xFF555555)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF005FB8),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF005FB8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF005FB8),
          foregroundColor: Colors.white,
          elevation: 1,
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return const Color(0xFF005FB8);
            return Colors.transparent;
          }),
        ),
        chipTheme: const ChipThemeData(
          selectedColor: Color(0xFFCCE4F7),
          backgroundColor: Color(0xFFF0F0F0),
          labelStyle: TextStyle(fontSize: 13),
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: const ColorScheme(
          brightness: Brightness.dark,
          primary:     Color(0xFF4CC2FF),
          onPrimary:   Color(0xFF003352),
          secondary:   Color(0xFF4CC2FF),
          onSecondary: Color(0xFF003352),
          error:       Color(0xFFFF99A4),
          onError:     Color(0xFF5C0010),
          surface:     Color(0xFF272727),
          onSurface:   Color(0xFFE8E8E8),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF1C1C1C),
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF272727),
          foregroundColor: Color(0xFFE8E8E8),
          elevation: 0,
          scrolledUnderElevation: 1,
          centerTitle: false,
          iconTheme: IconThemeData(color: Color(0xFFE8E8E8)),
          titleTextStyle: TextStyle(
            color: Color(0xFFE8E8E8),
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF272727),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4.0),
            side: const BorderSide(color: Color(0xFF3A3A3A), width: 1),
          ),
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
        dividerTheme: const DividerThemeData(
          color: Color(0xFF3A3A3A),
          thickness: 1,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: false,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: Color(0xFF4A4A4A)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: Color(0xFF4A4A4A)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: const BorderSide(color: Color(0xFF4CC2FF), width: 2),
          ),
          labelStyle: const TextStyle(color: Color(0xFFAAAAAA)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CC2FF),
            foregroundColor: const Color(0xFF003352),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF4CC2FF),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFF4CC2FF),
          foregroundColor: Color(0xFF003352),
          elevation: 1,
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) return const Color(0xFF4CC2FF);
            return Colors.transparent;
          }),
        ),
        chipTheme: const ChipThemeData(
          selectedColor: Color(0xFF003D5C),
          backgroundColor: Color(0xFF333333),
          labelStyle: TextStyle(fontSize: 13, color: Color(0xFFE8E8E8)),
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
        ),
      ),
      home: currentUser == null ? const LoginPage() : const MainMenuPage(),
    );
  }
}

class FirebaseErrorApp extends StatelessWidget {
  final String error;
  const FirebaseErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 64),
                const SizedBox(height: 16),
                const Text(
                  'Error al inicializar Firebase',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Si estás corriendo en Web, asegúrate de haber ejecutado "flutterfire configure" y de pasar las opciones a Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                Text(
                  error,
                  style: const TextStyle(color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
