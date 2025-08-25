import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController animationController;
  late Animation<double> animation;
  bool accountCreated = false;
  int stopCount = 0;
  // Adjust stop points as needed. Note:
  // If your animation starts at 400, you might want to avoid stopping immediately.
  // For example, use values like 550, 700, 850, and 1000.
  final List<double> stopPoints = [350, 550.0, 700.0, 850.0, 1000.0];

  @override
  void initState() {
    super.initState();

    animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    );
    animation = Tween(begin: 300.0, end: 1100.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve:
            Curves.fastLinearToSlowEaseIn, // Change this to any curve you like
      ),
    )..addListener(animationListener);

    // Start animation
    animationController.forward();
  }

  void animationListener() {
    if (stopCount < stopPoints.length && animation.value >= stopPoints[stopCount]) {
      animationController.stop();
      setState(() {
        stopCount++;
      });
      if (stopCount < stopPoints.length) {
        Future.delayed(const Duration(seconds: 2), () {
          animationController.forward();
        });
      } else {
        // After last stop point, navigate based on accountCreated flag
        Future.delayed(const Duration(seconds: 2), () {
          if (accountCreated) {
            context.goNamed(RouteName.home);
          } else {
            context.goNamed(RouteName.login); // or CreateAccount screen route
          }
        });
      }
    }
  }

  @override
  void dispose() {
    animationController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
              width: 100.sw,
              child: switch (stopCount) {
                1 => Assets.images.splash1.image(
                    fit: BoxFit.cover,
                  ),
                2 => Assets.images.splash2.image(
                    fit: BoxFit.cover,
                  ),
                3 => Assets.images.splash3.image(
                    fit: BoxFit.cover,
                  ),
                4 => Assets.images.splash4.image(
                    fit: BoxFit.cover,
                  ),
                5 => Assets.images.splash5.image(
                    fit: BoxFit.cover,
                  ),
                _ => Assets.images.splash1.image(
                    fit: BoxFit.cover,
                  ),
              }),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: Column(
              children: [
                AnimatedBuilder(
                    animation: animation,
                    builder: (context, child) {
                      return Opacity(
                        opacity: switch (stopCount) {
                          1 => 0.9,
                          2 => 0.8,
                          3 => 0.6,
                          4 => 0.4,
                          _ => 0.4,
                        },
                        child: Assets.images.yeraseLogo.image(
                          height: animation.value,
                          width: 100.sw,
                          fit: BoxFit.fitHeight,
                        ),
                      );
                    }),
              ],
            ),
          ),
          Visibility(
            visible: stopCount == 5,
            child: Positioned(
              left: 0,
              right: 0,
              top: 30.sh,
              child: SvgPicture.asset(
                Assets.svgs.yeraseIcon,
                color: Colors.white,
                width: 110,
                height: 120,
              ),
            ),
          ),
          Positioned(
              bottom: 100,
              left: 0,
              right: 0,
              child: switch (stopCount) {
                1 => Assets.images.yearseLogo.image(),
                2 => const TextWidget(
                    text: 'Take Control.\nTransform Yourself.',
                    color: Colors.white,
                    textAlign: TextAlign.center,
                    addShadow: true,
                    fontSize: 40,
                  ),
                3 => const TextWidget(
                    text: 'Design Your Diet.\nOwn Your Health.',
                    color: Colors.white,
                    textAlign: TextAlign.center,
                    addShadow: true,
                    fontSize: 40,
                  ),
                4 => const TextWidget(
                    text: 'Focus.\nAchieve.\nConquer.',
                    color: Colors.white,
                    addShadow: true,
                    textAlign: TextAlign.center,
                    fontSize: 40,
                  ),
                5 => Column(
                    children: [
                      const TextWidget(
                        text: "It's Your Journey.\nOwn It.",
                        color: Colors.white,
                        textAlign: TextAlign.center,
                        addShadow: true,
                        fontSize: 40,
                      ),
                      const SizedBox(height: 30),
                      SizedBox(
                        width: 50.sw,
                        child: ButtonWidget(
                            height: 48,
                            verticalPadding: 0,
                            child: const TextWidget(
                              text: 'Get Started ',
                              fontSize: 28,
                            ),
                            onPressed: () {
                              context.goNamed(RouteName.login);
                            }),
                      )
                    ],
                  ),
                _ => const SizedBox.shrink()
              }),
        ],
      ),
    );
  }
}
