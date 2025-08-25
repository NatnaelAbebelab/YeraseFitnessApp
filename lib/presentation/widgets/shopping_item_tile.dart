import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:yerase/gen/colors.gen.dart';

import '../../gen/assets.gen.dart';
import 'text_widget.dart';

class ShoppingItemTile extends StatefulWidget {
  const ShoppingItemTile({super.key});

  @override
  State<ShoppingItemTile> createState() => _ShoppingItemTileState();
}

class _ShoppingItemTileState extends State<ShoppingItemTile> {
  int amount = 1;
  int price = 1599;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100.sw,
      height: 136,
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.antiAlias,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              Positioned.fill(
                child: Assets.images.watchBlue.image(
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
          const SizedBox(width: 15),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TextWidget(
                text: 'Smart Watch',
                fontSize: 16,
                weight: FontWeight.w600,
              ),
              const TextWidget(
                text: 'Health Tracker',
                weight: FontWeight.w400,
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
              const TextWidget(
                text: 'Color: Blue',
                weight: FontWeight.w400,
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
              Container(
                height: 40,
                margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        setState(() {
                          if (amount > 1) {
                            amount--;
                          }
                        });
                      },
                      icon: const Icon(
                        Icons.remove,
                        size: 12,
                      ),
                    ),
                    TextWidget(
                      text: '$amount',
                      fontSize: 16,
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() {
                          amount++;
                        });
                      },
                      icon: const Icon(
                        Icons.add,
                        size: 12,
                      ),
                    )
                  ],
                ),
              )
            ],
          ),
          const Spacer(),
          Column(
            children: [
              IconButton(
                onPressed: () {
                  //
                },
                icon: const Icon(
                  Icons.delete_outline,
                  color: ColorName.primaryColor,
                ),
              ),
              const Spacer(),
              TextWidget(
                text: '${(amount * price).toStringAsFixed(2)} ETB',
                fontSize: 14,
              ),
              const SizedBox(height: 10),
            ],
          )
        ],
      ),
    );
  }
}
