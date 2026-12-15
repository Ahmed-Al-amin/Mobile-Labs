import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'services/presence_service.dart';
import 'state/favorites_cubit.dart';
import 'state/theme_controller.dart';
import 'screens/start_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/sign_up_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/destinations_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/buddies_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/sensor_lab_screen.dart';
import 'screens/cafes_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (FirebaseAuth.instance.currentUser != null) {
    PresenceService.start();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
        BlocProvider(create: (_) => FavoritesCubit()..load()),
      ],
      child: const WanderlyApp(),
    ),
  );
}

class WanderlyApp extends StatefulWidget {
  const WanderlyApp({super.key});

  @override
  State<WanderlyApp> createState() => _WanderlyAppState();
}

class _WanderlyAppState extends State<WanderlyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('App lifecycle state changed: $state');
    switch (state) {
      case AppLifecycleState.resumed:
        PresenceService.setOnline();
        break;
      case AppLifecycleState.paused:
        PresenceService.setOffline();
        break;
      default:
        break;
    }
  }

  late final GoRouter _router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const StartScreen(),
      ),
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) {
          final name = state.extra as String? ?? 'Traveler';
          return WelcomeScreen(name: name);
        },
      ),
      GoRoute(
        path: '/destinations',
        builder: (context, state) => const DestinationsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/buddies',
        builder: (context, state) => const BuddiesScreen(),
      ),
      GoRoute(
        path: '/chat',
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>?;
          return ChatScreen(
            peerId: data?['peerId']?.toString() ?? '',
            peerName: data?['peerName']?.toString() ?? 'Travel Buddy',
          );
        },
      ),
      GoRoute(
        path: '/sensor-lab',
        builder: (context, state) => const SensorLabScreen(),
      ),
      GoRoute(
        path: '/cafes',
        builder: (context, state) => const CafesScreen(),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF0F5A50);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      themeMode: context.watch<ThemeController>().mode,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
    );
  }
}
