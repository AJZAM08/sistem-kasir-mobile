import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zoom_cashier/presentation/components/custom_button.dart';

class CustomDialog extends StatelessWidget {
  final String title;
  final String message;
  final IconData? icon;
  final Color? iconColor;
  final Color? titleColor;
  final void Function()? onConfirm;
  const CustomDialog({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.iconColor,
    this.titleColor,
    this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width > 600
              ? 400
              : double.infinity,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        decoration: BoxDecoration(
          color: Color(0xff2A303E),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon ?? Icons.warning,
              size: 72,
              color: iconColor ?? Color.fromARGB(255, 182, 59, 59),
            ),
            SizedBox(height: 24),
            Text(
              title,
              style: GoogleFonts.poppins(
                color: titleColor ?? Color.fromARGB(255, 182, 59, 59),
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontWeight: FontWeight.w300,
              ),
            ),
            SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomButton(
                  labelText: 'Cancel',
                  onPressed: () {
                    Get.back();
                  },
                  textColor: Color.fromARGB(255, 182, 59, 59),
                  isLoading: false,
                  animationDuration: Duration(milliseconds: 100),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  buttonType: ButtonType.outline,
                  borderColor: Color.fromARGB(255, 182, 59, 59),
                ),
                CustomButton(
                  labelText: 'Yes',
                  onPressed: () {
                    Get.back();
                    if (onConfirm != null) {
                      onConfirm!();
                    }
                  },
                  textColor: Color(0xff2A303E),
                  isLoading: false,
                  animationDuration: Duration(milliseconds: 100),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  buttonType: ButtonType.filled,
                  backgroundColor: const Color.fromARGB(255, 109, 226, 112),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
