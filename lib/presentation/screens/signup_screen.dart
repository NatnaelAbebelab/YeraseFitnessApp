import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/data/user_model.dart';
import 'package:yerase/presentation/widgets/password_field_widget.dart';
import '../../config/router.dart';
import '../../gen/colors.gen.dart';
import '../widgets/background_image_widget.dart';
import '../widgets/button_widget.dart';
import '../widgets/text_field_widget.dart';
import '../widgets/text_widget.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({
    super.key,
    required this.tabController,
  });
  final TabController? tabController;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  final emailController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final passwordController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final signupFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    emailController.dispose();
    phoneNumberController.dispose();
    passwordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const BackgroundImageWidget(),
          _buildSignupForm(context),
        ],
      ),
    );
  }

  Widget _buildSignupForm(BuildContext context) {
    return Container(
      width: 100.sw,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SingleChildScrollView(
        child: Form(
          key: signupFormKey,
          child: Column(
            children: [
              const SizedBox(height: 170),
              const TextWidget(
                text: 'Create Your Account',
                fontSize: 32,
                weight: FontWeight.w400,
                color: Colors.white,
              ),
              const SizedBox(height: 10),
              const TextWidget(
                text: 'Join us to start your personalized plan',
                color: ColorName.primaryColor,
                fontSize: 16,
                weight: FontWeight.w300,
              ),
              const SizedBox(height: 20),
              TextFieldWidget(
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'First name is required';
                  }
                  return null;
                },
                hintText: 'First Name',
                prefix: Padding(
                  padding: const EdgeInsets.all(15),
                  child: const Icon(Icons.perm_identity,
                      size: 20, color: ColorName.primaryColor),
                ),
                controller: firstNameController,
              ),
              const SizedBox(height: 20),
              TextFieldWidget(
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Last name is required';
                  }
                  return null;
                },
                hintText: 'Last Name',
                prefix: Padding(
                  padding: const EdgeInsets.all(15),
                  child: const Icon(Icons.perm_identity,
                      size: 20, color: ColorName.primaryColor),
                ),
                controller: lastNameController,
              ),
              const SizedBox(height: 20),
              TextFieldWidget(
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Email is required';
                  } else if (!RegExp(
                          r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$")
                      .hasMatch(value)) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
                hintText: 'Email',
                prefix: Padding(
                  padding: const EdgeInsets.all(15),
                  child: const Icon(Icons.alternate_email_outlined,
                      size: 20, color: ColorName.primaryColor),
                ),
                controller: emailController,
              ),
              const SizedBox(height: 20),
              TextFieldWidget(
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Phone number is required';
                  }

                  final normalized = value.replaceAll(RegExp(r'[\s\-]'), '');

                  if (normalized.startsWith('09') ||
                      normalized.startsWith('07')) {
                    if (normalized.length != 10 ||
                        !RegExp(r'^\d{10}$').hasMatch(normalized)) {
                      return 'Phone number must start with 09 or 07 and be exactly 10 digits';
                    }
                  } else if (normalized.startsWith('+2519') ||
                      normalized.startsWith('+2517')) {
                    if (normalized.length != 13 ||
                        !RegExp(r'^\+251[79]\d{8}$').hasMatch(normalized)) {
                      return 'Phone number must start with +2519 or +2517 and be exactly 13 characters';
                    }
                  } else {
                    return 'Phone number must start with 09, 07, +2519 or +2517';
                  }

                  return null;
                },
                hintText: 'Phone Number',
                prefix: Padding(
                  padding: const EdgeInsets.all(15),
                  child: const Icon(Icons.phone_outlined,
                      size: 20, color: ColorName.primaryColor),
                ),
                controller: phoneNumberController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),
              PasswordFieldWidget(
                isPassword: true,
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Password is required';
                  } else if (value.length < 8) {
                    return 'Password must be at least 8 characters long';
                  } else if (!value.contains(RegExp(r'[A-Z]'))) {
                    return 'Password must contain at least one capital letter';
                  } else if (!value.contains(RegExp(r'[0-9]'))) {
                    return 'Password must contain at least one number';
                  }
                  return null;
                },
                hintText: 'Password',
                prefix: Padding(
                  padding: const EdgeInsets.all(15),
                  child: const Icon(Icons.key_outlined,
                      size: 20, color: ColorName.primaryColor),
                ),
                controller: passwordController,
              ),
              const SizedBox(height: 30),
              ButtonWidget(
                width: 60.sw,
                borderRadius: BorderRadius.circular(20),
                child: const TextWidget(
                  text: 'Sign Up',
                  fontSize: 20,
                  weight: FontWeight.w600,
                ),
                onPressed: () {
                  if (signupFormKey.currentState!.validate()) {
                    final userModel = UserModel(
                      firstName: firstNameController.text,
                      lastName: lastNameController.text,
                      email: emailController.text,
                      phone: phoneNumberController.text,
                      password: passwordController.text,
                    );
                    context.pushNamed(
                      RouteName.genderSelector,
                      extra: userModel,
                    );
                  }
                },
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const TextWidget(
                    text: 'Already have an account?',
                    color: ColorName.primaryColor,
                    fontSize: 14,
                    weight: FontWeight.w300,
                  ),
                  TextButton(
                    onPressed: () {
                      widget.tabController?.index = 0;
                    },
                    child: const TextWidget(
                      text: 'Sign In',
                      color: ColorName.primaryColor,
                      fontSize: 16,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
