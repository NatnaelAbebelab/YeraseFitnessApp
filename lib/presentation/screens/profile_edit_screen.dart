import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/text_field_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();
  final birthdayController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    numberController.dispose();
    heightController.dispose();
    weightController.dispose();
    birthdayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const BackgroundImageWidget(),
          _buildProfileEdit(),
        ],
      ),
    );
  }

  Positioned _buildProfileEdit() {
    return Positioned.fill(
      top: 40,
      child: Container(
        width: 100.sw,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () {
                  context.pop();
                },
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: ColorName.primaryColor,
                ),
              ),
              SizedBox(
                width: 100.sw,
                child: Align(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 130,
                        height: 130,
                        decoration: const BoxDecoration(
                          color: Colors.black,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white, width: 2),
                            shape: BoxShape.circle,
                            color: ColorName.primaryColor,
                          ),
                          child: const Icon(
                            Icons.mode_edit_outline_outlined,
                            size: 18,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const TextWidget(
                text: 'Personal Information',
                fontSize: 18,
              ),
              const SizedBox(height: 15),
              TextFieldWidget(
                controller: nameController,
                filledColor: Colors.white,
                hintText: 'Full Name',
                hintTextColor: Colors.grey,
                prefix: Padding(
                  padding: const EdgeInsets.all(15),
                  child: SvgPicture.asset(
                    Assets.svgs.user,
                    colorFilter: const ColorFilter.mode(Color(0xFF292D32), BlendMode.srcIn),
                    width: 24,
                    height: 24,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextFieldWidget(
                controller: emailController,
                filledColor: Colors.white,
                hintText: 'Email',
                hintTextColor: Colors.grey,
                prefix: Padding(
                  padding: const EdgeInsets.all(15),
                  child: SvgPicture.asset(
                    Assets.svgs.sms,
                    colorFilter: const ColorFilter.mode(Color(0xFF292D32), BlendMode.srcIn),
                    width: 24,
                    height: 24,
                  ),
                ),
              ),
              const SizedBox(height: 50),
              const TextWidget(
                text: 'Other Information',
                fontSize: 18,
              ),
              const SizedBox(height: 15),
              TextFieldWidget(
                controller: heightController,
                filledColor: Colors.white,
                hintText: 'Height',
                hintTextColor: Colors.grey,
                prefix: Padding(
                  padding: const EdgeInsets.all(15),
                  child: SvgPicture.asset(
                    Assets.svgs.height,
                    colorFilter: const ColorFilter.mode(Color(0xFF292D32), BlendMode.srcIn),
                    width: 24,
                    height: 24,
                  ),
                ),
                suffix: const SizedBox(
                  width: 60,
                  child: Align(
                    alignment: Alignment.center,
                    child: TextWidget(
                      text: 'cm',
                      fontSize: 16,
                      weight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextFieldWidget(
                controller: weightController,
                filledColor: Colors.white,
                hintText: 'Weight',
                hintTextColor: Colors.grey,
                prefix: Padding(
                  padding: const EdgeInsets.all(15),
                  child: SvgPicture.asset(
                    Assets.svgs.weight,
                    colorFilter: const ColorFilter.mode(Color(0xFF292D32), BlendMode.srcIn),
                    width: 24,
                    height: 24,
                  ),
                ),
                suffix: const SizedBox(
                  width: 60,
                  child: Align(
                    alignment: Alignment.center,
                    child: TextWidget(
                      text: 'kg',
                      fontSize: 16,
                      weight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextFieldWidget(
                controller: weightController,
                filledColor: Colors.white,
                hintText: '__/__/1997',
                hintTextColor: Colors.grey,
                prefix: Padding(
                  padding: const EdgeInsets.all(15),
                  child: SvgPicture.asset(
                    Assets.svgs.calendar,
                    colorFilter: const ColorFilter.mode(Color(0xFF292D32), BlendMode.srcIn),
                    width: 24,
                    height: 24,
                  ),
                ),
                suffix: const SizedBox(
                  width: 120,
                  child: Align(
                    alignment: Alignment.center,
                    child: TextWidget(
                      text: '27 years old',
                      fontSize: 16,
                      weight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Align(
                alignment: Alignment.center,
                child: ButtonWidget(
                  width: 45.sw,
                  child: const TextWidget(
                    text: 'Save Change',
                    fontSize: 14,
                    weight: FontWeight.w600,
                  ),
                  onPressed: () {
                    //
                  },
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
