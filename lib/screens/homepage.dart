import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:tracker_pro/core/helper.dart';
import 'package:tracker_pro/providers/providers.dart';
import 'package:tracker_pro/screens/login_page.dart';
import 'package:tracker_pro/services/notification_service.dart';

class Homepage extends ConsumerStatefulWidget {
  const Homepage({super.key});

  @override
  ConsumerState<Homepage> createState() => _HomepageState(); // Proper generic type
}

class _HomepageState extends ConsumerState<Homepage> {
  // Current user ko safe tareeke se lene ke liye
  User? get user => FirebaseAuth.instance.currentUser;

  void logout() async {
    final bool? status = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Are you sure?"),
        content: const Text("Do you really want to logout?"),
        actions: [
          TextButton(
            // Dialogs mein TextButton zyada clean lagte hain
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel", style: TextStyle(color: Colors.green)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Logout"),
          ),
        ],
      ),
    );

    if (status ?? false) {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return; // ✅ Navigation se pehle safety check

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false, // Taaki user back karke wapas na aa sake
      );
    }
  }

  Future<void> deleteAccount() async {
    final bool? status = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Account?"),
        content: const Text(
          "This action is permanent and might require a recent login.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              "Delete Everything",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (status ?? false) {
      try {
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null) {
          // 1. Firestore data delete karo
          await FirebaseFirestore.instance
              .collection("users")
              .doc(currentUser.uid)
              .delete();

          // 2. Auth user delete karo
          await currentUser.delete();

          if (!mounted) return;
          Helper.messenger(context, "Account Deleted Successfully");

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        }
      } on FirebaseAuthException catch (e) {
        if (!mounted) return;
        if (e.code == 'requires-recent-login') {
          Helper.messenger(
            context,
            "Please logout and login again to delete account.",
          );
        } else {
          Helper.messenger(context, e.message ?? "Delete failed");
        }
      } catch (error) {
        if (!mounted) return;
        Helper.messenger(context, error.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Check if user exists (Safety)
    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 24), // Standard style
            children: [
              TextSpan(
                text: "T R A C K E R",
                style: TextStyle(
                  color: ref.watch(themeProvider) == ThemeMode.dark
                      ? Colors.white
                      : Colors.black,
                ),
              ),
              WidgetSpan(
                alignment: PlaceholderAlignment.top,
                child: Transform.translate(
                  offset: const Offset(2, -4),
                  child: const Text(
                    "Pro",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.amberAccent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        centerTitle: true,
      ),
      drawer: Drawer(
        child: Column(
          // ListView ki jagah Column use kar sakte ho agar footer chahiye
          children: [
            UserAccountsDrawerHeader(
              // Flutter ka standard header
              decoration: BoxDecoration(),
              accountName: Text(user?.displayName ?? "User"),
              accountEmail: Text(user?.email ?? ""),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.amberAccent,
                child: Icon(Icons.person, size: 40),
              ),
              otherAccountsPictures: [
                IconButton(
                  onPressed: () {
                    final currentTheme = ref.read(themeProvider);
                    ref
                        .read(themeProvider.notifier)
                        .state = currentTheme == ThemeMode.dark
                        ? ThemeMode.light
                        : ThemeMode.dark;
                  },
                  icon: Icon(
                    ref.watch(themeProvider) == ThemeMode.dark
                        ? Icons.light_mode
                        : Icons.dark_mode,
                  ),
                ),
              ],
            ),
            ListTile(
              onTap: logout,
              leading: const Icon(Icons.logout),
              title: const Text("Log Out"),
            ),
            ListTile(
              onTap: () {},
              title: Text("Settings"),
              leading: Icon(Icons.settings),
            ),
            const Spacer(), // Isse delete button bottom mein chala jayega
            const Divider(),
            ListTile(
              onTap: deleteAccount,
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text(
                "Delete Account",
                style: TextStyle(color: Colors.red),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
      body: Center(child: Text("Welcome to Tracker Pro")),
    );
  }
}
