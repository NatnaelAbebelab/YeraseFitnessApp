import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/audio_book_card_list.dart';
import 'package:yerase/presentation/widgets/audio_books_widget.dart';
import 'package:yerase/presentation/widgets/course_card_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class PlaylistScreen extends StatefulWidget {
  const PlaylistScreen({super.key});

  @override
  State<PlaylistScreen> createState() => _PlaylistScreenState();
}

class _PlaylistScreenState extends State<PlaylistScreen> {
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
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
              Icons.arrow_back_ios_new,
              color: ColorName.primaryColor,
            )),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const TextWidget(
                  text: 'Audiobook',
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
            _buildMainPage(),
          ],
        ),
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
                  text: 'For you',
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
            const SizedBox(height: 15),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  CourseCardWidget(
                    imagePath: Assets.images.playlist1.path,
                    title: 'Mindfulness',
                    description: 'exercise for everyone',
                    duration: 7,
                    onTab: () {
                      context.pushNamed(RouteName.playlistDetail);
                    },
                  ),
                  CourseCardWidget(
                    imagePath: Assets.images.playlist2.path,
                    title: 'Breathing exercise',
                    description: '5 steps process to practice your breath',
                    duration: 7,
                    onTab: () {
                      context.pushNamed(RouteName.playlistDetail);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterButton(
                    icon: Assets.svgs.music,
                    text: 'Music',
                    onPressed: () {
                      //
                    },
                  ),
                  _buildFilterButton(
                    icon: Assets.svgs.deskLamp,
                    text: 'Deep work',
                    onPressed: () {
                      //
                    },
                  ),
                  _buildFilterButton(
                    icon: Assets.svgs.sleepingBaby,
                    text: 'Sleep',
                    onPressed: () {
                      //
                    },
                  ),
                  _buildFilterButton(
                    icon: Assets.svgs.spaRocks,
                    text: 'Meditation',
                    onPressed: () {
                      //
                    },
                  ),
                ],
              ),
            ),
            const AudioBooksList(),
          ],
        ),
      ),
    );
  }

  _buildFilterButton({
    required String icon,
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
            SvgPicture.asset(icon),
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
}
