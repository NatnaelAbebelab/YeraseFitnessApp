import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:yerase/core/utils/show_snackbar.dart' as app_snackbar;
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/utils/convert_date_format.dart';
import 'package:yerase/utils/string_utils.dart';
import '../../bloc/ecommerce-transaction/ecommerce_payment_bloc.dart';
import '../../bloc/subscription-transaction/transaction_bloc.dart';
import '../../data/ecommerce_payment_model.dart';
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
  int? _userId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabSelection);
    log('[TransactionHistoryScreen] initState: Requesting TransactionBloc to fetch user profile.');
    context.read<TransactionBloc>().add(const FetchUserProfileForTransaction());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _handleTabSelection() {
    if (_tabController.indexIsChanging || _userId == null) return;

    final targetIndex = _tabController.index;

    if (targetIndex == 0) {
      if (context.read<TransactionBloc>().state
              is! PackagePaymentHistoryLoaded &&
          context.read<TransactionBloc>().state is! TransactionLoading) {
        log('[TransactionHistoryScreen] Fetching package history for tab 0.');
        context
            .read<TransactionBloc>()
            .add(FetchPackagePaymentHistory(userId: _userId!));
      }
    } else if (targetIndex == 1) {
      if (context.read<EcommercePaymentBloc>().state
              is! EcommercePaymentLoaded &&
          context.read<EcommercePaymentBloc>().state
              is! EcommercePaymentLoading) {
        log('[TransactionHistoryScreen] Fetching e-commerce history for tab 1.');
        context
            .read<EcommercePaymentBloc>()
            .add(FetchEcommercePayments(userId: _userId!));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        if (state is UserProfileForTransactionLoaded) {
          log('[TransactionHistoryScreen] Profile loaded. User ID: ${state.userProfile.userId}');
          _userId = state.userProfile.userId as int?;

          if (_userId != null) {
            log('[TransactionHistoryScreen] Dispatching initial fetch for package history.');
            context
                .read<TransactionBloc>()
                .add(FetchPackagePaymentHistory(userId: _userId!));
          } else {
            app_snackbar.showSnackBar(context, "User ID not found.",
                isError: true);
          }
        } else if (state is UserProfileForTransactionError) {
          app_snackbar.showSnackBar(
              context, "Error loading user data: ${state.message}",
              isError: true);
        }
      },
      listenWhen: (prev, current) =>
          current is UserProfileForTransactionLoaded ||
          current is UserProfileForTransactionError,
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
          backgroundColor: ColorName.darkColor.withValues(alpha: 0.85),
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
                const TextWidget(
                    text: "Loading transactions...",
                    color: Colors.white70,
                    textAlign: TextAlign.center),
                const SizedBox(height: 20),
                const CircularProgressIndicator(color: ColorName.primaryColor),
              ],
            ),
          ));
        }
        if (state is TransactionLoading &&
            state is! PackagePaymentHistoryLoaded) {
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
                    label: const TextWidget(
                        text: "Try Refresh",
                        fontSize: 14,
                        color: Colors.black87),
                    style: ElevatedButton.styleFrom(
                        backgroundColor:
                            ColorName.primaryColor.withValues(alpha: 0.8)),
                    onPressed: () {
                      context
                          .read<TransactionBloc>()
                          .add(const FetchUserProfileForTransaction());
                    },
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async {
              context
                  .read<TransactionBloc>()
                  .add(const FetchUserProfileForTransaction());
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
                      context
                          .read<TransactionBloc>()
                          .add(const FetchUserProfileForTransaction());
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: ColorName.primaryColor),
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
                      context
                          .read<TransactionBloc>()
                          .add(const FetchUserProfileForTransaction());
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: ColorName.primaryColor),
                    child: const TextWidget(text: 'Retry', color: Colors.black),
                  )
                ],
              ),
            ),
          );
        }

        return const Center(
            child: TextWidget(text: "Loading data...", color: Colors.white70));
      },
    );
  }

  Widget _buildEcommercePaymentsTab() {
    return BlocBuilder<EcommercePaymentBloc, EcommercePaymentState>(
      builder: (context, state) {
        if (state is EcommercePaymentLoading) {
          return const Center(
              child: CircularProgressIndicator(color: ColorName.primaryColor));
        }

        if (state is EcommercePaymentLoaded) {
          final transactions = state.transactions;
          if (transactions.isEmpty) {
            return _buildEmptyState('No e-commerce payments found.', () {
              if (_userId != null) {
                context
                    .read<EcommercePaymentBloc>()
                    .add(FetchEcommercePayments(userId: _userId!));
              }
            });
          }
          return RefreshIndicator(
            onRefresh: () async {
              if (_userId != null) {
                context
                    .read<EcommercePaymentBloc>()
                    .add(FetchEcommercePayments(userId: _userId!));
              }
            },
            color: ColorName.primaryColor,
            child: ListView.builder(
              padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 20,
                  left: 16,
                  right: 16,
                  bottom: 20),
              itemCount: transactions.length,
              itemBuilder: (context, index) =>
                  _buildEcommerceTransactionCard(transactions[index]),
            ),
          );
        }

        if (state is EcommercePaymentError) {
          return _buildErrorState(state.message, () {
            if (_userId != null) {
              context
                  .read<EcommercePaymentBloc>()
                  .add(FetchEcommercePayments(userId: _userId!));
            }
          });
        }

        return const Center(
            child: TextWidget(
                text: "Select tab to load data.", color: Colors.white70));
      },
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
      color: ColorName.darkColor.withValues(alpha: 0.85),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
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
                    text:
                        'Package: ${transaction.package.name.capitalizeFirstLetter()}',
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
                label: 'Payment Method:',
                value: transaction.method.capitalizeFirstLetter()),
            const SizedBox(height: 6),
            _buildDetailRow(
                label: 'Date:',
                value: DateUtil.formatYyyyMmDdToLongMonthDayYear(
                    transaction.formattedDate)),
            const SizedBox(height: 6),
            _buildDetailRow(
                label: 'Package Duration:',
                value: '${transaction.package.duration} days'),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message, VoidCallback onRefresh) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TextWidget(text: message, color: Colors.white70, fontSize: 16),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh, size: 18),
            label: const TextWidget(
                text: "Try Refresh", fontSize: 14, color: Colors.black87),
            style: ElevatedButton.styleFrom(
                backgroundColor: ColorName.primaryColor.withValues(alpha: 0.8)),
            onPressed: onRefresh,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextWidget(
                text: 'Error: $message',
                color: Colors.redAccent,
                fontSize: 16,
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                  backgroundColor: ColorName.primaryColor),
              child: const TextWidget(text: 'Retry', color: Colors.black),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildEcommerceTransactionCard(EcommercePayment transaction) {
    Color statusColor;
    String statusText = transaction.status.capitalizeFirstLetter();

    switch (transaction.status.toLowerCase()) {
      case 'confirmed':
      case 'completed':
      case 'approved':
        statusColor = Colors.greenAccent.shade700;
        break;
      case 'pending':
        statusColor = Colors.orangeAccent.shade700;
        break;
      case 'rejected':
      case 'failed':
        statusColor = Colors.redAccent.shade400;
        break;
      case 'new':
        statusColor = Colors.blueAccent.shade400;
      default:
        statusColor = Colors.grey.shade600;
    }

    final totalItems =
        transaction.quantity.fold(0, (prev, element) => prev + element);
    final formattedPrice = NumberFormat("#,##0.00", "en_US")
        .format(double.tryParse(transaction.totalPrice) ?? 0);

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      color: ColorName.darkColor.withValues(alpha: 0.85),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextWidget(
                      text: 'Order ID: #${transaction.orderId}',
                      fontSize: 17,
                      weight: FontWeight.bold,
                      color: ColorName.primaryColor),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(20)),
                  child: TextWidget(
                      text: statusText,
                      fontSize: 11,
                      weight: FontWeight.bold,
                      color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailRow(
                label: 'Total Price:', value: 'ETB $formattedPrice'),
            const SizedBox(height: 6),
            _buildDetailRow(label: 'Total Items:', value: '$totalItems'),
            const SizedBox(height: 6),
            _buildDetailRow(
                label: 'Date:',
                value: DateUtil.formatYyyyMmDdToLongMonthDayYear(
                    transaction.createdAt)),
            if (transaction.itemsDetail.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Divider(color: Colors.white24, height: 1),
              const SizedBox(height: 10),
              const TextWidget(
                  text: 'Items Purchased:',
                  color: Colors.white70,
                  weight: FontWeight.w600),
              const SizedBox(height: 8),
              ...transaction.itemsDetail.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 4.0),
                    child: TextWidget(
                        text: '• ${item.name.capitalizeFirstLetter()}',
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 14),
                  )),
            ]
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
