import 'package:awesome_circular_chart/awesome_circular_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';

import '../../gen/colors.gen.dart';
import '../widgets/background_image_widget.dart' show BackgroundImageWidget;
import '../widgets/text_widget.dart' show TextType, TextWidget;

class MyProgressScreen extends StatefulWidget {
  const MyProgressScreen({super.key});

  @override
  State<MyProgressScreen> createState() => _MyProgressScreenState();
}

class _MyProgressScreenState extends State<MyProgressScreen> {
  final GlobalKey<AnimatedCircularChartState> _chartKey =
      GlobalKey<AnimatedCircularChartState>();
  int weight = 0;
  int height = 0;
  List<CircularStackEntry> data = <CircularStackEntry>[
    CircularStackEntry(
      <CircularSegmentEntry>[
        CircularSegmentEntry(2000.0, Color(0xFF00FF05), rankKey: 'Q3'),
        CircularSegmentEntry(800.0, Color(0xFFFB8805), rankKey: 'Q2'),
        CircularSegmentEntry(400.0, Color(0xFF0062E0), rankKey: 'Q1'),
      ],
      rankKey: 'Quarterly Profits',
    ),
  ];

  void showBMICalculator() {
    showModalBottomSheet(
      context: context,
      clipBehavior: Clip.antiAlias,
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return Container(
            height: 600,
            padding: EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                )),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                  child: Row(
                    children: [
                      TextWidget(
                        text: 'BMI Calculator',
                        fontSize: 24,
                        weight: FontWeight.w600,
                      ),
                      Spacer(),
                      IconButton(
                        onPressed: () {
                          context.pop();
                        },
                        icon: Icon(
                          Icons.close,
                          color: ColorName.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 30,
                  children: [
                    Container(
                      width: 150,
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TextWidget(
                            text: 'Weight(kg)',
                            fontSize: 20,
                            color: Colors.white,
                          ),
                          TextWidget(
                            text: '$weight',
                            fontSize: 40,
                            weight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          Container(
                            width: 50,
                            height: 1,
                            color: ColorName.primaryColor,
                          ),
                          SizedBox(height: 20),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton.outlined(
                                  color: ColorName.primaryColor,
                                  onPressed: () {
                                    setState(() {
                                      weight++;
                                    });
                                  },
                                  icon: Icon(
                                    Icons.add,
                                    color: ColorName.primaryColor,
                                  ),
                                ),
                                IconButton.outlined(
                                  color: ColorName.primaryColor,
                                  style: IconButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                  ),
                                  onPressed: () {
                                    if (weight > 0) {
                                      setState(() {
                                        weight--;
                                      });
                                    }
                                  },
                                  icon: Icon(
                                    Icons.remove,
                                    color: ColorName.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                    Container(
                      width: 150,
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          TextWidget(
                            text: 'Height(cm)',
                            fontSize: 20,
                            color: Colors.white,
                          ),
                          TextWidget(
                            text: '$height',
                            fontSize: 40,
                            weight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          Container(
                            width: 50,
                            height: 1,
                            color: ColorName.primaryColor,
                          ),
                          SizedBox(height: 20),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                IconButton.outlined(
                                  color: ColorName.primaryColor,
                                  onPressed: () {
                                    setState(() {
                                      height++;
                                    });
                                  },
                                  icon: Icon(
                                    Icons.add,
                                    color: ColorName.primaryColor,
                                  ),
                                ),
                                IconButton.outlined(
                                  color: ColorName.primaryColor,
                                  style: IconButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                  ),
                                  onPressed: () {
                                    if (weight > 0) {
                                      setState(() {
                                        height--;
                                      });
                                    }
                                  },
                                  icon: Icon(
                                    Icons.remove,
                                    color: ColorName.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                TextWidget(
                  text: 'BMI: ',
                  type: TextType.large,
                ),
                SizedBox(height: 20),
                Align(
                  alignment: Alignment.center,
                  child: ButtonWidget(
                    width: 150,
                    height: 50,
                    child: TextWidget(text: 'Calculate'),
                    onPressed: () {
                      //
                    },
                  ),
                )
              ],
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          BackgroundImageWidget(),
          _buidMainPage(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        shape: CircleBorder(),
        backgroundColor: Colors.white,
        child: Icon(
          Icons.add,
          color: ColorName.primaryColor,
        ),
        onPressed: () {
          showBMICalculator();
        },
      ),
    );
  }

  Padding _buidMainPage() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 40),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    context.pop();
                  },
                  child: Icon(
                    Icons.arrow_back_ios_new,
                    color: ColorName.primaryColor,
                  ),
                ),
                SizedBox(width: 30),
                TextWidget(
                  text: 'My Progress',
                  color: ColorName.primaryColor,
                ),
                Spacer(),
                SvgPicture.asset(
                  Assets.svgs.yeraseIcon,
                  colorFilter: ColorFilter.mode(ColorName.primaryColor, BlendMode.srcIn),
                  width: 40,
                  height: 40,
                ),
              ],
            ),
            AnimatedCircularChart(
              key: _chartKey,
              size: const Size(300.0, 300.0),
              initialChartData: data,
              chartType: CircularChartType.Pie,
              duration: Duration(seconds: 1),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 20,
              children: [
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      color: Color(0xFF00FF05),
                    ),
                    SizedBox(width: 10),
                    TextWidget(
                      text: 'Green',
                      color: Colors.white,
                    )
                  ],
                ),
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      color: Color(0xFFFB8805),
                    ),
                    SizedBox(width: 10),
                    TextWidget(
                      text: 'Orange',
                      color: Colors.white,
                    )
                  ],
                ),
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      color: Color(0xFF0062E0),
                    ),
                    SizedBox(width: 10),
                    TextWidget(
                      text: 'Blue',
                      color: Colors.white,
                    )
                  ],
                )
              ],
            ),
            SizedBox(height: 35),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 30,
              children: [
                SvgPicture.asset(Assets.svgs.workoutIcon),
                TextWidget(
                  text: 'My workout Progress',
                  color: Colors.white,
                )
              ],
            ),
            SizedBox(height: 20),
            Container(
              width: 250,
              height: 250,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Colors.black, boxShadow: [
                BoxShadow(
                  blurRadius: 30,
                  spreadRadius: 5,
                  color: Colors.white30,
                ),
              ]),
              child: Row(
                spacing: 20,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 180,
                        width: 6,
                        color: Colors.white,
                      ),
                      Container(
                        height: 3,
                        width: 6,
                        color: ColorName.primaryColor,
                      ),
                      SizedBox(height: 5),
                      TextWidget(
                        text: 'Legs',
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ],
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 180,
                        width: 6,
                        color: Colors.white,
                      ),
                      Container(
                        height: 3,
                        width: 6,
                        color: ColorName.primaryColor,
                      ),
                      SizedBox(height: 5),
                      TextWidget(
                        text: 'Arms',
                        color: Colors.white,
                        fontSize: 13,
                      )
                    ],
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 180,
                        width: 6,
                        color: Colors.white,
                      ),
                      Container(
                        height: 3,
                        width: 6,
                        color: ColorName.primaryColor,
                      ),
                      SizedBox(height: 5),
                      TextWidget(
                        text: 'Back',
                        color: Colors.white,
                        fontSize: 13,
                      )
                    ],
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 180,
                        width: 6,
                        color: Colors.white,
                      ),
                      Container(
                        height: 3,
                        width: 6,
                        color: ColorName.primaryColor,
                      ),
                      SizedBox(height: 5),
                      TextWidget(
                        text: 'Abs',
                        color: Colors.white,
                        fontSize: 13,
                      )
                    ],
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        height: 180,
                        width: 6,
                        color: Colors.white,
                      ),
                      Container(
                        height: 3,
                        width: 6,
                        color: ColorName.primaryColor,
                      ),
                      SizedBox(height: 5),
                      TextWidget(
                        text: 'Chest',
                        color: Colors.white,
                        fontSize: 13,
                      )
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
