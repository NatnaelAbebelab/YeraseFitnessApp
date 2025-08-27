import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerase/core/utils/show_snackbar.dart' as app_snackbar;
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/utils/convert_date_format.dart';
import 'package:yerase/utils/string_utils.dart';
import '../../bloc/subscription-transaction/transaction_bloc.dart';
import '../../data/package_payment_confirmation_model.dart';

class TransactionHistoryScreen extends StatefulWidget {
  static const String routeName = '/transaction-history';
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    log('[TransactionHistoryScreen] initState: Requesting TransactionBloc to fetch user profile.');
    context.read<TransactionBloc>().add(const FetchUserProfileForTransaction());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, transactionState) {
        log('[TransactionHistoryScreen] TransactionBloc state changed to: $transactionState');

        if (transactionState is UserProfileForTransactionLoaded) {
          log('[TransactionHistoryScreen] Profile loaded via TransactionBloc. User ID: ${transactionState.userProfile.userId}');
          final userProfile = transactionState.userProfile;
          final userId = userProfile.userId as int?;

          if (userId != null) {
            final currentTxsState = context.read<TransactionBloc>().state;
            if (currentTxsState is! PackagePaymentHistoryLoaded && currentTxsState is! TransactionLoading) {
              log('[TransactionHistoryScreen] Dispatching FetchPackagePaymentHistory with userId from TransactionBloc''s profile.');
              context.read<TransactionBloc>().add(
                FetchPackagePaymentHistory(userId: userId),
              );
            } else if (currentTxsState is PackagePaymentHistoryLoaded && currentTxsState.transactions.isEmpty) {
              log('[TransactionHistoryScreen] Transactions loaded but empty, allowing re-dispatch of FetchPackagePaymentHistory.');
              context.read<TransactionBloc>().add(
                FetchPackagePaymentHistory(userId: userId),
              );
            }
          } else {
            log('[TransactionHistoryScreen] User ID is null in profile from TransactionBloc.');
            app_snackbar.showSnackBar(context, "User ID not found. Cannot fetch transaction history.",isError: true);
          }
        } else if (transactionState is UserProfileForTransactionError) {
          app_snackbar.showSnackBar(context, "Error loading user data: ${transactionState.message}", isError: true);
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: ColorName.darkColor,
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
            indicatorColor: ColorName.primaryColor,
            labelColor: ColorName.primaryColor,
            unselectedLabelColor: Colors.white70,
            splashFactory: NoSplash.splashFactory,
            dividerColor: Colors.transparent,
            labelStyle: const TextStyle(
              fontSize: 15,
              fontFamily: 'Lato',
              fontWeight: FontWeight.bold,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 14,
              fontFamily: 'Lato',
              fontWeight: FontWeight.w600,
            ),
            tabs: const [
              Tab(text: 'Subscription Payments'),
              Tab(text: 'E-commerce Payments'),
            ],
          ),
        ),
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
        ),
      ),
    );
  }

  Widget _buildPackagePaymentsTab() {
    return BlocBuilder<TransactionBloc, TransactionState>(
      builder: (context, state) {
        if (state is UserProfileForTransactionLoading) {
          return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const TextWidget(text: "Waiting for user profile to load transactions...", color: Colors.white70, textAlign: TextAlign.center),
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(color: ColorName.primaryColor),
                  ],
                ),
              )
          );
        }
        if (state is TransactionLoading && state is! PackagePaymentHistoryLoaded) {
          return const Center(
              child: CircularProgressIndicator(color: ColorName.primaryColor));
        }

        if (state is PackagePaymentHistoryLoaded) {
          final transactions = state.transactions;
          if (transactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const TextWidget(
                    text: 'No package payment transactions found.',
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const TextWidget(text:"Try Refresh", fontSize: 14, color: Colors.black87),
                    style: ElevatedButton.styleFrom(backgroundColor: ColorName.primaryColor.withOpacity(0.8)),
                    onPressed: () {
                      context.read<TransactionBloc>().add(const FetchUserProfileForTransaction());
                    },
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              context.read<TransactionBloc>().add(const FetchUserProfileForTransaction());
            },
            color: ColorName.primaryColor,
            child: ListView.builder(
              padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 20,
                  left: 16,
                  right: 16,
                  bottom: 20),
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                return _buildPackageTransactionCard(transaction);
              },
            ),
          );
        }

        if (state is UserProfileForTransactionError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextWidget(
                    text: 'Error: ${state.message}',
                    color: Colors.redAccent,
                    fontSize: 16,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<TransactionBloc>().add(const FetchUserProfileForTransaction());
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: ColorName.primaryColor),
                    child: const TextWidget(text: 'Retry', color: Colors.black),
                  )
                ],
              ),
            ),
          );
        }

        if (state is TransactionError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextWidget(
                    text: 'Error: ${state.message}',
                    color: Colors.redAccent,
                    fontSize: 16,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<TransactionBloc>().add(const FetchUserProfileForTransaction());
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: ColorName.primaryColor),
                    child: const TextWidget(text: 'Retry', color: Colors.black),
                  )
                ],
              ),
            ),
          );
        }

        return const Center(
            child: TextWidget(
                text: "Loading data...", color: Colors.white70));
      },
    );
  }

  Widget _buildEcommercePaymentsTab() {
    return const Center(
      child: TextWidget(text: "E-commerce transaction history will be listed here.", color: Colors.white70),
    );
  }

  Widget _buildPackageTransactionCard(PackagePaymentConfirmation transaction) {
    Color statusColor;
    String statusText = transaction.status.capitalizeFirstLetter();

    switch (transaction.status.toLowerCase()) {
      case 'confirmed':
      case 'completed':
        statusColor = Colors.greenAccent.shade700;
        break;
      case 'pending':
      case 'under_review':
        statusColor = Colors.orangeAccent.shade700;
        break;
      case 'rejected':
      case 'expired':
      case 'failed':
        statusColor = Colors.redAccent.shade400;
        break;
      case 'new':
        statusColor = Colors.blueAccent.shade400;
      default:
        statusColor = Colors.grey.shade600;
        statusText = transaction.status.isNotEmpty
            ? transaction.status.capitalizeFirstLetter()
            : "Unknown";
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      color: ColorName.darkColor.withOpacity(0.85),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.white.withOpacity(0.1)),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: TextWidget(
                    text: 'Package: ${transaction.package.name.capitalizeFirstLetter()}',
                    fontSize: 17,
                    weight: FontWeight.bold,
                    color: ColorName.primaryColor,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TextWidget(
                    text: statusText,
                    fontSize: 11,
                    weight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const SizedBox(height: 6),
            _buildDetailRow(
                label: 'Amount Paid:', value: 'ETB ${transaction.price}'),
            const SizedBox(height: 6),
            _buildDetailRow(
                label: 'Payment Method:', value: transaction.method.capitalizeFirstLetter()),
            const SizedBox(height: 6),
            _buildDetailRow(label: 'Date:', value: DateUtil.formatYyyyMmDdToLongMonthDayYear(transaction.formattedDate)),
            const SizedBox(height: 6),
            _buildDetailRow(
                label: 'Package Duration:',
                value: '${transaction.package.duration} days'),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextWidget(
          text: label,
          color: Colors.white70,
          fontSize: 14,
          weight: FontWeight.w500,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextWidget(
            text: value,
            color: Colors.white,
            fontSize: 14,
            weight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
