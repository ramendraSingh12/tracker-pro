import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final passwordVisibilityProvider = StateProvider.autoDispose<bool>(
  (ref) => false,
);
final confirmPasswordVisibilityProvider = StateProvider.autoDispose<bool>(
  (ref) => false,
);
final loginPasswordVisibilityProvider = StateProvider.autoDispose<bool>(
  (ref) => false,
);

final loadingProvider = StateProvider.autoDispose((ref) => false);

// providers.dart mein add karo
final themeProvider = StateProvider.autoDispose<ThemeMode>(
  (ref) => ThemeMode.dark,
);

final dateProvider = StateProvider.autoDispose<DateTime>(
  (ref) => DateTime.now(),
);

// 1. Controller ke liye provider
final scoreControllerProvider = Provider((ref) => TextEditingController());

// 2. Data save karne ka logic
final homeLogicProvider = Provider((ref) {
  final controller = ref.watch(scoreControllerProvider);
  final user = FirebaseAuth.instance.currentUser;

  return HomeLogic(controller: controller, user: user);
});

class HomeLogic {
  final TextEditingController controller;
  final User? user;
  HomeLogic({required this.controller, required this.user});

  Future<void> submitToFirebase() async {
    if (controller.text.isEmpty || user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .collection('history')
          .add({
            'score': controller.text,
            'date': DateTime.now().toIso8601String(),
            'timestamp': FieldValue.serverTimestamp(),
          });

      controller.clear(); // Save hone ke baad field saaf kar dein
    } catch (e) {
      print("Error saving data: $e");
    }
  }
}
