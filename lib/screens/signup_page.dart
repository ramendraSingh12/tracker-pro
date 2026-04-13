import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/providers/providers.dart';
import 'package:tracker_pro/screens/homepage.dart';

class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  final _formKey = GlobalKey<FormState>();

  final firestore = FirebaseFirestore.instance;

  final fullNameController = TextEditingController();
  final dobController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  void signup() async {
    if (_formKey.currentState!.validate()) {
      try {
        /// creating user with email and password
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: emailController.text.trim(),
              password: passwordController.text.trim(),
            )
            .timeout(
              Duration(seconds: 10),
            ); // set timeout for the operation if fail

        /// trying to update display name for th user
        await userCredential.user!.updateDisplayName(
          fullNameController.text.trim(),
        );

        /// reloading user to get updated info
        await userCredential.user!.reload();

        /// creating a document for the user in firestore with same uid
        await firestore.collection("users").doc(userCredential.user!.uid).set({
          "full_name": fullNameController.text.trim(),
          "DOB": dobController.text.trim(),
          "email": emailController.text.trim(),
          "password": passwordController.text.trim(),
          "createdAt": Timestamp.now(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Signup successful! Please login.")),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Homepage()),
        );
      } catch (error) {
        log("Signup failed: ${error.toString()}");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Signup faild: ${error.toString()}")),
        );
      }
    }
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      dobController.text = "${picked.day}/${picked.month}/${picked.year}";
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isPasswordVisible = ref.watch(passwordVisibilityProvider);
    bool isConfirmPasswordVisible = ref.watch(
      confirmPasswordVisibilityProvider,
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Sign Up")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey, // ✅ IMPORTANT
          child: Column(
            children: [
              /// Full Name
              TextFormField(
                controller: fullNameController,
                decoration: const InputDecoration(
                  labelText: "Full Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Full name is required";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              /// DOB
              TextFormField(
                controller: dobController,
                readOnly: true,
                onTap: pickDate,
                decoration: const InputDecoration(
                  labelText: "Date of Birth",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Date of birth is required";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              /// Email
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Email is required";
                  }
                  if (!value.contains("@")) {
                    return "Enter valid email";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              /// Password
              SizedBox(
                height: 60,
                child: TextFormField(
                  controller: passwordController,
                  obscureText: !isPasswordVisible,
                  decoration: InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(),
                    suffix: IconButton(
                      onPressed: () {
                        ref
                            .read(passwordVisibilityProvider.notifier)
                            .update((state) => !state);
                      },
                      icon: Icon(
                        ref.read(passwordVisibilityProvider.notifier).state
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Password is required";
                    }
                    if (value.length < 6) {
                      return "Minimum 6 characters required";
                    }
                    return null;
                  },
                ),
              ),

              const SizedBox(height: 15),

              /// Confirm Password
              SizedBox(
                height: 60,
                child: TextFormField(
                  controller: confirmPasswordController,
                  obscureText: !isConfirmPasswordVisible,
                  decoration: InputDecoration(
                    labelText: "Confirm Password",
                    border: OutlineInputBorder(),
                    suffix: IconButton(
                      onPressed: () {
                        ref
                            .read(confirmPasswordVisibilityProvider.notifier)
                            .update((state) => !state);
                      },
                      icon: Icon(
                        ref
                                .read(
                                  confirmPasswordVisibilityProvider.notifier,
                                )
                                .state
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Confirm your password";
                    }
                    if (value != passwordController.text) {
                      return "Passwords do not match";
                    }
                    return null;
                  },
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: signup,
                child: const Text("Create Account"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
