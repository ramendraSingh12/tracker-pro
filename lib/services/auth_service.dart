import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:tracker_pro/core/helper.dart';
import 'package:tracker_pro/screens/auth/login_page.dart';

class AuthService {
  static void logout(BuildContext context) async {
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
      if (!context.mounted) return; // ✅ Navigation se pehle safety check

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false, // Taaki user back karke wapas na aa sake
      );
    }
  }

  static Future<void> deleteAccount(BuildContext context) async {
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

          if (!context.mounted) return;
          Helper.messenger(context, "Account Deleted Successfully");

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
          );
        }
      } on FirebaseAuthException catch (e) {
        if (!context.mounted) return;
        if (e.code == 'requires-recent-login') {
          Helper.messenger(
            context,
            "Please logout and login again to delete account.",
          );
        } else {
          Helper.messenger(context, e.message ?? "Delete failed");
        }
      } catch (error) {
        if (!context.mounted) return;
        Helper.messenger(context, error.toString());
      }
    }
  }
}
