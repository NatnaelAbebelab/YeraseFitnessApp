import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../gen/colors.gen.dart';

class TextFieldWidget extends StatelessWidget {
  final TextEditingController controller;
  final String? hintText;
  final String? Function(String? text)? validator;
  final Widget? suffix;
  final Widget? prefix;
  final Function()? onTab;
  final TextInputType? keyboardType;
  final bool readOnly;
  final bool enableFocusColor;
  final String? prefixText;
  final bool obscurePassword;
  final List<TextInputFormatter>? inputFormatters;
  final String? errorText;
  final FocusNode? focusNode;
  final Key? globalKey;
  final Function(String)? onChanged;
  final BorderRadius? borderRadius;
  final double? fontSize;
  final EdgeInsetsGeometry? contentPadding;
  final InputBorder? border;
  final bool? autoFocus;
  final Color? filledColor;
  final Color? borderColor;
  final Color? hintTextColor;
  final Color? textColor;
  final bool? obscureText;

  final TextStyle? hintTextStyle;
  final int? maxLine;
  final bool autoUnfocus;
  final bool? isPassword;
  const TextFieldWidget({
    super.key,
    required this.controller,
    this.globalKey,
    this.validator,
    this.hintText,
    this.suffix,
    this.prefix,
    this.onTab,
    this.keyboardType,
    this.readOnly = false,
    this.prefixText,
    this.enableFocusColor = true,
    this.obscurePassword = false,
    this.inputFormatters,
    this.focusNode,
    this.onChanged,
    this.borderRadius,
    this.fontSize,
    this.contentPadding,
    this.border,
    this.autoFocus,
    this.maxLine,
    this.hintTextStyle,
    this.errorText,
    this.autoUnfocus = true,
    this.filledColor,
    this.borderColor,
    this.hintTextColor,
    this.textColor,
    this.obscureText,
    this.isPassword,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: globalKey,
      autofocus: autoFocus ?? false,
      focusNode: focusNode,
      onTap: onTab,
      onTapOutside: (p) {
        if (autoUnfocus) {
          FocusScope.of(context).unfocus();
        }
      },
      maxLines: maxLine ?? 1,
      onChanged: onChanged,
      obscureText: obscurePassword,
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      readOnly: readOnly,
      cursorColor: ColorName.primaryColor,
      style: TextStyle(
        color: textColor ?? Colors.white,
        fontSize: fontSize ?? 15,
        fontWeight: FontWeight.w500,
      ),
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        errorText: errorText,
        errorMaxLines: 3,
        errorStyle: const TextStyle(
          overflow: TextOverflow.visible,
          height: 1.2,
        ),
        contentPadding: contentPadding ??
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintText: hintText,
        hintStyle: hintTextStyle ??
            TextStyle(
              fontSize: fontSize ?? 16,
              color: hintTextColor ?? Colors.white,
              fontWeight: FontWeight.w400,
            ),
        prefixText: prefixText != null ? '$prefixText ' : null,
        prefixIcon: prefix,
        suffixIcon: suffix,
        fillColor: filledColor ?? Colors.black,
        filled: true,
        prefixStyle: TextStyle(
          fontSize: fontSize ?? 15,
          fontWeight: FontWeight.w500,
        ),
        border: border ??
            OutlineInputBorder(
              borderRadius: borderRadius ?? BorderRadius.circular(28),
              borderSide: BorderSide(
                color: borderColor ?? ColorName.primaryColor,
              ),
            ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(28),
          borderSide: BorderSide(
            color: borderColor ?? ColorName.primaryColor,
          ),
        ),
        focusedBorder: border ??
            OutlineInputBorder(
              borderRadius: borderRadius ?? BorderRadius.circular(28),
              borderSide: enableFocusColor
                  ? const BorderSide(
                      strokeAlign: 5,
                      color: ColorName.primaryColor,
                      width: 2,
                    )
                  : const BorderSide(),
            ),
      ),
    );
  }
}
