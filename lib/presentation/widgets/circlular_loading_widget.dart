import 'package:flutter/material.dart';

class CircularLoadingWidget extends StatelessWidget {
  final Color color;
  const CircularLoadingWidget({super.key, this.color = Colors.white});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 22,
      child: CircularProgressIndicator(
        color: color,
        strokeWidth: 2,
      ),
    );
  }
}
