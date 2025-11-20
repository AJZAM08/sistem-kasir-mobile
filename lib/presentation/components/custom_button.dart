import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum ButtonType { filled, outline }

class CustomButton extends StatelessWidget {
  final String labelText;
  final String? loadingText;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color textColor;
  final Color? circularColor;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final bool isLoading;
  final Duration animationDuration;
  final double fontSize;
  final FontWeight fontWeight;
  final ButtonType buttonType;
  final Color? borderColor;
  final double borderWidth;

  const CustomButton({
    super.key,
    required this.labelText,
    this.loadingText,
    required this.onPressed,
    this.backgroundColor,
    required this.textColor,
    this.circularColor,
    this.width,
    this.height,
    this.padding,
    this.borderRadius,
    required this.isLoading,
    required this.animationDuration,
    required this.fontSize,
    required this.fontWeight,
    this.buttonType = ButtonType.filled,
    this.borderColor,
    this.borderWidth = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: animationDuration,
      width: width,
      height: height,
      child: buttonType == ButtonType.filled
          ? _buildFilledButton()
          : _buildOutlineButton(),
    );
  }

  Widget _buildFilledButton() {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        padding: padding,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(8),
        ),
      ),
      child: _buildChild(textColor),
    );
  }

  Widget _buildOutlineButton() {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        padding: padding,
        side: BorderSide(
          color: borderColor ?? textColor,
          width: borderWidth,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(8),
        ),
        backgroundColor: Colors.transparent,
      ),
      child: _buildChild(textColor),
    );
  }

  Widget _buildChild(Color textColor) {
    if (isLoading) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              color: circularColor ?? textColor,
              strokeWidth: 2,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            loadingText ?? '',
            style: GoogleFonts.poppins(
              fontSize: fontSize,
              fontWeight: fontWeight,
              color: textColor,
            ),
          ),
        ],
      );
    }
    final textWidget = Text(
      labelText,
      style: GoogleFonts.poppins(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: textColor,
      ),
    );
    return textWidget;
  }
}
