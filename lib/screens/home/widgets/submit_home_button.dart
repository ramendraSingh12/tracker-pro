import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SubmitHomeButton extends ConsumerStatefulWidget {
  const SubmitHomeButton({super.key});

  @override
  ConsumerState<SubmitHomeButton> createState() => _SubmitHomeButtonState();
}

class _SubmitHomeButtonState extends ConsumerState<SubmitHomeButton> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Container(
        width: double.infinity, // Poori width lene ke liye
        height: 55,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          gradient: const LinearGradient(
            colors: [Colors.orange, Colors.deepOrange],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent, // Gradient dikhane ke liye
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),

          // // widgets/submit_home_button.dart mein
          // onPressed: () async {
          //   await ref.read(homeLogicProvider).submitToFirebase();
          // },
          onPressed: () {},
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "SUBMIT TASK",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              SizedBox(width: 10),
              Icon(Icons.rocket_launch_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
