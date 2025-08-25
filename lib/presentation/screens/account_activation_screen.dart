import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/bloc/auth/auth_bloc.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/loading_widget.dart';
import 'package:yerase/presentation/widgets/text_field_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/presentation/widgets/secondary-button.dart';
import '../../core/utils/show_snackbar.dart';
import '../widgets/background_image_widget.dart';

class ActivationCodeScreen extends StatefulWidget {
  final String email;

  const ActivationCodeScreen({super.key, required this.email});

  @override
  State<ActivationCodeScreen> createState() => _ActivationCodeScreenState();
}

class _ActivationCodeScreenState extends State<ActivationCodeScreen> {
  final List<TextEditingController> controllers =
  List.generate(5, (_) => TextEditingController());
  final List<FocusNode> focusNodes = List.generate(5, (_) => FocusNode());

  final List<Color> borderColors = List.generate(5, (_) => Colors.grey);

  final activationFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    for (int i = 0; i < focusNodes.length; i++) {
      focusNodes[i].addListener(() {
        if (focusNodes[i].hasFocus) {
          setState(() {
            borderColors[i] = Colors.grey;
          });
        }
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(focusNodes[0]);
    });
  }

  @override
  void dispose() {
    for (var c in controllers) {
      c.dispose();
    }
    for (var f in focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _onCodeChanged(int index, String value) {
    if (value.isNotEmpty) {
      if (!RegExp(r'^[0-9]$').hasMatch(value)) {
        controllers[index].clear();
        return;
      }

      if (index < 4) {
        FocusScope.of(context).requestFocus(focusNodes[index + 1]);
      } else {
        _submitActivationCode();
      }
    }
    setState(() {});
  }

  void _onKeyPressed(int index, RawKeyEvent event) {
    if (event is RawKeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace) {
      if (controllers[index].text.isEmpty && index > 0) {
        controllers[index - 1].clear();
        FocusScope.of(context).requestFocus(focusNodes[index - 1]);
      } else {
        controllers[index].clear();
      }
    }
  }

  String _getActivationCode() {
    return controllers.map((c) => c.text).join();
  }

  void _submitActivationCode() {
    if (activationFormKey.currentState!.validate()) {
      final code = _getActivationCode();

      context.read<AuthBloc>().add(
        VerifyActivationCode(
          code: code,
          email: widget.email,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final allFilled = controllers.every((c) => c.text.isNotEmpty);
    return Scaffold(
      body: Stack(
        children: [
          const BackgroundImageWidget(),
          SizedBox(
            width: 100.sw,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Form(
                key: activationFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    const TextWidget(
                      text: 'Activate Your Account',
                      fontSize: 32,
                      color: Colors.white,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                        children: [
                          const TextSpan(text: "We've sent a 5-digit code to\n"),
                          TextSpan(
                            text: widget.email,
                            style: const TextStyle(
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(5, (index) {
                        return SizedBox(
                          width: 50,
                          child: RawKeyboardListener(
                            focusNode: FocusNode(),
                            onKey: (event) => _onKeyPressed(index, event),
                            child: TextFieldWidget(
                              controller: controllers[index],
                              hintText: '',
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'OTP Code is required';
                                } else if (!RegExp(r'^[0-9]$').hasMatch(value)) {
                                  setState(() => borderColors[index] = Colors.red);
                                  return ' ';
                                }
                                setState(() => borderColors[index] = Colors.grey);
                                return null;
                              },

                              onChanged: (value) =>
                                  _onCodeChanged(index, value),
                              borderColor: borderColors[index],
                              borderRadius: BorderRadius.circular(8),
                              focusNode: focusNodes[index],
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 40),
                    BlocConsumer<AuthBloc, AuthState>(
                      listener: (context, state) {
                        if (state is ActivationSuccess) {
                          showSnackBar(
                              context, 'Your Account is activated successfully!');
                          context.goNamed(RouteName.login);
                        } else if (state is ActivationFail) {
                          showSnackBar(context, state.reason, isError: true);
                          setState(() {
                            for (int i = 0; i < borderColors.length; i++) {
                              borderColors[i] = Colors.red;
                            }
                          });
                        }
                      },
                      builder: (context, state) {
                        return allFilled
                            ? ButtonWidget(
                          width: 40.sw,
                          onPressed: _submitActivationCode,
                          child: state is ActivationLoading
                              ? const LoadingWidget()
                              : const TextWidget(
                            text: 'Verify',
                            fontSize: 20,
                            weight: FontWeight.w600,
                          ),
                        )
                            : const SizedBox.shrink();
                      },
                    ),

                    const SizedBox(height: 20),
                    SecondaryButton(
                      onPressed: () {
                        context.read<AuthBloc>().add(
                            ResendActivationCode(email: widget.email)
                        );
                        showSnackBar(context, 'Code resent to ${widget.email}.');
                      },
                      child: const TextWidget(
                        text: 'Resend Code',
                        type: TextType.small,
                        color: Colors.white,
                      ),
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
