import 'package:flutter/material.dart';

class NamiTextField
    extends StatelessWidget {
  final TextEditingController?
      controller;

  final String? label;

  final String? hint;

  final IconData? prefixIcon;

  final Widget? suffixIcon;

  final bool obscureText;

  final bool enabled;

  final bool autofocus;

  final TextInputType?
      keyboardType;

  final TextInputAction?
      textInputAction;

  final String? Function(String?)?
      validator;

  final ValueChanged<String>?
      onChanged;

  final ValueChanged<String>?
      onSubmitted;

  final int maxLines;

  final int? maxLength;

  final Iterable<String>?
      autofillHints;

  const NamiTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.enabled = true,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.maxLines = 1,
    this.maxLength,
    this.autofillHints,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction:
          textInputAction,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted:
          onSubmitted,
      maxLines:
          obscureText ? 1 : maxLines,
      maxLength: maxLength,
      autofillHints:
          autofillHints,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: prefixIcon ==
                null
            ? null
            : Icon(prefixIcon),
        suffixIcon: suffixIcon,
      ),
    );
  }
}