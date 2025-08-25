import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../gen/colors.gen.dart';

class ButtonWidget extends StatelessWidget {
  final Widget child;
  final Function()? onPressed;
  final double? topPadding;
  final BorderRadius? borderRadius;
  final double? verticalPadding;
  final double? horizontalPadding;
  final Color? color;
  final Color? disabledColor;
  final Color? backgroundColor;
  final BorderSide? borderSide;
  final double? elevation;
  final double? height;
  final double? width;
  final String? text;
  final Color? textColor;
  final int ? fontSize;
  final FontWeight? weight;

  const ButtonWidget({
    super.key,
    required this.child,
    required this.onPressed,
    this.borderRadius,
    this.topPadding,
    this.verticalPadding,
    this.color,
    this.backgroundColor,
    this.disabledColor,
    this.borderSide,
    this.horizontalPadding,
    this.elevation,
    this.height,
    this.width,
    this.text,
    this.textColor,
    this.fontSize,
    this.weight
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topPadding ?? 0),
      child: SizedBox(
        height: height ?? 55,
        width: width ?? 100.sw,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
              elevation: elevation,
              backgroundColor: ColorName.primaryColor,
              disabledBackgroundColor: backgroundColor,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                  vertical: verticalPadding ?? 13,
                  horizontal: horizontalPadding ?? 0),
              shape: RoundedRectangleBorder(
                borderRadius: borderRadius ?? BorderRadius.circular(30),
                side: borderSide ??
                    const BorderSide(color: Colors.black, width: 2),
              )),
          onPressed: onPressed,
          child: child,
        ),
      ),
    );
  }
}
