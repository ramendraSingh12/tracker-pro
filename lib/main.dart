import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/firebase_options.dart';
import 'package:tracker_pro/providers/providers.dart';
import 'package:tracker_pro/screens/home/homepage.dart';
import 'package:tracker_pro/screens/auth/login_page.dart';
import 'package:tracker_pro/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  /// Notification service start karo
  await NotificationService.init();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    return MaterialApp(
      title: "Tracker Pro",
      themeMode: themeMode,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),

      // StreamBuilder real-time listen karega login/logout events ko
      themeAnimationDuration: const Duration(seconds: 1),
      themeAnimationCurve: Curves.easeInOut,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 1. Agar connection ho raha hai toh loading dikhao
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // 2. Agar user data mil gaya toh Homepage
          if (snapshot.hasData && snapshot.data != null) {
            // return ExampleTest();
            return const Homepage();
          }

          // 3. Agar user login nahi hai toh LoginPage
          return const LoginPage();
        },
      ),
    );
  }
}
