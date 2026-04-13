import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/core/helper.dart';
import 'package:tracker_pro/screens/login_page.dart';

class Homepage extends ConsumerWidget {
  const Homepage({super.key});

  Future<void> logOut(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();

      Helper.messenger(context, "Logout successfully");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    } catch (error) {
      Helper.messenger(context, error.toString());
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// 👇 Name safe handling
                  Text(
                    user?.displayName ?? "No Name",
                    style: const TextStyle(fontSize: 18),
                  ),

                  const SizedBox(height: 10),

                  /// 👇 Email safe handling
                  Text(user?.email ?? "No Email", softWrap: true),
                ],
              ),
            ),

            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Log out"),
              onTap: () => logOut(context),
            ),
          ],
        ),
      ),
      appBar: AppBar(title: const Text("Tracker Pro")),
      body: const Center(child: Text("Hello Riverpod 🚀")),
    );
  }
}
