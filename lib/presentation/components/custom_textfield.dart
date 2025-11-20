import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final IconData? icon;
  final bool obscureText;
  final TextInputType keyboardType;
  final IconButton? suffixIcon;
  final Color? textColor;
  final Color? fillColor;
  final Color? borderColor;
  const CustomTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.icon,
    required this.obscureText,
    required this.keyboardType,
    this.suffixIcon,
    this.textColor,
    this.fillColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      style: GoogleFonts.poppins(
        color: textColor ?? Colors.black,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintStyle: GoogleFonts.poppins(
          color: textColor ?? Colors.black,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        fillColor: fillColor ?? Colors.white,
        labelText: labelText,
        hintText: hintText,
        prefixIcon: icon != null
            ? Icon(icon, color: Color.fromARGB(255, 86, 153, 255))
            : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderColor ?? Colors.blue.shade900, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.blue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        suffixIcon: suffixIcon,
      ),
    );
  }
}
