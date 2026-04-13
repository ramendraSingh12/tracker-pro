import 'package:flutter/material.dart';

class Helper {
  static TextFormField textFormField({
    bool obscureText = false,
    InputDecoration decoration = const InputDecoration(),
    bool readOnly = false,
  }) {
    return TextFormField(obscureText: obscureText, decoration: decoration);
  }

  static ScaffoldFeatureController<SnackBar, SnackBarClosedReason> messenger(
    BuildContext context,
    String message,
  ) {
    return ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
