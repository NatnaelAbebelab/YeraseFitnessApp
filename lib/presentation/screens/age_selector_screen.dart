import 'package:flutter/material.dart';
import 'package:flutter_cupertino_date_picker_fork/flutter_cupertino_date_picker_fork.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/data/user_model.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

import '../widgets/button_widget.dart';

class AgeSelectorScreen extends StatefulWidget {
  final UserModel userModel;
  const AgeSelectorScreen({super.key, required this.userModel});

  @override
  State<AgeSelectorScreen> createState() => _AgeSelectorScreenState();
}

class _AgeSelectorScreenState extends State<AgeSelectorScreen> {
  int age = 18;

  int calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    final monthDifference = now.month - birthDate.month;

    // If birthday hasn't occurred yet this year, subtract 1 from age
    if (monthDifference < 0 ||
        (monthDifference == 0 && now.day < birthDate.day)) {
      age--;
    }

    return age;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          BackgroundImageWidget(),
          _buildAgeSector(),
        ],
      ),
    );
  }

  Container _buildAgeSector() {
    return Container(
      width: 100.sw,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 100),
          SvgPicture.asset(
            Assets.svgs.yeraseIcon,
            width: 60,
            colorFilter: ColorFilter.mode(ColorName.primaryColor, BlendMode.srcIn),
          ),
          const SizedBox(height: 35),
          const TextWidget(
            text: 'How old are you?',
            fontSize: 32,
            weight: FontWeight.w400,
            color: Colors.white,
          ),
          const SizedBox(height: 10),
          const TextWidget(
            text: 'You can always change it later',
            color: ColorName.primaryColor,
            fontSize: 16,
            weight: FontWeight.w300,
          ),
          Expanded(
            child: DatePickerWidget(
              pickerTheme: DateTimePickerTheme(
                backgroundColor: Colors.transparent,
                pickerHeight: 50.sh,
                showTitle: false,
                itemTextStyle: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
              onMonthChangeStartWithFirstDate: true,
              maxDateTime: DateTime(3000),
              minDateTime: DateTime(1900),
              initialDateTime: DateTime(2001, 6, 16),
              dateFormat: 'd MMMM yyyy',
              onChange: (dateTime, selectedIndex) {
                // find the user age and write robust logic
                setState(() {
                  age = calculateAge(dateTime);
                });
              },
              onCancel: () {
                //
              },
              onConfirm: (dateTime, selectedIndex) {
                //
              },
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: ButtonWidget(
              width: 40.sw,
              child: const TextWidget(
                text: 'Next',
                fontSize: 20,
                weight: FontWeight.w600,
              ),
              onPressed: () {
                context.pushNamed(RouteName.weightSelector,
                    extra: widget.userModel.copyWith(
                      age: age,
                    ));
              },
            ),
          ),
          const SizedBox(height: 50),
        ],
      ),
    );
  }
}
