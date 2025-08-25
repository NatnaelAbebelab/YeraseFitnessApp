import 'package:flutter/material.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class BubbleWidget extends StatelessWidget {
  final String text;

  const BubbleWidget({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          TextWidget(
            text: text,
            weight: FontWeight.w600,
            fontSize: 16,
          ),
          Positioned(
            left: -10,
            top: -20,
            child: CustomPaint(
              painter: BubbleTailPainter(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class BubbleTailPainter extends CustomPainter {
  final Color color;
  BubbleTailPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(10, 10);
    path.lineTo(0, 20);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
