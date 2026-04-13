import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/firebase_options.dart';
import 'package:tracker_pro/screens/homepage.dart';
import 'package:tracker_pro/screens/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    ProviderScope(child: MyApp()),
  ); // ProviderScope is required to use Riverpod
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Widget loginOrHomepage() {
    User? userCredential = FirebaseAuth.instance.currentUser;
    if (userCredential != null) {
      return Homepage();
    } else {
      return LoginPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Tracker Pro",
      theme: ThemeData.dark(),
      home: loginOrHomepage(),
    );
  }
}
