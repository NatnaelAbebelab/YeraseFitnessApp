import 'package:flutter/material.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

class TransactionHistoryScreen extends StatelessWidget {
  const TransactionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Use BlocBuilder to listen to TransactionBloc state
    return Scaffold(
      appBar: AppBar(
        title: const TextWidget(text: 'Transaction History', color: Colors.white),
        backgroundColor: ColorName.darkColor,
        elevation: 1,
      ),
      backgroundColor: ColorName.primaryColor,
      body: const Center(
        // TODO: Display list of transactions (package and e-commerce)
        // Handle loading, error, and success states from TransactionBloc
        child: TextWidget(text: "Transaction history will be listed here.", color: Colors.white70),
      ),
    );
  }
}
