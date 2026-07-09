import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hypercut/screens/dashboard_screen.dart';
import 'package:hypercut/screens/trimmer_and_transcription_screen.dart';
import 'package:hypercut/screens/template_styling_screen.dart';
import 'package:hypercut/screens/export_and_share_screen.dart';
import 'package:hypercut/screens/paywall_screen.dart';
import 'package:hypercut/services/subscription_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Verify and lock pro tier status based on live RevenueCat offerings
  final subService = SubscriptionService();
  await subService.initialize();

  runApp(
    const ProviderScope(
      child: HypercutApp(),
    ),
  );
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/trimmer',
      builder: (context, state) => const TrimmerAndTranscriptionScreen(),
    ),
    GoRoute(
      path: '/styling',
      builder: (context, state) => const TemplateStylingScreen(),
    ),
    GoRoute(
      path: '/export',
      builder: (context, state) => const ExportAndShareScreen(),
    ),
    GoRoute(
      path: '/paywall',
      builder: (context, state) => const PaywallScreen(),
    ),
  ],
);

class HypercutApp extends StatelessWidget {
  const HypercutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Hypercut',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF07080B),
        primaryColor: const Color(0xFF00FF66),
        fontFamily: 'Montserrat',
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontWeight: FontWeight.w900, color: Colors.white),
          bodyLarge: TextStyle(color: Colors.white),
        ),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00FF66),
          secondary: Color(0xFF8A2BE2),
          surface: Color(0xFF0D0E15),
        ),
      ),
      routerConfig: _router,
    );
  }
}
