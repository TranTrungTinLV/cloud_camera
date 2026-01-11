import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class CustomTextFormField extends StatefulWidget {
  final String label;
  final bool isPassword;
  final TextEditingController? controller;
  final Function(String?)? onSaved;
  final String? Function(String?)? onValidate; // Thêm onValidate
  final Color? color;
  final Function(String)? onChanged;
  final IconData? prefix;
  const CustomTextFormField({
    super.key,
    required this.label,
    this.isPassword = false,
    this.controller,
    this.onSaved,
    this.onValidate, // Thêm vào constructor
    this.color,
    this.prefix,
    this.onChanged,
  });

  @override
  State<CustomTextFormField> createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  bool _obscureText = true;
  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return TextFormField(
      style: TextStyle(color: widget.color ?? AppTheme.lightSurfaceColor),
      onChanged: widget.onChanged,
      controller: widget.controller,
      obscureText: widget.isPassword ? _obscureText : false,
      onSaved: widget.onSaved,
      validator: widget.onValidate, // Sử dụng onValidate

      decoration: InputDecoration(
        prefixIcon: widget.prefix != null ? Icon(widget.prefix, color: widget.color) : null,
        hintStyle: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: isDarkMode ? AppTheme.darkTextColor : AppTheme.lightTextSecondaryColor),
        hintText: widget.label,

        suffixIcon:
            widget.isPassword
                ? IconButton(
                  icon: Icon(_obscureText ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscureText = !_obscureText),
                )
                : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
