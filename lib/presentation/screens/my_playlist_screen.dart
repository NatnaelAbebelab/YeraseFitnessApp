import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../gen/assets.gen.dart';
import '../../gen/colors.gen.dart';
import '../widgets/text_widget.dart';

class MyPlaylistScreen extends StatelessWidget {
  const MyPlaylistScreen({super.key});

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
          text: 'Playlists',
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
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextWidget(
              text: 'Your playlists',
              color: ColorName.primaryColor,
              fontSize: 20,
              weight: FontWeight.w700,
            ),
            SizedBox(height: 15),
            ListTile(
              onTap: () {
                //
              },
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Assets.images.meditation.image(
                  width: 62,
                  height: 62,
                  fit: BoxFit.cover,
                ),
              ),
              title: TextWidget(
                text: 'Daily Meditation',
                color: Colors.white,
                fontSize: 16,
              ),
              subtitle: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ColorName.primaryColor,
                    ),
                  ),
                  SizedBox(width: 10),
                  TextWidget(
                    text: '12 songs',
                    color: ColorName.primaryColor,
                    fontSize: 14,
                    weight: FontWeight.w400,
                  ),
                ],
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: ColorName.primaryColor,
              ),
            ),
            ListTile(
              onTap: () {
                //
              },
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Assets.images.myPlaylist.image(
                  width: 62,
                  height: 62,
                  fit: BoxFit.cover,
                ),
              ),
              title: TextWidget(
                text: 'Positive energy',
                color: Colors.white,
                fontSize: 16,
              ),
              subtitle: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ColorName.primaryColor,
                    ),
                  ),
                  SizedBox(width: 10),
                  TextWidget(
                    text: '4 songs',
                    color: ColorName.primaryColor,
                    fontSize: 14,
                    weight: FontWeight.w400,
                  ),
                ],
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: ColorName.primaryColor,
              ),
            )
          ],
        ),
      ),
    );
  }
}
