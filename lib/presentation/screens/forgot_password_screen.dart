import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/bloc/auth/auth_bloc.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/loading_widget.dart';
import 'package:yerase/presentation/widgets/text_field_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/core/utils/show_snackbar.dart';
import '../widgets/background_image_widget.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const TextWidget(text: 'Reset Password', color: Colors.white),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          const BackgroundImageWidget(),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const TextWidget(
                      text: 'Forgot Your Password?',
                      fontSize: 28,
                      color: Colors.white,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    const TextWidget(
                      text:
                      'Enter your email address below and we will send you a new temporary password.',
                      fontSize: 16,
                      color: Colors.white70,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),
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
                      prefix: const Padding(
                        padding: EdgeInsets.all(15),
                        child: Icon(Icons.alternate_email_outlined,
                            size: 15, color: ColorName.primaryColor),
                      ),
                      controller: emailController,
                    ),
                    const SizedBox(height: 30),
                    BlocConsumer<AuthBloc, AuthState>(
                      listener: (context, state) {
                        if (state is ResetPasswordSuccess) {
                          showSnackBar(context, state.message);
                          context.pop();
                        } else if (state is ResetPasswordFailure) {
                          showSnackBar(context, state.error);
                        }
                      },
                      builder: (context, state) {
                        return ButtonWidget(
                          width: 60.sw,
                          borderRadius: BorderRadius.circular(20),
                          child: state is ResetPasswordLoading
                              ? const LoadingWidget()
                              : const TextWidget(
                            text: 'Reset Password',
                            fontSize: 18,
                            weight: FontWeight.w600,
                          ),
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              context.read<AuthBloc>().add(
                                RequestPasswordReset(
                                  email: emailController.text.trim(),
                                ),
                              );
                            }
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
