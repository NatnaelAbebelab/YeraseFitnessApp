import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wheel_picker/wheel_picker.dart';
import 'package:yerase/bloc/auth/auth_bloc.dart';
import 'package:yerase/core/utils/show_snackbar.dart';
import 'package:yerase/data/user_model.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/loading_widget.dart';
import '../../config/router.dart';
import '../../gen/assets.gen.dart';
import '../../gen/colors.gen.dart';
import '../widgets/button_widget.dart';
import '../widgets/text_widget.dart';

class WeightSelectorScreen extends StatefulWidget {
  final UserModel userModel;
  const WeightSelectorScreen({super.key, required this.userModel});

  @override
  State<WeightSelectorScreen> createState() => _WeightSelectorScreenState();
}

class _WeightSelectorScreenState extends State<WeightSelectorScreen> {
  final List<int> weights = List.generate(126, (index) => 25 + index); // 25–150 kg
  int currentIndex = 26; // Initial weight: 51 kg

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const BackgroundImageWidget(),
          _buildWeightSelector(context),
        ],
      ),
    );
  }

  Widget _buildWeightSelector(BuildContext context) {
    return Container(
      width: 100.sw,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 100),
          SvgPicture.asset(
            Assets.svgs.yeraseIcon,
            width: 60,
            colorFilter: const ColorFilter.mode(
              ColorName.primaryColor,
              BlendMode.srcIn,
            ),
          ),
          const SizedBox(height: 35),
          const TextWidget(
            text: 'What’s your weight?',
            fontSize: 32,
            weight: FontWeight.w400,
            color: Colors.white,
          ),
          const SizedBox(height: 10),
          const TextWidget(
            text: 'This helps us create your personalized plan',
            color: ColorName.primaryColor,
            fontSize: 16,
            weight: FontWeight.w300,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: WheelPicker(
              style: const WheelPickerStyle(
                itemExtent: 40,
                surroundingOpacity: 0.4,
                diameterRatio: 3,
              ),
              itemCount: weights.length,
              looping: false,
              initialIndex: currentIndex,
              onIndexChanged: (index, interactionType) {
                setState(() {
                  currentIndex = index;
                });
              },
              builder: (context, index) {
                return TextWidget(
                  text: '${weights[index]} Kg',
                  color: Colors.white,
                  fontSize: 32,
                );
              },
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: BlocConsumer<AuthBloc, AuthState>(
              listener: (context, state) {
                if (state is CreateAccountSuccess) {
                  _setAccountCreatedTrue();
                  context.pushNamed(
                    RouteName.activation,
                    extra: {'email': state.email},
                  );
                } else if (state is CreateAccountFail) {
                  showSnackBar(context, state.reason, isError: true);
                }
              },
              builder: (context, state) {
                return ButtonWidget(
                  width: 40.sw,
                  child: state is CreateAccountLoading
                      ? const LoadingWidget()
                      : const TextWidget(
                    text: 'Done',
                    fontSize: 20,
                    weight: FontWeight.w600,
                  ),
                  onPressed: () {
                    context.read<AuthBloc>().add(CreateAccount(
                      age: widget.userModel.age ?? 18,
                      firstName: widget.userModel.firstName ?? '',
                      lastName: widget.userModel.lastName ?? '',
                      email: widget.userModel.email ?? '',
                      password: widget.userModel.password ?? '',
                      phone: widget.userModel.phone ?? '',
                      weight: weights[currentIndex].toDouble(),
                      height: widget.userModel.height ?? 180,
                      gender: widget.userModel.gender ?? '',
                    ));
                    // context.goNamed(RouteName.home);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  Future<void> _setAccountCreatedTrue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('accountCreated', true);
  }
}