import 'package:flutter/material.dart';

class LocationTextField extends StatelessWidget {
  final String hintText;
  final TextEditingController? controller;
  final IconData prefixIcon;
  final FocusNode? focusNode;
  final bool readOnly;
  final VoidCallback? onTap;
  final Function(String)? onChanged;
  final VoidCallback? onSelectionComplete;
  final String? Function(String?)? validator;

  const LocationTextField({
    super.key,
    required this.hintText,
    required this.controller,
    required this.prefixIcon,
    this.focusNode,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.onSelectionComplete,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged != null ? (value) => onChanged!(value) : null,
      validator: validator,
      style: const TextStyle(
        fontFamily: "SF UI Display",
        fontWeight: FontWeight.w500,
        fontSize: 16,
        height: 1.4,
        color: Colors.black,
      ),
      decoration: InputDecoration(
        isDense: true,
        hintText: hintText,
        hintStyle: const TextStyle(
          fontFamily: "SF UI Display",
          fontWeight: FontWeight.w500,
          fontSize: 16,
          height: 1.4,
          color: Colors.grey,
        ),
        prefixIcon: Icon(prefixIcon),
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(30),
          borderSide: const BorderSide(color: Colors.black, width: 1.2),
        ),
      ),
    );
  }
}
