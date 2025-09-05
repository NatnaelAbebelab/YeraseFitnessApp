import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:shimmer/shimmer.dart';
import 'package:yerase/bloc/course/course_bloc.dart';
import 'package:yerase/core/utils/show_snackbar.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/audio_book_card_list.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/presentation/widgets/packages_list.dart';
import 'package:yerase/presentation/widgets/meal_plans_list_widget.dart';
import 'package:yerase/presentation/widgets/text_field_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import '../../config/router.dart';
import '../../data/faq_data.dart';
import '../widgets/course_card_widgets.dart';
import '../widgets/home_tab_to_do_list.dart';
import '../widgets/shop_items_card_list.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final searchController = TextEditingController();
  int? _currentlyExpandedFAQIndex;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 50),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const TextWidget(
                text: 'Welcome To Yerase',
                color: Colors.white,
                fontSize: 24,
                weight: FontWeight.w600,
              ),
              SvgPicture.asset(
                Assets.svgs.yeraseIcon,
                width: 34,
                color: ColorName.primaryColor,
                height: 39,
              )
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              InkWell(
                onTap: () {
                  Scaffold.of(context).openDrawer();
                },
                child: SvgPicture.asset(
                  Assets.svgs.menu,
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: TextFieldWidget(
                    filledColor: Colors.white,
                    borderColor: Colors.transparent,
                    contentPadding: EdgeInsets.zero,
                    controller: searchController,
                    hintTextColor: Color(0xFFBCC1CA),
                    prefix: const Icon(
                      Icons.search,
                      size: 24,
                      color: Color(0xFFBCC1CA),
                    ),
                    hintText: 'Search'),
              )
            ],
          ),
          _buildMainPage(),
        ],
      ),
    );
  }

  _buildMainPage() {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const TextWidget(
                  text: 'Courses',
                  color: Colors.white,
                  fontSize: 18,
                ),
                InkWell(
                  onTap: () {
                    //
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextWidget(
                          text: 'See more',
                          fontSize: 12,
                          color: ColorName.primaryColor),
                      SizedBox(width: 5),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: ColorName.primaryColor,
                        size: 12,
                      )
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            BlocConsumer<CourseBloc, CourseState>(listener: (context, state) {
              if (state is CourseError) {
                showSnackBar(context, state.reason);
              }
            }, builder: (context, state) {
              if (state is CourseLoaded) {
                return SizedBox(
                  height: 270,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: state.courses.length,
                    itemBuilder: (context, index) {
                      // return CourseCardWidget(
                      //   imagePath:
                      //   'https://dev.yerasefitness.com/media/course/thumbnail/${state.courses[index].thumbnail}',
                      //   title: state.courses[index].title,
                      //   description: state.courses[index].description,
                      //   duration: state.courses[index].duration,
                      //   onTab: () {
                      //     //
                      //   },
                      // );
                      return CourseCardWidgets(
                        imagePath: 'https://dev.yerasefitness.com/media/course/thumbnail/${state.courses[index].thumbnail}',
                        title: state.courses[index].title,
                        categoryName: state.courses[index].categoryName, // Use category_name from your response
                        durationInMinutes: state.courses[index].totalDuration,  // Assuming total_duration is the correct field for duration
                        overview: state.courses[index].overview,    // Use overview from your response
                        lessonCount: state.courses[index].lessonCount,
                        onTab: () {
                          //
                        },
                        // isCourse: ... // set this based on your logic
                      );
                    },
                  ),
                );
              }
              return SizedBox(
                height: 220,
                child: ListView.builder(
                  itemCount: 3,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Shimmer.fromColors(
                          baseColor: Colors.grey[300]!,
                          highlightColor: Colors.grey[100]!,
                          child: Container(
                            height: 100,
                            width: 170,
                            color: Colors.white,
                          )),
                    );
                  },
                ),
              );
            }),
            const SizedBox(height: 30),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterButton(
                    icon: const Icon(
                    Icons.bookmark_outline,
                      size: 18,
                      color: ColorName.primaryColor,
                    ),
                    text: 'Courses',
                    onPressed: () {
                      context.pushNamed(RouteName.courses);
                    },
                  ),
                  _buildFilterButton(
                    icon: const Icon(
                      Icons.restaurant_menu,
                      size: 18,
                      color: ColorName.primaryColor,
                    ),
                    text: 'Meal Plans',
                    onPressed: () {
                      //
                    },
                  ),
                  _buildFilterButton(
                    icon: const Icon(
                      Icons.audiotrack,
                      size: 18,
                      color: ColorName.primaryColor,
                    ),
                    text: 'Audiobooks',
                    onPressed: () {
                      //
                    },
                  ),
                  _buildFilterButton(
                    icon: const Icon(
                      Icons.shopping_bag_outlined,
                      size: 18,
                      color: ColorName.primaryColor,
                    ),
                    text: 'E-commerce',
                    onPressed: () {
                    },
                  )
                ],
              ),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const TextWidget(
                  text: 'Shop Items',
                  color: Colors.white,
                  fontSize: 18,
                ),
                InkWell(
                  onTap: () {
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextWidget(
                          text: 'See more',
                          fontSize: 12,
                          color: ColorName.primaryColor),
                      SizedBox(width: 5),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: ColorName.primaryColor,
                        size: 12,
                      )
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 50),
            const ShopItemListHorizontalScroll(),
            const PackagesList(),
            const RecipesWidget(),
            const AudioBooksList(),
            const SizedBox(height: 30),
            const HomeWeeklyTodo(height: 300),
            _buildAboutUs(),
            _buildFrequentlyAskedQuestions(context),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  _buildFilterButton({
    required Widget icon,
    required String text,
    required Function() onPressed,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12)),
        onPressed: onPressed,
        child: Row(
          children: [
            icon,
            const SizedBox(width: 8),
            TextWidget(
              text: text,
              fontSize: 14,
              weight: FontWeight.w400,
            ),
          ],
        ),
      ),
    );
  }

  _buildAboutUs() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      width: 100.sw,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TextWidget(
            text: 'About Us',
            fontSize: 28,
            weight: FontWeight.bold,
            color: Colors.white,
          ),
          const SizedBox(height: 16),
          const TextWidget(
            text: 'Transform your mindset, transform your body',
            color: ColorName.primaryColor,
            weight: FontWeight.w700,
            fontSize: 22,
          ),
          const SizedBox(height: 12),
          const TextWidget(
            text:
            'We are passionate about empowering you to achieve your fitness goals. Our app combines cutting-edge technology with expert knowledge to provide personalized workout plans, progress tracking, and wellness tips.',
            color: Colors.white70,
            fontSize: 16,
            lineHeight: 1.5,
          ),
          const SizedBox(height: 30),
          _buildStatsRow(),
          const SizedBox(height: 40),
          const TextWidget(
            text: 'Meet Our Mentors',
            color: ColorName.primaryColor,
            fontSize: 22,
            weight: FontWeight.w700,
          ),
          const SizedBox(height: 20),
          _buildMentorCard(
            imageUrl: null,
            name: 'Abel Girma',
            title: 'Fitness Trainer',
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildStatItem('1.2K+', 'Happy Customers'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatItem('500+', 'Packages Sold'),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatItem('3+', 'Years Experience'),
        ),
      ],
    );
  }

  Widget _buildStatItem(String value, String label) {
    String numberPart = value;
    String? suffixPart;

    if (value.endsWith('K+') || value.endsWith('M+')) {
      numberPart = value.substring(0, value.length - 2);
      suffixPart = value.substring(value.length - 2);
    } else if (value.endsWith('K') || value.endsWith('M') || value.endsWith('+')) {
      numberPart = value.substring(0, value.length - 1);
      suffixPart = value.substring(value.length - 1);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: ColorName.primaryColor,
              fontFamily: 'YourAppFont',
            ),
            children: <TextSpan>[
              TextSpan(text: numberPart),
              if (suffixPart != null)
                TextSpan(
                  text: suffixPart,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: ColorName.primaryColor,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: TextWidget(
            text: label,
            color: Colors.white,
            fontSize: 13,
            weight: FontWeight.w500,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        )
      ],
    );
  }

  Widget _buildMentorCard({String? imageUrl, required String name, required String title}) {
    return SizedBox(
      width: 100.sw,
      child: Card(
        elevation: 4.0,
        color: const Color(0xFF2A2A3B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: const Color(0xFFD9D9D9),
                backgroundImage: imageUrl != null ? NetworkImage(imageUrl) : null,
                child: imageUrl == null
                    ? const Icon(Icons.person, size: 50, color: Colors.grey)
                    : null,
              ),
              const SizedBox(height: 15),
              TextWidget(
                text: name,
                weight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
              ),
              const SizedBox(height: 4),
              TextWidget(
                text: title,
                weight: FontWeight.w400,
                fontSize: 14,
                color: Colors.white70,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFrequentlyAskedQuestions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TextWidget(
            text: 'Frequently Asked Questions',
            color: Colors.white,
            fontSize: 20,
            weight: FontWeight.bold,
          ),
          const SizedBox(height: 10),
          if (faqList.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: TextWidget(
                  text: 'No frequently asked questions available at the moment.',
                  color: Colors.white70,
                  fontSize: 16,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: faqList.length,
              itemBuilder: (context, index) {
                final item = faqList[index];
                final bool isCurrentlyExpanded = _currentlyExpandedFAQIndex == index;

                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 8.0),
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(15.0),
                    boxShadow: isCurrentlyExpanded
                        ? [
                      BoxShadow(
                        color: ColorName.primaryColor.withOpacity(0.5),
                        blurRadius: 8.0,
                        spreadRadius: 1.0,
                        offset: const Offset(0, 1),
                      ),
                    ]
                        : [],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15.0),
                    child: ExpansionTile(
                      key: PageStorageKey('faq_item_$index'),
                      initiallyExpanded: isCurrentlyExpanded,
                      backgroundColor: Colors.transparent,
                      collapsedBackgroundColor: Colors.transparent,
                      iconColor: ColorName.primaryColor,
                      collapsedIconColor: Colors.white70,
                      tilePadding: const EdgeInsets.symmetric(
                          horizontal: 20.0, vertical: 12.0),
                      childrenPadding: const EdgeInsets.fromLTRB(
                          20.0, 0, 20.0, 16.0),
                      shape: const Border(),
                      collapsedShape: const Border(),
                      title: TextWidget(
                        text: item.question,
                        color: Colors.white,
                        fontSize: 16,
                        weight: FontWeight.w600,
                      ),
                      onExpansionChanged: (bool expanding) {
                        setState(() {
                          if (expanding) {
                            _currentlyExpandedFAQIndex = index;
                          } else {
                            if (_currentlyExpandedFAQIndex == index) {
                              _currentlyExpandedFAQIndex = null;
                            }
                          }
                        });
                      },
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: TextWidget(
                            text: item.answer,
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 14,
                            lineHeight: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
