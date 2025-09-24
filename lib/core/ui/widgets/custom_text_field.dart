import 'package:flutter/material.dart';
import 'package:quicoo_driver_app/core/ui/theme.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Function(String)? onChanged;
  final String? Function(String?)? validator;
  final bool enabled;

  const CustomTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.onChanged,
    this.validator,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 340, maxHeight: 47),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(60),
        boxShadow: const [
          BoxShadow(
            color: AppTheme.textFieldShadowColor,
            offset: Offset(0, 4),
            blurRadius: 4,
            spreadRadius: 0,
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        enabled: enabled,
        onChanged: onChanged,
        validator: validator,
        style: const TextStyle(
          fontFamily: "SF UI Display",
          fontSize: 19,
          fontWeight: FontWeight.w500,
          height: 1.4,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          labelText: labelText,
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          isDense: true,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          alignLabelWithHint: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(60),
            borderSide: const BorderSide(color: Color(0xFF6A6A6A), width: 1),
            gapPadding: 0,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(60),
            borderSide: const BorderSide(color: Color(0xFF6A6A6A), width: 1),
            gapPadding: 0,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(60),
            borderSide: const BorderSide(color: Color(0xFF6A6A6A), width: 1),
            gapPadding: 0,
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(60),
            borderSide: const BorderSide(color: Colors.red, width: 1),
            gapPadding: 0,
          ),
          hintStyle: const TextStyle(
            fontFamily: "SF UI Display",
            fontSize: 19,
            fontWeight: FontWeight.w500,
            height: 1.4,
            letterSpacing: 0,
            color: AppTheme.gray500,
          ),
          labelStyle: const TextStyle(
            fontFamily: "SF UI Display",
            fontSize: 19,
            fontWeight: FontWeight.w500,
            height: 1.4,
            letterSpacing: 0,
            color: AppTheme.gray700,
          ),
        ),
      ),
    );
  }
}