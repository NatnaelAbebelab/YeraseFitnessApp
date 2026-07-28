import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import '../../bloc/profile/profile_bloc.dart';
import '../../data/get_me_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  UserProfile? _userProfile;

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(const FetchUserProfile());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          onPressed: () {
            context.pop();
          },
          icon: const Icon(
            Icons.arrow_back_ios_new_outlined,
            color: ColorName.primaryColor,
          ),
        ),
        leadingWidth: 30,
        title: const TextWidget(
          text: 'Settings',
          color: Colors.white,
        ),
      ),
      body: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileFetchSuccess) {
            setState(() {
              _userProfile = state.userProfile;
            });
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: () {
                            context.pushNamed(RouteName.editProfile);
                          },
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.black, width: 2),
                              shape: BoxShape.circle,
                              color: ColorName.primaryColor,
                            ),
                            child: const Icon(
                              Icons.mode_edit_outline_outlined,
                              size: 18,
                            ),
                          ),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextWidget(
                        text: _userProfile != null
                            ? "${_userProfile!.firstName} ${_userProfile!.lastName}"
                            : 'Loading...',
                        color: Colors.white,
                        fontSize: 20,
                      ),
                      TextWidget(
                        text: _userProfile?.email ?? '',
                        color: ColorName.primaryColor,
                        fontSize: 16,
                      ),
                    ],
                  )
                ],
              ),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 30),
                  padding: const EdgeInsets.all(15),
                  width: 100.sw,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const TextWidget(
                        text: 'General Settings',
                        fontSize: 20,
                        weight: FontWeight.w600,
                      ),
                      _buildSettingButton(
                        icon: Assets.svgs.theme,
                        title: 'Branding',
                        suffix: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 18,
                          color: Colors.grey,
                        ),
                      ),
                      _buildSettingButton(
                        icon: Assets.svgs.language,
                        title: 'Language',
                        suffix: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 18,
                          color: Colors.grey,
                        ),
                      ),
                      _buildSettingButton(
                        icon: Assets.svgs.notification,
                        title: 'Notification',
                        suffix: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 18,
                          color: Colors.grey,
                        ),
                      ),
                      _buildSettingButton(
                        icon: Assets.svgs.resetPassword,
                        title: 'Reset Password',
                        suffix: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 18,
                          color: Colors.grey,
                        ),
                      ),
                      _buildSettingButton(
                        icon: Assets.svgs.sound,
                        title: 'Sound Effect',
                      ),
                      _buildSettingButton(
                        icon: Assets.svgs.message,
                        title: 'Motivational messages',
                      ),
                      _buildSettingButton(
                        icon: Assets.svgs.payment,
                        title: 'Payment Methods',
                      ),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  InkWell _buildSettingButton(
      {required String icon, required String title, Widget? suffix}) {
    return InkWell(
      onTap: () {
        //
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: Row(
          children: [
            SvgPicture.asset(icon),
            const SizedBox(width: 10),
            TextWidget(
              text: title,
              fontSize: 16,
              weight: FontWeight.w400,
            ),
            const Spacer(),
            Visibility(
              visible: suffix != null,
              child: suffix ?? const SizedBox.shrink(),
            )
          ],
        ),
      ),
    );
  }
}
