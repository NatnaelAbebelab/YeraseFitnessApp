import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/data/user_model.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class GenderSelectorScreen extends StatefulWidget {
  final UserModel userModel;
  const GenderSelectorScreen({super.key, required this.userModel});

  @override
  State<GenderSelectorScreen> createState() => _GenderSelectorScreenState();
}

class _GenderSelectorScreenState extends State<GenderSelectorScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          BackgroundImageWidget(),
          _buildGenderSelection(),
        ],
      ),
    );
  }

  Container _buildGenderSelection() {
    return Container(
      width: 100.sw,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 100),
            SvgPicture.asset(
              Assets.svgs.yeraseIcon,
              // ignore: deprecated_member_use
              color: Colors.white,
              width: 60,
            ),
            const SizedBox(height: 25),
            const TextWidget(
              text: 'Tell us about your self',
              fontSize: 32,
              color: Colors.white,
            ),
            const SizedBox(height: 20),
            const TextWidget(
              text: 'To give you a better experience\nby knowing your gender',
              color: ColorName.primaryColor,
              textAlign: TextAlign.center,
              weight: FontWeight.w400,
            ),
            const SizedBox(height: 100),
            _buildGenderButton(
              icon: SvgPicture.asset(Assets.svgs.female),
              text: "Female",
              onTab: () {
                context.pushNamed(RouteName.ageSelector,
                    extra: widget.userModel.copyWith(gender: "F"));
              },
            ),
            const SizedBox(height: 50),
            _buildGenderButton(
              icon: Assets.images.male.image(),
              text: "Male",
              onTab: () {
                context.pushNamed(RouteName.ageSelector,
                    extra: widget.userModel.copyWith(gender: "M"));
              },
            ),
          ],
        ),
      ),
    );
  }

  Column _buildGenderButton({
    required String text,
    required Widget icon,
    required Function() onTab,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onTab,
          child: Container(
            width: 100,
            height: 100,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Center(child: icon),
          ),
        ),
        const SizedBox(height: 10),
        TextWidget(
          text: text,
          fontSize: 24,
          weight: FontWeight.w400,
          color: Colors.white,
        )
      ],
    );
  }
}
