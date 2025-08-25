import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/bloc/meal-plans/meal_plans_bloc.dart';
import 'package:yerase/bloc/meal-plans/meal_plans_event.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

import '../../bloc/course/course_bloc.dart';
import '../../bloc/shop/items/item_bloc.dart';
import '../../bloc/shop/items/item_event.dart';
import '../tabs/course_tab.dart';
import '../tabs/home_tab.dart';
import '../tabs/shop_tab.dart';
import '../widgets/floating_action_bubble.dart'
    show Bubble, FloatingActionBubble;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int index = 0;
  int selectedDrawerindex = 0;
  bool showAddMenu = false;
  late Animation<double> _animation;
  late AnimationController _animationController;

  @override
  void initState() {
    context.read<CourseBloc>().add(GetCourses());
    context.read<ShopItemBloc>().add(LoadShopItems());
    context.read<MealPlanBloc>().add(LoadMealPlans());
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );

    final curvedAnimation =
        CurvedAnimation(curve: Curves.easeInOut, parent: _animationController);
    _animation = Tween<double>(begin: 0, end: 1).animate(curvedAnimation);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Stack(
          children: [
            const BackgroundImageWidget(),
            switch (index) {
              (0) => const HomeTab(),
              (1) => const CourseTab(),
              (2) => const ShopTab(),
              (_) => const HomeTab(),
            },
            Positioned.fill(
              bottom: 0,
              right: 0,
              child: Align(
                alignment: Alignment.bottomRight,
                child: Visibility(
                  visible: showAddMenu,
                  maintainSize: true, // Keeps its size
                  maintainAnimation: true,
                  maintainState: true,

                  child: FloatingActionBubble(
                    // Menu items
                    items: <Bubble>[
                      // Floating action menu item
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
                        title: "Progress",
                        iconColor: Colors.black,
                        bubbleColor: ColorName.primaryColor,
                        icon: Icons.trending_up_sharp,
                        titleStyle:
                        const TextStyle(fontSize: 16, color: Colors.black),
                        onPress: () {
                          context.pushNamed(RouteName.myProgress);
                          _animationController.reverse();
                        },
                      ),
                      // Floating action menu item
                      Bubble(
                        title: "Audiobook",
                        iconColor: Colors.black,
                        bubbleColor: ColorName.primaryColor,
                        icon: Icons.headphones,
                        titleStyle:
                        const TextStyle(fontSize: 16, color: Colors.black),
                        onPress: () {
                          context.pushNamed(RouteName.playlist);
                          _animationController.reverse();
                        },
                      ),
                      //Floating action menu item
                      Bubble(
                        title: "Meal Plan",
                        iconColor: Colors.black,
                        bubbleColor: ColorName.primaryColor,
                        icon: Icons.receipt,
                        titleStyle:
                        const TextStyle(fontSize: 16, color: Colors.black),
                        onPress: () {
                          context.pushNamed(RouteName.recipe);
                          _animationController.reverse();
                        },
                      ),
                    ],
                    animation: _animation,

                    // On pressed change animation state
                    onPress: () {},

                    // Floating Action button Icon color
                    iconColor: Colors.transparent,

                    // Flaoting Action button Icon
                    iconData: Icons.add,

                    backGroundColor: Colors.transparent,
                  ),
                ),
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
                Stack(
                  children: [
                    Container(
                      width: 102,
                      height: 102,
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
                          context.pop();
                          context.pushNamed(RouteName.editProfile);
                        },
                        child: Container(
                          width: 36,
                          height: 36,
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
                const SizedBox(height: 40),
                _buildDrawerButton(
                  0,
                  Assets.svgs.progress,
                  'My Progress ',
                  onTab: () {
                    context.pushNamed(RouteName.myProgress);
                  },
                ),
                _buildDrawerButton(
                  1,
                  Assets.svgs.tasks,
                  'Todo list  ',
                  onTab: () {
                    context.pushNamed(RouteName.todo);
                  },
                ),
                _buildDrawerButton(
                  2,
                  Assets.svgs.shop,
                  'Cart',
                  onTab: () {
                    //
                  },
                ),
                _buildDrawerButton(
                  3,
                  Assets.svgs.playlist,
                  'Playlist',
                  onTab: () {
                    context.pushNamed(RouteName.myPlaylist);
                  },
                ),
                _buildDrawerButton(
                  4,
                  Assets.svgs.settings,
                  'Settings',
                  onTab: () {
                    context.pushNamed(RouteName.profile);
                  },
                ),
                const Spacer(),
                InkWell(
                  onTap: () {
                    //
                  },
                  child: Row(
                    children: [
                      SvgPicture.asset(Assets.svgs.logout),
                      const SizedBox(width: 20),
                      const TextWidget(
                        text: 'Log out',
                        color: Colors.white,
                      )
                    ],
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
          items: [
            CurvedNavigationBarItem(
              child: SvgPicture.asset(
                Assets.svgs.home,
                color: Colors.black,
              ),
              label: index != 0 ? null : 'Home',
              labelStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
            CurvedNavigationBarItem(
              child: SvgPicture.asset(
                Assets.svgs.course,
                color: Colors.black,
              ),
              label: index != 1 ? null : 'Course',
              labelStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
            CurvedNavigationBarItem(
              child: SvgPicture.asset(
                Assets.svgs.shop,
                color: Colors.black,
              ),
              label: index != 2 ? null : 'Shop',
              labelStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
            const CurvedNavigationBarItem(
              child: Icon(Icons.add),
              label: null,
              labelStyle: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          onTap: (i) {
            if (i == 3) {
              setState(() {
                showAddMenu = true;
              });
              _animationController.isCompleted
                  ? _animationController.reverse()
                  : _animationController.forward();
            } else {
              _animationController.reverse();
              setState(() {
                index = i;
                showAddMenu = false;
              });
            }
          },
        ));
  }

  _buildDrawerButton(int index, String icon, String text,
      {required Function onTab}) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedDrawerindex = index;
        });
        onTab();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: index == selectedDrawerindex ? Colors.white : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            SvgPicture.asset(icon),
            const SizedBox(width: 15),
            TextWidget(
              text: text,
              color: selectedDrawerindex == index ? Colors.black : Colors.white,
            )
          ],
        ),
      ),
    );
  }
}
