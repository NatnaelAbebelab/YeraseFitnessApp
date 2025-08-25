import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yerase/bloc/auth/auth_bloc.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/screens/signup_screen.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/loading_widget.dart';
import 'package:yerase/presentation/widgets/text_field_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

import '../../core/utils/show_snackbar.dart';
import '../widgets/background_image_widget.dart';
import '../widgets/password_field_widget.dart';

class LoginSceen extends StatefulWidget {
  const LoginSceen({super.key});

  @override
  State<LoginSceen> createState() => _LoginSceenState();
}

class _LoginSceenState extends State<LoginSceen>
    with SingleTickerProviderStateMixin {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final loginFormKey = GlobalKey<FormState>();
  late TabController tabController;

  @override
  void initState() {
    tabController = TabController(
      length: 2,
      vsync: this,
    );
    super.initState();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const BackgroundImageWidget(),
          TabBarView(
            controller: tabController,
            children: [
              _buildLogin(),
              SignupScreen(tabController: tabController),
            ],
          ),
          Column(
            children: [
              const SizedBox(height: 70),
              TabBar(
                controller: tabController,
                tabAlignment: TabAlignment.start,
                isScrollable: true,
                dividerHeight: 0,
                labelStyle: const TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                ),
                unselectedLabelColor: Colors.white,
                indicatorColor: ColorName.primaryColor,
                tabs: const [
                  Tab(
                    text: 'Sign In',
                  ),
                  Tab(
                    text: 'Sign Up',
                  )
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  _buildLogin() {
    return SizedBox(
      width: 100.sw,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Form(
          key: loginFormKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const TextWidget(
                text: 'Welcome To Yerase',
                fontSize: 32,
                color: Colors.white,
              ),
              const SizedBox(height: 60),
              TextFieldWidget(
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter your email';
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
                      size: 15, color: ColorName.primaryColor),
                ),
                controller: emailController,
              ),
              const SizedBox(height: 20),
              PasswordFieldWidget(
                validator: (value) {
                  if (value!.isEmpty) {
                    return 'Please enter your password';
                  }
                  return null;
                },
                hintText: 'Password',
                isPassword: true,
                prefix: Padding(
                  padding: const EdgeInsets.all(15),
                  child: const Icon(Icons.key_outlined,
                      size: 15, color: ColorName.primaryColor),
                ),
                controller: passwordController,
              ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    context.pushNamed(RouteName.forgotPassword);
                  },
                  child: const TextWidget(
                    text: 'Forgot Password?',
                    type: TextType.small,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            BlocConsumer<AuthBloc, AuthState>(
              listener: (context, state) {
                if (state is LoginSuccess) {
                  _saveLoginFlag();
                  context.goNamed(RouteName.home);
                } else if (state is LoginFail) {
                  const String notActivatedMessageIndicator =
                      "Your account is not activated.";

                  if (state.reason.contains(notActivatedMessageIndicator)) {
                    showSnackBar(
                      context,
                      state.reason,
                      isError: true
                    );
                    final emailForActivation = emailController.text.trim();

                    if (emailForActivation.isNotEmpty) {
                      context.goNamed(
                        RouteName.activation,
                        extra: {
                          'email': emailForActivation,
                        },
                      );
                    } else {
                      showSnackBar(
                        context,
                        "Could not retrieve email for activation.",
                        isError: true
                      );
                    }
                  } else {
                    showSnackBar(
                      context,
                      state.reason,
                      isError: true
                    );
                  }
                }
              },
              builder: (context, state) {
                return ButtonWidget(
                  width: 60.sw,
                  borderRadius: BorderRadius.circular(20),
                  child: state is LoginLoading
                      ? const LoadingWidget()
                      : const TextWidget(
                    text: 'Sign In',
                    fontSize: 20,
                    weight: FontWeight.w600,
                  ),
                  onPressed: () {
                    if (loginFormKey.currentState!.validate()) {
                      context.read<AuthBloc>().add(
                        LoginUser(
                          email: emailController.text,
                          password: passwordController.text,
                        ),
                      );
                    }
                  },
                );
              },
            ),
            const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const TextWidget(
                    text: "Don't you have an account?",
                    color: ColorName.primaryColor,
                    fontSize: 14,
                    weight: FontWeight.w300,
                  ),
                  TextButton(
                    onPressed: () {
                      tabController.index = 1;
                    },
                    child: const TextWidget(
                      text: 'Sign Up',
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

  Future<void> _saveLoginFlag() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('accountCreated', true);
  }
}
