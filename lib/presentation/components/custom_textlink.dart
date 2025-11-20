import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomTextLink extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  const CustomTextLink({super.key, required this.text, required this.onTap});

  @override
  State<CustomTextLink> createState() => _CustomTextLinkState();
}

class _CustomTextLinkState extends State<CustomTextLink> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _isPressed = true;
        });
      },
      onTapUp: (_) {
        setState(() {
          _isPressed = false;
        });
        widget.onTap();
      },
      onTapCancel: () {
        setState(() {
          _isPressed = false;
        });
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1,
        duration: Duration(milliseconds: 100),
        child: Text(
          widget.text,
          style: GoogleFonts.poppins(
            color: Colors.blue,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
