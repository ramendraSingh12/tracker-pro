import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tracker_pro/core/helper.dart';
import 'package:tracker_pro/providers/providers.dart';

class CustomHomeTextfield extends ConsumerStatefulWidget {
  const CustomHomeTextfield({super.key});

  @override
  ConsumerState<CustomHomeTextfield> createState() =>
      _CustomHomeTextfieldState();
}

class _CustomHomeTextfieldState extends ConsumerState<CustomHomeTextfield> {
  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(scoreControllerProvider);
    final pickedDate = ref.watch(dateProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        // InputFormatters add karein taaki user galti se bhi text na likh paye
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          labelText: "Total Questions Attempted",
          hintText: "For: $pickedDate",
          hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.5)),
          prefixIcon: const Icon(Icons.edit_note_rounded, color: Colors.orange),

          // Suffix Icon logic improved
          suffixIcon: Padding(
            padding: const EdgeInsets.only(
              right: 8.0,
            ), // Container ki jagah simple padding
            child: IconButton(
              onPressed: () async {
                final DateTime? pickedDate = await Helper.pickDate(context);

                // NULL CHECK: User cancel kare toh crash na ho
                if (pickedDate != null) {
                  ref.watch(dateProvider.notifier).state = pickedDate;
                }
              },
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.calendar_month,
                  color: Colors.orange,
                  size: 21,
                ),
              ),
            ),
          ),

          // Borders aur Colors (Cleaned up)
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.orange, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            // Error state bhi handle karein
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.red, width: 1),
          ),
          filled: true,
          fillColor: Colors.orange.withValues(
            alpha: 0.03,
          ), // Light tint better lagta hai
          labelStyle: const TextStyle(color: Colors.grey),
          floatingLabelStyle: const TextStyle(
            color: Colors.orange,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
