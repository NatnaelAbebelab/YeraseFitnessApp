import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../config/router.dart';
import '../../gen/assets.gen.dart';
import '../../gen/colors.gen.dart';
import '../widgets/text_widget.dart';

class PlaylistDetailScreen extends StatefulWidget {
  const PlaylistDetailScreen({super.key});

  @override
  State<PlaylistDetailScreen> createState() => _PlaylistDetailScreenState();
}

class _PlaylistDetailScreenState extends State<PlaylistDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            child: Stack(
              children: [
                Assets.images.playlist3.image(),
                Positioned(
                  top: 0,
                  bottom: 0,
                  left: 0,
                  right: 50,
                  child: Align(
                    child: Assets.images.yearseLogo.image(
                      width: 170,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 30,
            left: 10,
            child: IconButton(
              onPressed: () {
                context.pop();
              },
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: ColorName.primaryColor,
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Align(
              child: Container(
                height: 65.sh,
                width: 100.sw,
                padding: const EdgeInsets.all(15),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const TextWidget(
                      text: 'Daily Meditation',
                      fontSize: 24,
                      weight: FontWeight.w600,
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          Assets.images.background.image(
                            fit: BoxFit.cover,
                          ),
                          SizedBox(
                            width: 100.sw,
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 20),
                                  Row(
                                    children: [
                                      Container(
                                        width: 52,
                                        height: 52,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.grey,
                                        ),
                                        child: Assets.images.playlistProfile
                                            .image(),
                                      ),
                                      const SizedBox(width: 10),
                                      const Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          TextWidget(
                                            text: 'Sergio Fernandez',
                                            fontSize: 16,
                                            weight: FontWeight.w600,
                                          ),
                                          TextWidget(
                                            text: 'Therapist',
                                            fontSize: 12,
                                            weight: FontWeight.w400,
                                          ),
                                        ],
                                      ),
                                      const Spacer(),
                                      Container(
                                        width: 54,
                                        height: 54,
                                        decoration: const BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.black,
                                        ),
                                        child: const Icon(
                                          Icons.play_arrow_outlined,
                                          size: 30,
                                          color: ColorName.primaryColor,
                                        ),
                                      )
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Divider(
                                    color: Colors.grey.shade300,
                                    thickness: 2,
                                  ),
                                  const SizedBox(height: 10),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 15,
                                    ),
                                    title: const TextWidget(
                                      text: '1. Breathing Technique',
                                      fontSize: 16,
                                      weight: FontWeight.w400,
                                    ),
                                    minLeadingWidth: 0,
                                    subtitle: TextWidget(
                                      text: '15 mins',
                                      fontSize: 14,
                                      weight: FontWeight.w400,
                                      color:
                                          Colors.black.withValues(alpha: 0.6),
                                    ),
                                    trailing: const Icon(
                                      Icons.favorite,
                                      color: ColorName.primaryColor,
                                    ),
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 15,
                                    ),
                                    title: const TextWidget(
                                      text: '2. Peace Affirmation',
                                      fontSize: 16,
                                      weight: FontWeight.w400,
                                    ),
                                    minLeadingWidth: 0,
                                    subtitle: TextWidget(
                                      text: '15 mins',
                                      fontSize: 14,
                                      weight: FontWeight.w400,
                                      color:
                                          Colors.black.withValues(alpha: 0.6),
                                    ),
                                    trailing: const Icon(
                                      Icons.favorite_outline,
                                    ),
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 15,
                                    ),
                                    title: const TextWidget(
                                      text: '3. Inner Peace',
                                      fontSize: 16,
                                      weight: FontWeight.w400,
                                    ),
                                    minLeadingWidth: 0,
                                    subtitle: TextWidget(
                                      text: '15 mins',
                                      fontSize: 14,
                                      weight: FontWeight.w400,
                                      color:
                                          Colors.black.withValues(alpha: 0.6),
                                    ),
                                    trailing: const Icon(
                                      Icons.favorite_outline,
                                    ),
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: 15,
                                    ),
                                    title: const TextWidget(
                                      text: '4. Stretching Body',
                                      fontSize: 16,
                                      weight: FontWeight.w400,
                                    ),
                                    minLeadingWidth: 0,
                                    subtitle: TextWidget(
                                      text: '15 mins',
                                      fontSize: 14,
                                      weight: FontWeight.w400,
                                      color:
                                          Colors.black.withValues(alpha: 0.6),
                                    ),
                                    trailing: const Icon(
                                      Icons.favorite_outline,
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            child: GestureDetector(
                              onTap: () {
                                context.pushNamed(RouteName.playlistPlayer);
                              },
                              child: Container(
                                width: 100.sw,
                                height: 70,
                                color: Colors.black,
                                alignment: Alignment.center,
                                child: ListTile(
                                  leading: Container(
                                    width: 47,
                                    height: 47,
                                    clipBehavior: Clip.antiAlias,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Assets.images.playlist4.image(
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  minLeadingWidth: 0,
                                  title: const TextWidget(
                                    text: 'Breathing Technique',
                                    fontSize: 14,
                                    weight: FontWeight.w600,
                                    color: ColorName.primaryColor,
                                  ),
                                  subtitle: const TextWidget(
                                    text: '00:34',
                                    fontSize: 10,
                                    weight: FontWeight.w400,
                                    color: ColorName.primaryColor,
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        onPressed: () {
                                          //
                                        },
                                        icon: const Icon(
                                          Icons.skip_previous,
                                          size: 15,
                                          color: ColorName.primaryColor,
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          //
                                        },
                                        child: Container(
                                          width: 36,
                                          height: 36,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: ColorName.primaryColor,
                                          ),
                                          child: const Icon(
                                            Icons.pause,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          //
                                        },
                                        icon: const Icon(
                                          Icons.skip_next,
                                          size: 15,
                                          color: ColorName.primaryColor,
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
