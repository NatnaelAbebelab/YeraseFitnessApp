import 'package:flutter/material.dart';

void showSnackBar(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();

  final screenWidth = MediaQuery.of(context).size.width;
  final toastWidth = screenWidth * 0.9;
  final maxToastWidth = 450.0;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 15,
              ),
            ),
          ),
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
            borderRadius: BorderRadius.circular(12),
            child: const Padding(
              padding: EdgeInsets.all(4.0),
              child: Icon(
                Icons.close,
                color: Colors.white70,
                size: 20,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: isError
          ? Colors.red.shade700
          : Colors.green.shade600,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
      elevation: 6.0,
      margin: EdgeInsets.only(
        bottom: MediaQuery.of(context).size.height * 0.05,
        left: (screenWidth - (toastWidth > maxToastWidth ? maxToastWidth : toastWidth)) / 2,
        right: (screenWidth - (toastWidth > maxToastWidth ? maxToastWidth : toastWidth)) / 2,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),

      duration: const Duration(seconds: 2),

      action: null,
    ),
  );
}