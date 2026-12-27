import 'package:flutter/material.dart';
import 'package:flutter_utils/extensions/extensions.dart';

import '../../util/util.dart';

enum _ButtonType { primary, secondary, tertiary }

class CustomTextButton extends StatelessWidget {
  final _ButtonType _buttonType;
  final String label;
  final Color? color;
  final IconData? icon;
  final double? width;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsets? padding;
  final VoidCallback? onTap;

  /// A small spinner in the place of the icon. Whether it can be pressed
  /// meanwhile is for [onTap] to say.
  final bool isLoading;

  const CustomTextButton(
      {required this.onTap,
      this.color,
      this.isLoading = false,
      required this.label,
        this.width,
        this.padding,
        this.borderRadius,
      this.icon,
      super.key})
      : _buttonType = _ButtonType.primary;

  const CustomTextButton.secondary(
      {required this.onTap,
      this.color,
      this.isLoading = false,
      required this.label,
        this.padding,
        this.width,
        this.borderRadius,
      this.icon,
      super.key})
      : _buttonType = _ButtonType.secondary;

  const CustomTextButton.tertiary(
      {required this.onTap,
      this.color,
      this.isLoading = false,
      this.icon,
      required this.label,
        this.padding,
        this.width,
        this.borderRadius,
      super.key})
      : _buttonType = _ButtonType.tertiary;

  @override
  Widget build(BuildContext context) {

    final isSecondary = _buttonType == _ButtonType.secondary;
    final isTertiary = _buttonType == _ButtonType.tertiary;
    final newPadding = padding ?? (context.screenIsDesktop ? const EdgeInsets.symmetric(vertical: 22) :  const EdgeInsets.all(18));
    final primaryColor = context.theme.primaryColor;
    final buttonColor =
        color ?? (isTertiary ? Colors.grey.shade600 : primaryColor);
    // Any church can have any colour, so only that one is looked after. Another
    // was chosen by the page, with its letters in mind.
    final isPrimaryColor = buttonColor == primaryColor;
    final letters = isSecondary
        ? (isPrimaryColor ? _primaryAsLetters(context) : buttonColor)
        : !isTertiary && buttonColor == Colors.white
            ? Colors.black
            : isPrimaryColor
                ? primaryColor.readableLetters
                : Colors.white;
    final iconColor = isSecondary ? _primaryAsLetters(context) : letters;

    final buttonStyle = TextButton.styleFrom(
        backgroundColor: isSecondary ? null : buttonColor,
        padding: newPadding,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? borderRadiusFifteen,
        ),
        side: isSecondary ? BorderSide(color: letters, width: 1.5) : null);
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(color: letters),
    );

    final button = icon != null || isLoading
        ? TextButton.icon(
            onPressed: onTap,
            icon: isLoading
                ? SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: iconColor),
                  )
                : Icon(icon, color: iconColor),
            style: buttonStyle,
            label: text)
        : TextButton(onPressed: onTap, style: buttonStyle, child: text);

    return SizedBox(
      width: width ?? double.infinity,
      child: onTap == null ? Opacity(opacity: 0.6, child: button) : button,
    );
  }

  /// The church's colour on the page. It stays as it is where large letters and
  /// lines can be seen in it.
  Color _primaryAsLetters(BuildContext context) {
    final primaryColor = context.theme.primaryColor;
    final page = context.theme.scaffoldBackgroundColor;
    return primaryColor.contrastWith(page) >= 3
        ? primaryColor
        : primaryColor.readableOn(page);
  }
}
