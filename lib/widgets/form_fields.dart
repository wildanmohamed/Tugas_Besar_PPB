import 'package:flutter/material.dart';

import '../theme/colors.dart';

InputDecoration inputDecoration(
  BuildContext context,
  String hint,
  IconData icon,
) {
  return InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon, color: muted),
    filled: true,
    fillColor: context.appFill,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 15,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(
        color: context.isDark ? darkOutline : const Color(0xFFE2E2E2),
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: context.appAccent, width: 1.5),
    ),
  );
}

Widget appField(
  String label,
  TextEditingController controller,
  IconData icon, {
  TextInputType keyboardType = TextInputType.text,
}) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Builder(
      builder: (context) => TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: inputDecoration(context, label, icon),
      ),
    ),
  );
}
