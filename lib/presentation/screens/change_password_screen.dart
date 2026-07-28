import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerase/bloc/auth/auth_bloc.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/core/utils/show_snackbar.dart';

import '../widgets/background_image_widget.dart';
import '../widgets/password_field_widget.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter a new password';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain an uppercase letter';
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain a lowercase letter';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain a digit';
    }
    return null;
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showLoginConfirmationPopover(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (BuildContext dialogContext) {
        final Color sheetBackgroundColor = ColorName.darkColor;
        final Color titleColor = ColorName.primaryColor;
        final Color contentTextColor = Colors.white.withValues(alpha: 0.85);
        final Color primaryButtonColor = ColorName.primaryColor;
        final Color primaryButtonTextColor = ColorName.darkColor;
        final Color secondaryButtonTextColor = Colors.white70;

        return Container(
          padding: EdgeInsets.fromLTRB(
              24,
              24,
              24,
              MediaQuery.of(dialogContext).padding.bottom > 0
                  ? MediaQuery.of(dialogContext).padding.bottom
                  : 20),
          decoration: BoxDecoration(
            color: sheetBackgroundColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24.0),
              topRight: Radius.circular(24.0),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: Alignment.center,
                child: Container(
                  width: 40,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey[700],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Icon(
                Icons.check_circle_outline_rounded,
                color: titleColor,
                size: 50.0,
              ),
              const SizedBox(height: 16),
              Text(
                'Password Changed!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'You can now log in using your new password.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: contentTextColor,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(
                            color: secondaryButtonTextColor.withValues(
                                alpha: 0.5)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        foregroundColor: secondaryButtonTextColor,
                      ),
                      child: const Text('DISMISS',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryButtonColor,
                        foregroundColor: primaryButtonTextColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                      child: const Text('LOG IN NOW',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        context
                            .read<AuthBloc>()
                            .add(LogoutUser(navigateToLogin: true));
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20.0),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: const TextWidget(
          text: 'Change Your Password',
          color: Colors.white,
          fontSize: 20,
          weight: FontWeight.w600,
        ),
        backgroundColor: Colors.transparent,
        elevation: 1,
      ),
      extendBodyBehindAppBar: true,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is ChangePasswordSuccess) {
            _currentPasswordController.clear();
            _newPasswordController.clear();
            _confirmPasswordController.clear();
            _showLoginConfirmationPopover(context);
          } else if (state is ChangePasswordFailure) {
            showSnackBar(context, state.error, isError: true);
          }
        },
        child: Stack(
          children: [
            const BackgroundImageWidget(),
            Padding(
              padding: EdgeInsets.only(
                top: kToolbarHeight + MediaQuery.of(context).padding.top + 50,
                left: 20.0,
                right: 20.0,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      PasswordFieldWidget(
                        controller: _currentPasswordController,
                        hintText: 'Current Password',
                        isPassword: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your current password';
                          }
                          return null;
                        },
                        prefix: const Padding(
                          padding: EdgeInsets.all(15),
                          child: Icon(Icons.lock_person_outlined,
                              size: 20, color: ColorName.primaryColor),
                        ),
                      ),
                      const SizedBox(height: 20),
                      PasswordFieldWidget(
                        controller: _newPasswordController,
                        hintText: 'New Password',
                        isPassword: true,
                        validator: _validateNewPassword,
                        prefix: const Padding(
                          padding: EdgeInsets.all(15),
                          child: Icon(Icons.lock_outline,
                              size: 20, color: ColorName.primaryColor),
                        ),
                      ),
                      const SizedBox(height: 20),
                      PasswordFieldWidget(
                        controller: _confirmPasswordController,
                        hintText: 'Confirm New Password',
                        isPassword: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your new password';
                          }
                          if (_newPasswordController.text.isEmpty &&
                              _validateNewPassword(
                                      _newPasswordController.text) !=
                                  null) {
                            return null;
                          }
                          if (value != _newPasswordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                        prefix: const Padding(
                          padding: EdgeInsets.all(15),
                          child: Icon(Icons.lock_reset_outlined,
                              size: 20, color: ColorName.primaryColor),
                        ),
                      ),
                      const SizedBox(height: 40),
                      BlocBuilder<AuthBloc, AuthState>(
                        builder: (context, state) {
                          final isLoading = state is ChangePasswordLoading;
                          return ButtonWidget(
                            disabledColor: ColorName.primaryColor,
                            onPressed: isLoading
                                ? null
                                : () {
                                    if (_formKey.currentState!.validate()) {
                                      context.read<AuthBloc>().add(
                                            RequestChangePassword(
                                              currentPassword:
                                                  _currentPasswordController
                                                      .text,
                                              newPassword:
                                                  _newPasswordController.text,
                                            ),
                                          );
                                    }
                                  },
                            backgroundColor: ColorName.primaryColor,
                            borderRadius: BorderRadius.circular(30),
                            height: 50,
                            child: isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: ColorName.darkColor,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : const TextWidget(
                                    text: 'Change Password',
                                    color: ColorName.darkColor,
                                    fontSize: 16,
                                    weight: FontWeight.w600,
                                  ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
