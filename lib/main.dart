import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import "package:flutter_dotenv/flutter_dotenv.dart";

import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'logic/blocs/auth_bloc.dart';
import 'presentation/screens/auth/login/number_verify.dart';
import 'presentation/screens/dashboard/main_navigation.dart';
import 'presentation/screens/auth/login/subscription_verify.dart';
import 'data/services/database_service.dart';
import 'data/services/schema.sql.dart';
import 'logic/blocs/product_bloc.dart';
import 'logic/blocs/order_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Database Schema in the background to avoid blocking initial UI
  final db = DatabaseService();
  db.initializeSchema(schemaSql).catchError((e) {
    debugPrint("Database init error: $e");
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => AuthBloc()),
        BlocProvider(create: (context) => ProductBloc()),
        BlocProvider(create: (context) => OrderBloc()),
      ],
      child: MaterialApp(
        title: 'AI Sell Master BD',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // Restore the saved BDApps session on cold start so an active user
    // is taken straight to the Dashboard.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AuthBloc>().add(RestoreSession());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (prev, curr) {
        // Rebuild for stable destination states.
        if (curr is Authenticated ||
            curr is SubscriptionRequired ||
            curr is Unauthenticated ||
            curr is AuthInitial ||
            curr is OTPSent ||
            curr is AuthError) {
          return true;
        }
        // Only rebuild for loading if we are coming from initial boot state.
        // This prevents the full-screen splash from covering the login UI
        // when the user performs an action (like clicking Continue).
        if (curr is AuthLoading) {
          return prev is AuthInitial || prev is AuthLoading;
        }
        return false;
      },
      builder: (context, state) {
        if (state is Authenticated) {
          return const MainNavigation();
        }
        if (state is SubscriptionRequired) {
          return SubscriptionVerifyScreen(prefillPhone: state.phone);
        }
        if (state is AuthInitial || state is AuthLoading) {
          return const _SplashScreen();
        }
        // Unauthenticated, OTPSent, AuthError, or catch-all.
        // Note: OTPSent/AuthError are handled by listeners inside NumberVerifyScreen
        // but we return NumberVerifyScreen as the base layout.
        return const NumberVerifyScreen();
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
