import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../widgets/confirmation_dialog_bottom_sheet.dart';
import '../widgets/floating_action_bubble.dart'
    show Bubble, FloatingActionBubble;

class ScaffoldWithNavBar extends StatefulWidget {
  final Widget child;

  const ScaffoldWithNavBar({super.key, required this.child});

  @override
  State<ScaffoldWithNavBar> createState() => _ScaffoldWithNavBarState();
}

class _ScaffoldWithNavBarState extends State<ScaffoldWithNavBar>
    with SingleTickerProviderStateMixin {
  late Animation<double> _animation;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(CheckAuthStatus());
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );

    final curvedAnimation =
        CurvedAnimation(curve: Curves.easeInOut, parent: _animationController);
    _animation = Tween<double>(begin: 0, end: 1).animate(curvedAnimation);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();

    if (location.startsWith(RouteName.courses)) {
      return 1;
    }
    if (location.startsWith(RouteName.items)) {
      return 2;
    }
    if (location.startsWith(RouteName.home)) {
      return 0;
    }
    return 0;
  }

  int _calculateDrawerIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();

    if (location.startsWith(RouteName.courses)) return 0;
    if (location.startsWith(RouteName.mealplans)) return 1;
    if (location.startsWith(RouteName.audioBooks)) return 2;
    if (location.startsWith(RouteName.items)) return 3;
    if (location.startsWith(RouteName.cartScreen)) return 4;
    if (location.startsWith(RouteName.wishlistScreen)) return 5;
    if (location.startsWith(RouteName.paymentMethods)) return 6;
    if (location.startsWith(RouteName.todo)) return 7;
    if (location.startsWith(RouteName.profile)) return 8;
    return -1;
  }

  void _onItemTapped(int index) {
    if (index == 3) {
      _animationController.isCompleted
          ? _animationController.reverse()
          : _animationController.forward();
      return;
    }

    if (_animationController.isAnimating || _animationController.isCompleted) {
      _animationController.reverse();
    }

    if (index == _calculateSelectedIndex(context)) return;

    switch (index) {
      case 0:
        context.goNamed(RouteName.shellHome);
        break;
      case 1:
        context.goNamed(RouteName.shellCourses);
        break;
      case 2:
        context.goNamed(RouteName.shellItems);
        break;
    }
  }

  void _showLogoutConfirmationDialog(BuildContext context) {
    showReusableConfirmationBottomSheet(
      context: context,
      iconData: Icons.logout_rounded,
      iconColor: Colors.redAccent,
      title: 'Log Out',
      description: 'Are you sure you want to log out?',
      backgroundColor: ColorName.darkColor,
      actions: [
        BottomSheetAction(
          text: 'CANCEL',
          onPressed: () {},
          isPrimary: false,
        ),
        BottomSheetAction(
          text: 'LOG OUT',
          onPressed: () {
            context.read<AuthBloc>().add(LogoutUser());
          },
          isPrimary: true,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final int currentIndex = _calculateSelectedIndex(context);

    return Scaffold(
      body: Stack(
        children: [
          widget.child,
          Positioned(
            bottom: 0,
            right: 0,
            left: 0,
            child: FloatingActionBubble(
              items: <Bubble>[
                Bubble(
                  title: "Todo",
                  iconColor: Colors.black,
                  bubbleColor: ColorName.primaryColor,
                  icon: Icons.list_alt_sharp,
                  titleStyle:
                      const TextStyle(fontSize: 16, color: Colors.black),
                  onPress: () {
                    _animationController.reverse();
                    context.pushNamed(RouteName.todo);
                  },
                ),
                Bubble(
                  title: "Calorie",
                  iconColor: Colors.black,
                  bubbleColor: ColorName.primaryColor,
                  icon: Icons.calculate_outlined,
                  titleStyle:
                      const TextStyle(fontSize: 16, color: Colors.black),
                  onPress: () {
                    context.pushNamed(RouteName.calorieCalculator); //myProgress
                    _animationController.reverse();
                  },
                ),
              ],
              animation: _animation,
              onPress: () {},
              iconData: Icons.add,
              backGroundColor: Colors.transparent,
              iconColor: Colors.transparent,
            ),
          ),
        ],
      ),
      drawer: Drawer(
        width: 75.sw,
        child: Container(
          height: 100.sh,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 35),
          color: Colors.black,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                    onPressed: () {
                      context.pop();
                    },
                    icon: const Icon(
                      Icons.close,
                      color: ColorName.primaryColor,
                    )),
              ),
              const SizedBox(height: 15),
              Assets.images.yearseLogo.image(
                width: 130,
              ),
              const SizedBox(height: 40),

              // Profile Picture Avatar is commented out as requested
              /*
                const SizedBox(height: 40),
                */
              _buildDrawerButton(
                context,
                0,
                Icons.video_library_outlined,
                'Courses',
                onTab: () {
                  context.goNamed(RouteName.shellCourses);
                },
              ),
              _buildDrawerButton(
                context,
                1,
                Icons.restaurant_menu_outlined,
                'Meal Plans',
                onTab: () {
                  context.pushNamed(RouteName.mealplans);
                },
              ),
              _buildDrawerButton(
                context,
                2,
                Icons.headset_mic_outlined,
                'Audiobooks',
                onTab: () {
                  context.pushNamed(RouteName.audioBooks);
                },
              ),
              _buildDrawerButton(
                context,
                3,
                Icons.shopping_bag_outlined,
                'Shop',
                onTab: () {
                  context.goNamed(RouteName.shellItems);
                },
              ),
              _buildDrawerButton(
                context,
                4,
                Icons.shopping_cart_outlined,
                'My Cart',
                onTab: () {
                  context.pushNamed(RouteName.cartScreen);
                },
              ),
              _buildDrawerButton(
                context,
                5,
                Icons.favorite_border,
                'My Wishlist',
                onTab: () {
                  context.pushNamed(RouteName.wishlistScreen);
                },
              ),
              _buildDrawerButton(
                context,
                6,
                Icons.payment_outlined,
                'Payment Methods',
                onTab: () {
                  context.pushNamed(RouteName.paymentMethods);
                },
              ),
              _buildDrawerButton(
                context,
                7,
                Icons.playlist_add_check,
                'Todo list',
                onTab: () {
                  context.pushNamed(RouteName.todo);
                },
              ),
              _buildDrawerButton(
                context,
                8,
                Icons.settings_outlined,
                'Profile & Settings',
                onTab: () {
                  context.pushNamed(RouteName.profile);
                },
              ),

              const Spacer(),

              InkWell(
                onTap: () {
                  _showLogoutConfirmationDialog(context);
                },
                child: BlocListener<AuthBloc, AuthState>(
                  listener: (context, state) {
                    if (state is LogoutSuccess) {
                      context.goNamed(RouteName.login);
                    } else if (state is LogoutFailure) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Logout failed: ${state.error}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout,
                        color: Colors.red.shade400,
                      ),
                      const SizedBox(width: 20),
                      TextWidget(
                        text: 'Log out',
                        color: Colors.red.shade400,
                        weight: FontWeight.w600,
                      )
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.transparent,
        color: Colors.white,
        height: 65,
        buttonBackgroundColor: ColorName.primaryColor,
        index: currentIndex,
        items: [
          CurvedNavigationBarItem(
            child: Icon(Icons.home_outlined,
                //color: currentIndex == 0 ? ColorName.primaryColor : Colors.black,
                color: ColorName.darkColor,
                size: 28),
            label: currentIndex == 0 ? 'Home' : null,
            labelStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          CurvedNavigationBarItem(
            child: Icon(Icons.video_library_outlined,
                //color: currentIndex == 1 ? ColorName.primaryColor : Colors.black,
                color: ColorName.darkColor,
                size: 28),
            label: currentIndex == 1 ? 'Courses' : null,
            labelStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          CurvedNavigationBarItem(
            child: Icon(Icons.shopping_bag_outlined,
                //color: currentIndex == 2 ? ColorName.primaryColor : Colors.black,
                color: ColorName.darkColor,
                size: 28),
            label: currentIndex == 2 ? 'Shop' : null,
            labelStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const CurvedNavigationBarItem(
            child: Icon(Icons.add, size: 28),
            label: null,
          ),
        ],
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildDrawerButton(BuildContext context, int index, IconData icon, String text,
      {required Function() onTab}) {
    final int currentDrawerIndex = _calculateDrawerIndex(context);
    return InkWell(
      onTap: () {
        context.pop();
        onTab();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: index == currentDrawerIndex
              ? ColorName.primaryColor.withValues(alpha: 0.9)
              : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 24,
              color: currentDrawerIndex == index ? Colors.black : Colors.white,
            ),
            const SizedBox(width: 20),
            TextWidget(
              text: text,
              color: currentDrawerIndex == index ? Colors.black : Colors.white,
              weight: currentDrawerIndex == index
                  ? FontWeight.w600
                  : FontWeight.normal,
              fontSize: 16,
            )
          ],
        ),
      ),
    );
  }
}
