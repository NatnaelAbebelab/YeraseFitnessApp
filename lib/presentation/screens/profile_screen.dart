import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/bloc/auth/auth_bloc.dart' hide FetchUserProfile;
import 'package:yerase/config/router.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/core/utils/show_snackbar.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import '../../bloc/profile/profile_bloc.dart';
import '../../core/constants/url_constants.dart';
import '../../data/get_me_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile? _userProfile;
  bool _isLoadingProfile = true;

  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(const FetchUserProfile());
  }

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double appBarHeight = kToolbarHeight;
    final double totalTopPadding = statusBarHeight + appBarHeight;

    return Scaffold(
      appBar: AppBar(
        title: const TextWidget(
          text: 'Profile & Settings',
          color: Colors.white,
          fontSize: 20,
          weight: FontWeight.w600,
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileFetchSuccess) {
            setState(() {
              _userProfile = state.userProfile;
              _isLoadingProfile = false;
            });
          } else if (state is ProfileFetchFailure) {
            setState(() {
              _isLoadingProfile = false;
            });
          }
        },
        child: Stack(
          children: [
            const BackgroundImageWidget(),
            Padding(
              padding: EdgeInsets.only(top: totalTopPadding),
              child: ListView(
                padding: EdgeInsets.only(
                  top: 10,
                  left: 0,
                  right: 0,
                  bottom: 20,
                ),
                children: <Widget>[
                  if (_isLoadingProfile)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40.0),
                        child: CircularProgressIndicator(color: ColorName.primaryColor),
                      ),
                    )
                  else if (_userProfile != null)
                    _buildUserProfileHeader(
                        context,
                        "${_userProfile!.firstName} ${_userProfile!.lastName}",
                        _userProfile!.email,
                        _userProfile!.profile.isNotEmpty
                            ? profilePicUrl + _userProfile!.profile
                            : '${profilePicUrl}user-11.jpg'
                    )
                  else
                    _buildUserProfileHeader(
                      context,
                      "User Name",
                      "user@example.com",
                      null,
                    ),

                  _buildSectionTitle(context, 'Account'),
                  _buildProfileOptionTile(
                    context,
                    icon: Icons.edit_outlined,
                    title: 'Edit Profile',
                    onTap: () {
                      context.pushNamed(RouteName.editProfile);
                    },
                  ),
                  _buildProfileOptionTile(
                    context,
                    icon: Icons.lock_outline,
                    title: 'Change Password',
                    onTap: () {
                      context.pushNamed(RouteName.changePassword);
                    },
                  ),
                  const Divider(color: Colors.grey, indent: 16, endIndent: 16),

                  _buildSectionTitle(context, 'My Subscription'),
                  _buildProfileOptionTile(
                    context,
                    icon: Icons.subscriptions_outlined,
                    title: 'View Subscription',
                    subtitle: 'Check your active package and benefits',
                    onTap: () {
                      context.pushNamed(RouteName.subscriptionDetail);
                    },
                  ),
                  const Divider(color: Colors.grey, indent: 16, endIndent: 16),

                  _buildSectionTitle(context, 'Activity'),
                  _buildProfileOptionTile(
                    context,
                    icon: Icons.history_outlined,
                    title: 'Transaction History',
                    subtitle: 'View your subscription and e-commerce payments',
                    onTap: () {
                      context.pushNamed(RouteName.transactionHistory);
                    },
                  ),
                  const Divider(color: Colors.grey, indent: 16, endIndent: 16),

                  _buildSectionTitle(context, 'Support & Info'),
                  _buildProfileOptionTile(
                    context,
                    icon: Icons.help_outline,
                    title: 'Help & Support',
                    onTap: () {
                      // Navigate to Help/FAQ screen or open a web link
                    },
                  ),
                  _buildProfileOptionTile(
                    context,
                    icon: Icons.info_outline,
                    title: 'About Yerase',
                    onTap: () {
                      //context.pushNamed(RouteName.aboutUs);
                    },
                  ),
                  _buildProfileOptionTile(
                    context,
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Policy',
                    onTap: () {
                      // Open Privacy Policy URL
                    },
                  ),
                  const SizedBox(height: 30),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                    child: BlocListener<AuthBloc, AuthState>(
                      listener: (context, state) {
                        if (state is LogoutSuccess) {
                          showSnackBar(context, 'Successfully logged out.');
                          context.goNamed(RouteName.login);
                        } else if (state is LogoutFailure) {
                          showSnackBar(context, state.error, isError: true);
                        }
                      },
                      child: ButtonWidget(
                        onPressed: () {
                          _showLogoutConfirmationDialog(context);
                        },
                        backgroundColor: Colors.redAccent,
                        child: const TextWidget(
                          text: 'Log Out',
                          color: ColorName.darkColor,
                          fontSize: 16,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildUserProfileHeader(BuildContext context, String name, String email, String? profileImageUrl) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: <Widget>[
          CircleAvatar(
            radius: 50,
            backgroundColor: ColorName.blurWhiteColor.withOpacity(0.3),
            backgroundImage: profileImageUrl != null && profileImageUrl.isNotEmpty
                ? NetworkImage(profileImageUrl)
                : null,
            child: (profileImageUrl == null || profileImageUrl.isEmpty)
                ? const Icon(Icons.person, size: 50, color: ColorName.primaryColor)
                : null,
          ),
          const SizedBox(height: 12),
          TextWidget(
            text: name,
            fontSize: 22,
            weight: FontWeight.bold,
            color: Colors.white,
          ),
          const SizedBox(height: 4),
          TextWidget(
            text: email,
            fontSize: 15,
            color: Colors.white70,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 8.0),
      child: TextWidget(
        text: title.toUpperCase(),
        fontSize: 15,
        weight: FontWeight.w600,
        color: ColorName.blurWhiteColor,
      ),
    );
  }

  Widget _buildProfileOptionTile(
      BuildContext context, {
        required IconData icon,
        required String title,
        String? subtitle,
        required VoidCallback onTap,
      }) {
    return ListTile(
      leading: Icon(icon, color: ColorName.primaryColor.withOpacity(0.8), size: 26),
      title: TextWidget(
        text: title,
        color: Colors.white,
        fontSize: 17,
        weight: FontWeight.w500,
      ),
      subtitle: subtitle != null
          ? TextWidget(
        text: subtitle,
        color: Colors.white70,
        fontSize: 13,
      )
          : null,
      trailing: const Icon(Icons.arrow_forward_ios, color: ColorName.blurWhiteColor, size: 16),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
    );
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: ColorName.darkColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.0)),
          title: const TextWidget(text: 'Log Out', color: Colors.white, fontSize: 18, weight: FontWeight.w600),
          content: const TextWidget(text: 'Are you sure you want to log out?', color: Colors.white70),
          actions: <Widget>[
            TextButton(
              child: const TextWidget(text: 'Cancel', color: Colors.white70),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const TextWidget(text: 'Log Out', color: Colors.redAccent, weight: FontWeight.bold),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.read<AuthBloc>().add(LogoutUser());
              },
            ),
          ],
        );
      },
    );
  }
}
