import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Import Bloc
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';

// TODO: Import your TransactionBloc, TransactionState, TransactionEvent
// import 'package:yerase/bloc/transaction/transaction_bloc.dart';
// TODO: Import your PackagePaymentTransaction model
// import 'package:yerase/data/models/package_payment_transaction_model.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen>
    with SingleTickerProviderStateMixin { // Needed for TabController
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this); // 2 tabs

    // TODO: Dispatch an event to fetch package payment transactions initially
    // Example: context.read<TransactionBloc>().add(FetchPackagePaymentTransactions());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const TextWidget(
            text: 'Transaction History',
            color: Colors.white,
            fontSize: 20,
            weight: FontWeight.w600,
          ),
          backgroundColor: Colors.transparent,
          elevation: 1,
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: ColorName.primaryColor, // Active tab indicator color
            labelColor: ColorName.primaryColor,    // Active tab label color
            unselectedLabelColor: Colors.white70, // Inactive tab label color
            tabs: const [
              Tab(text: 'Package Payments'),
              Tab(text: 'E-commerce Payments'),
            ],
            splashFactory: NoSplash.splashFactory,
            dividerColor: Colors.transparent,
            labelStyle: TextStyle(
              fontSize: 15, // Set your desired font size for selected tabs
              fontFamily: 'Lato',
              fontWeight: FontWeight.bold,
            ),
            unselectedLabelStyle: TextStyle(
              fontSize: 14, // Set your desired font size for unselected tabs
              fontWeight: FontWeight.w600,
              fontFamily: 'Lato',
            ),
          ),
        ),
        extendBodyBehindAppBar: true,
        backgroundColor: ColorName.darkColor,
        body: Stack(
          children: [
            const BackgroundImageWidget(),
            TabBarView(
              controller: _tabController,
              children: [
                _buildPackagePaymentsTab(),
                _buildEcommercePaymentsTab(),
              ],
            ),
          ],
        )
    );
  }

  Widget _buildPackagePaymentsTab() {
    // TODO: Use BlocBuilder to listen to TransactionBloc state for package payments
    // return BlocBuilder<TransactionBloc, TransactionState>(
    //   builder: (context, state) {
    //     if (state is TransactionLoading) {
    //       return const Center(child: CircularProgressIndicator(color: ColorName.primaryColor));
    //     } else if (state is PackageTransactionsLoaded) { // Example state
    //       if (state.transactions.isEmpty) {
    //         return const Center(
    //           child: TextWidget(
    //             text: 'No package payment transactions found.',
    //             color: Colors.white70,
    //             fontSize: 16,
    //           ),
    //         );
    //       }
    //       // TODO: Replace with your actual list item widget
    //       return ListView.builder(
    //         padding: const EdgeInsets.all(16.0),
    //         itemCount: state.transactions.length,
    //         itemBuilder: (context, index) {
    //           final transaction = state.transactions[index];
    //           return _buildPackageTransactionCard(transaction);
    //         },
    //       );
    //     } else if (state is TransactionError) {
    //       return Center(
    //         child: TextWidget(
    //           text: 'Error: ${state.message}',
    //           color: Colors.redAccent,
    //           fontSize: 16,
    //         ),
    //       );
    //     }
    //     // Initial or default state
    //     return const Center(
    //       child: TextWidget(text: "Loading package transactions...", color: Colors.white70),
    //     );
    //   },
    // );
    return const Center( // Placeholder until BLoC is integrated
      child: TextWidget(text: "Package payment history will be listed here.", color: Colors.white70),
    );
  }

  Widget _buildEcommercePaymentsTab() {
    // TODO: Implement this when you work on e-commerce transactions
    return const Center(
      child: TextWidget(text: "E-commerce transaction history will be listed here.", color: Colors.white70),
    );
  }

// TODO: Create a widget to display individual package transaction details
// Widget _buildPackageTransactionCard(PackagePaymentTransaction transaction) {
//   return Card(
//     margin: const EdgeInsets.only(bottom: 12.0),
//     color: ColorName.darkColor.withOpacity(0.8),
//     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//     child: Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           TextWidget(
//             text: 'Package: ${transaction.packageName}', // Example field
//             fontSize: 16,
//             weight: FontWeight.bold,
//             color: ColorName.primaryColor,
//           ),
//           const SizedBox(height: 8),
//           TextWidget(text: 'Amount: ETB ${transaction.amount}', color: Colors.white),
//           const SizedBox(height: 4),
//           TextWidget(text: 'Date: ${transaction.formattedDate}', color: Colors.white70), // Example field
//           const SizedBox(height: 4),
//           TextWidget(text: 'Status: ${transaction.status}', color: transaction.status == 'Completed' ? Colors.greenAccent : Colors.orangeAccent), // Example
//         ],
//       ),
//     ),
//   );
// }
}
