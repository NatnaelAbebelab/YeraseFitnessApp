import 'dart:developer';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/config/router.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/text_field_widget.dart';

import '../../gen/assets.gen.dart';
import '../../gen/colors.gen.dart';
import '../widgets/text_widget.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int index = 0;

  List<Map> paymentMethods = [
    {
      'paymentMethod': "Telebirr",
      'name': "Abel Girma",
      'account': "0000000000",
      'image': Assets.images.telebirr.path,
    },
    {
      'paymentMethod': "CBE",
      'name': "Abel Girma",
      'account': "0000000000",
      'image': Assets.images.cbe.path,
    }
  ];

  final paymentMethod = TextEditingController();
  final fullName = TextEditingController();
  final transactionDate = TextEditingController();
  final transactionProof = TextEditingController();
  final phoneNumber = TextEditingController();

  @override
  void dispose() {
    paymentMethod.dispose();
    fullName.dispose();
    transactionDate.dispose();
    transactionProof.dispose();
    phoneNumber.dispose();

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
          ),
        ),
        centerTitle: true,
        title: const TextWidget(
          text: 'Checkout',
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
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildPaymentCarousel(),
            _buildOrderInputs(),
          ],
        ),
      ),
    );
  }

  Column _buildPaymentCarousel() {
    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 180.0,
            viewportFraction: 0.6,
            enableInfiniteScroll: false,
            onPageChanged: (i, reason) {
              setState(() {
                index = i;
              });
            },
          ),
          items: paymentMethods.map((data) {
            return Builder(
              builder: (BuildContext context) {
                return Container(
                  width: 205,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    children: [
                      Image.asset(
                        data['image'],
                        width: 100,
                        height: 100,
                      ),
                      TextWidget(
                        text: data['paymentMethod'],
                        fontSize: 16,
                      ),
                      TextWidget(
                        text: data['name'],
                        fontSize: 14,
                        weight: FontWeight.w400,
                      ),
                      TextWidget(
                        text: data['account'],
                        fontSize: 14,
                        weight: FontWeight.w400,
                      ),
                    ],
                  ),
                );
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (int i = 0; i < paymentMethods.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == index ? 30 : 15,
                height: 2,
                color: i == index
                    ? ColorName.primaryColor
                    : const Color(0xFF857F7F),
              ),
          ],
        )
      ],
    );
  }

  Container _buildOrderInputs() {
    return Container(
      width: 100.sw,
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(left: 15, right: 15, top: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TextWidget(
            text: 'Your Order',
            fontSize: 20,
            weight: FontWeight.w600,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Column(
              children: [
                Row(
                  children: [
                    TextWidget(
                      text: 'Order ID: ',
                      fontSize: 14,
                      weight: FontWeight.w300,
                    ),
                    TextWidget(
                      text: '20905275',
                      fontSize: 14,
                      weight: FontWeight.bold,
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    TextWidget(
                      text: 'Shopping list: ',
                      fontSize: 14,
                      weight: FontWeight.w300,
                    ),
                    TextWidget(
                      text: 'Smart watch',
                      fontSize: 14,
                      weight: FontWeight.bold,
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    TextWidget(
                      text: 'Order Total: ',
                      fontSize: 14,
                      weight: FontWeight.w300,
                    ),
                    TextWidget(
                      text: '7,448.0 ETB',
                      fontSize: 14,
                      weight: FontWeight.bold,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          const TextWidget(
            text: 'Confirm Payment',
            fontSize: 20,
            weight: FontWeight.w600,
          ),
          const SizedBox(height: 10),
          const TextWidget(
            text: 'Payment Method',
            fontSize: 14,
            weight: FontWeight.w400,
          ),
          const SizedBox(height: 5),
          TextFieldWidget(
            controller: paymentMethod,
            filledColor: Colors.white,
            borderColor: Colors.black,
            hintText: 'Select Payment Methods',
            hintTextColor: Colors.black.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 10),
          const TextWidget(
            text: 'Transaction By',
            fontSize: 14,
            weight: FontWeight.w400,
          ),
          const SizedBox(height: 5),
          TextFieldWidget(
            controller: fullName,
            filledColor: Colors.white,
            borderColor: Colors.black,
            hintText: 'Full Name ',
            hintTextColor: Colors.black.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 10),
          const TextWidget(
            text: 'Transaction Date',
            fontSize: 14,
            weight: FontWeight.w400,
          ),
          const SizedBox(height: 5),
          TextFieldWidget(
            controller: transactionDate,
            filledColor: Colors.white,
            borderColor: Colors.black,
            readOnly: true,
            hintText: 'dd/mm/yy',
            hintTextColor: Colors.black.withValues(alpha: 0.5),
            onTab: () async {
              final datetime = await showDatePicker(
                context: context,
                firstDate: DateTime(2024),
                lastDate: DateTime.now(),
              );
              if (datetime != null) {
                transactionDate.text =
                    DateFormat('dd/MM/yyyy').format(datetime);
              } else {
                transactionDate.clear();
              }
            },
          ),
          const SizedBox(height: 10),
          const TextWidget(
            text: 'Transaction Proof',
            fontSize: 14,
            weight: FontWeight.w400,
          ),
          const SizedBox(height: 5),
          TextFieldWidget(
            controller: transactionProof,
            filledColor: Colors.white,
            borderColor: Colors.black,
            readOnly: true,
            hintText: 'Choose File ',
            hintTextColor: Colors.black.withValues(alpha: 0.5),
            onTab: () async {
              try {
                XFile? file = await ImagePicker().pickImage(
                  source: ImageSource.gallery,
                );
                if (file != null) {
                  transactionProof.text = file.path.split('/').last;
                }
              } catch (e) {
                log(e.toString());
              }
            },
          ),
          const SizedBox(height: 10),
          const TextWidget(
            text: 'Phone Number',
            fontSize: 14,
            weight: FontWeight.w400,
          ),
          const SizedBox(height: 5),
          TextFieldWidget(
            controller: phoneNumber,
            filledColor: Colors.white,
            borderColor: Colors.black,
            hintText: 'Phone Number',
            hintTextColor: Colors.black.withValues(alpha: 0.5),
          ),
          Align(
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: ButtonWidget(
                width: 50.sw,
                child: const TextWidget(
                  text: 'Confirm Payment',
                ),
                onPressed: () {
                  showDialog(
                    context: context,
                    useRootNavigator: true,
                    builder: (context) {
                      return Align(
                        child: Container(
                          width: 91.sw,
                          height: 50.sh,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Assets.images.checkMark.image(),
                              SizedBox(height: 10),
                              Material(
                                color: Colors.white,
                                child: TextWidget(
                                  text: 'Confirmation Submitted',
                                  fontSize: 24,
                                ),
                              ),
                              SizedBox(height: 20),
                              Assets.images.paymentPending.image(),
                              SizedBox(height: 20),
                              ButtonWidget(
                                  width: 50.sw,
                                  child: TextWidget(
                                    text: 'Return To Home',
                                    fontSize: 16,
                                  ),
                                  onPressed: () {
                                    context.pop();
                                    context.goNamed(RouteName.shellHome);
                                  })
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          )
        ],
      ),
    );
  }
}
