import 'package:flutter/material.dart';

import '../../gen/colors.gen.dart';

class OutlinedButtonWidget extends StatelessWidget {
  final Widget child;
  final Function() onPressed;
  final Color? color;
  const OutlinedButtonWidget({
    super.key,
    required this.child,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ElevatedButton(
        style: OutlinedButton.styleFrom(
          elevation: 0,
          padding: EdgeInsets.zero,
          backgroundColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
            side: BorderSide(
              color: color ?? ColorName.primaryColor,
            ),
          ),
        ),
        onPressed: onPressed,
        child: child,
      ),
    );
  }
}
