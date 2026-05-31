import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/themes/app_theme.dart';
import 'core/constants/app_texts.dart';
import 'providers/auth_provider.dart';
import 'providers/catalogue_provider.dart';
import 'providers/pharmacy_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/visiteur_screen.dart';
import 'screens/pharmacist_home_screen.dart';
import 'screens/admin_screen.dart';

void main() {
  runApp(const PharmaSNApp());
}

class PharmaSNApp extends StatelessWidget {
  const PharmaSNApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CatalogueProvider()),
        ChangeNotifierProvider(create: (_) => PharmacyProvider()),
      ],
      child: MaterialApp(
        title: AppTexts.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        routes: {
          '/':               (_) => const SplashScreen(),
          '/role-selection': (_) => const RoleSelectionScreen(),
          '/login':          (_) => const LoginScreen(),
          '/register':       (_) => const RegisterScreen(),
          '/visitor':        (_) => const VisiteurScreen(),
          '/pharmacist':     (_) => const PharmacistHomeScreen(),
          '/admin':          (_) => const AdminScreen(),
        },
      ),
    );
  }
}
