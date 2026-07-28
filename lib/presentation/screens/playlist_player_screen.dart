import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';

import '../../gen/assets.gen.dart';
import '../../gen/colors.gen.dart';
import '../widgets/text_widget.dart';

class PlaylistPlayerScreen extends StatelessWidget {
  const PlaylistPlayerScreen({super.key});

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
          ),
        ),
        centerTitle: true,
        title: const TextWidget(
          text: 'Play',
          color: ColorName.primaryColor,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 15),
            child: SvgPicture.asset(
              Assets.svgs.yeraseIcon,
              // ignore: deprecated_member_use
              color: ColorName.primaryColor,
              width: 34,
              height: 34,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: Assets.images.playlist4.image(
              height: 50.sh,
              width: 100.sw,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            bottom: 0,
            child: Container(
              height: 50.sh,
              width: 100.sw,
              padding: const EdgeInsets.all(15),
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 50),
                  const TextWidget(
                    text: 'Breathing Technique',
                    fontSize: 20,
                    weight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  const TextWidget(
                    text: 'Sergio Fernandez',
                    fontSize: 14,
                    weight: FontWeight.w400,
                    color: Color(0xFFDEE1E6),
                  ),
                  const SizedBox(height: 20),
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildSoundBar(
                            height: 25,
                          ),
                          _buildSoundBar(
                            height: 40,
                          ),
                          _buildSoundBar(
                            height: 33,
                          ),
                          _buildSoundBar(
                            height: 25,
                          ),
                          _buildSoundBar(
                            height: 40,
                          ),
                          _buildSoundBar(
                            height: 64,
                          ),
                          _buildSoundBar(
                            height: 48,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 40,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 33,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 24,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 16,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 40,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 8,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 24,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 33,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 39,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 48,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 33,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 24,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 40,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 33,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 39,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 48,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 33,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 47,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 40,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 33,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 24,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          _buildSoundBar(
                            height: 39,
                            color: Colors.white.withValues(alpha: 0.3),
                          ),
                          // _buildSoundBar(
                          //   height: 46,
                          //   color: Colors.white.withOpacity(0.3),
                          // ),
                          // _buildSoundBar(
                          //   height: 33,
                          //   color: Colors.white.withOpacity(0.3),
                          // ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextWidget(
                            text: '0:34',
                            color: Colors.white,
                            fontSize: 14,
                            weight: FontWeight.w400,
                          ),
                          TextWidget(
                            text: '30:08',
                            color: Colors.white,
                            fontSize: 14,
                            weight: FontWeight.w400,
                          )
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () {
                          //
                        },
                        icon: const Icon(
                          Icons.shuffle,
                          color: ColorName.primaryColor,
                          size: 26,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              //
                            },
                            icon: const Icon(
                              Icons.skip_previous,
                              size: 40,
                              color: Colors.white30,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              //
                            },
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: ColorName.primaryColor,
                              ),
                              child: const Icon(
                                Icons.play_arrow_rounded,
                                size: 50,
                                color: Color(0xFF171A1F),
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: () {
                              //
                            },
                            icon: const Icon(
                              Icons.skip_next,
                              size: 40,
                              color: Colors.white30,
                            ),
                          )
                        ],
                      ),
                      IconButton(
                        onPressed: () {
                          //
                        },
                        icon: const Icon(
                          Icons.more_horiz_outlined,
                          color: ColorName.primaryColor,
                          size: 26,
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: () {
                          //
                        },
                        icon: const Icon(
                          Icons.favorite_outline,
                          color: ColorName.primaryColor,
                          size: 30,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          //
                        },
                        icon: const Icon(
                          Icons.download_outlined,
                          color: ColorName.primaryColor,
                          // color: Colors.white.withOpacity(0.3),

                          size: 30,
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Container _buildSoundBar(
      {required double height, Color color = ColorName.primaryColor}) {
    return Container(
      height: height,
      width: 7.5,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: color,
      ),
    );
  }
}
