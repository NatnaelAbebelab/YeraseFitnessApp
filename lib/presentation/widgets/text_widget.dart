import 'package:flutter/material.dart';

enum TextType {
  small,
  medium,
  large,
}

class TextWidget extends StatelessWidget {
  final String text;
  final TextType type;
  final Color? color;
  final int? maxLines;
  final TextOverflow? overflow;
  final FontWeight? weight;
  final double? fontSize;
  final TextAlign? textAlign;
  final bool? addShadow;
  final Color? decorationColor;
  final double? decorationThickness;
  final double? lineHeight;
  final List<Shadow>? shadows;

  const TextWidget({
    super.key,
    required this.text,
    this.type = TextType.medium,
    this.color,
    this.maxLines,
    this.overflow,
    this.weight,
    this.textAlign,
    this.fontSize,
    this.addShadow, TextDecoration? decoration,
    this.decorationColor,
    this.decorationThickness,
    this.lineHeight,
    this.shadows = const [],
    TextStyle? style,
  });

  double _getFontType(TextType type) {
    if (type == TextType.small) {
      return 16;
    } else if (type == TextType.medium) {
      return 20;
    } else if (type == TextType.large) {
      return 32;
    }
    return 20;
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      style: TextStyle(
        fontSize: fontSize ?? _getFontType(type),
        color: color ?? Colors.black,
        fontWeight: weight ?? FontWeight.w500,
        shadows: addShadow == true
            ? const [
                Shadow(
                  blurRadius: 10,
                  color: Colors.black,
                  offset: Offset(3, 3),
                ),
              ]
            : null,
      ),
    );
  }
}
