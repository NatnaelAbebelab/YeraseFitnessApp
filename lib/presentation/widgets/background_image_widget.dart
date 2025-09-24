import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../gen/assets.gen.dart';

class BackgroundImageWidget extends StatelessWidget {
  final double? height;
  final double? opacity;
  const BackgroundImageWidget({super.key, this.height, this.opacity});

  @override
  Widget build(BuildContext context) {
    return Assets.images.background.image(
      width: 100.sw,
      height: height ?? 100.sh,
      fit: BoxFit.cover,
    );
  }
}
