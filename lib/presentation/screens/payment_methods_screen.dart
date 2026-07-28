import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yerase/bloc/payment-methods/payment_methods_bloc.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/core/utils/show_snackbar.dart' as app_snackbar;
import 'package:yerase/utils/string_utils.dart';
import 'dart:ui';
import '../../data/payment_method_model.dart';

class PaymentMethodsScreen extends StatefulWidget {
  static const String routeName = '/payment-methods';
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PaymentMethodsBloc>().add(FetchPaymentMethods());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Container(color: ColorName.darkColor.withValues(alpha: 0.6)),
          ),
        ),
        title: const TextWidget(
          text: 'Payment Methods',
          color: Colors.white,
          fontSize: 20,
          weight: FontWeight.w600,
        ),
      ),
      body: Stack(
        children: [
          const BackgroundImageWidget(),
          BlocBuilder<PaymentMethodsBloc, PaymentMethodsState>(
            builder: (context, state) {
              if (state is PaymentMethodsLoading) {
                return const Center(
                  child:
                      CircularProgressIndicator(color: ColorName.primaryColor),
                );
              }
              if (state is PaymentMethodsError) {
                return _buildErrorState(state.message);
              }
              if (state is PaymentMethodsLoaded) {
                if (state.paymentMethods.isEmpty) {
                  return _buildEmptyState();
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    context
                        .read<PaymentMethodsBloc>()
                        .add(FetchPaymentMethods());
                  },
                  color: ColorName.primaryColor,
                  backgroundColor: ColorName.darkColor,
                  child: ListView.builder(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top + 12,
                      left: 16,
                      right: 16,
                      bottom: 20,
                    ),
                    itemCount: state.paymentMethods.length,
                    itemBuilder: (context, index) {
                      final method = state.paymentMethods[index];
                      return _buildPaymentMethodCard(method);
                    },
                  ),
                );
              }
              return const Center(
                child: TextWidget(
                    text: 'Loading payment methods...', color: Colors.white70),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard(PaymentMethodModel method) {
    final iconUrl = (method.icon != null && method.icon!.isNotEmpty)
        ? '$getPaymentMethodIcon${method.icon}'
        : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      color: ColorName.darkColor.withValues(alpha: 0.85),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
      ),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: (iconUrl != null)
                    ? CachedNetworkImage(
                        imageUrl: iconUrl,
                        fit: BoxFit.contain,
                        //fit: BoxFit.cover,
                        placeholder: (context, url) => const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: ColorName.darkColor),
                        ),
                        errorWidget: (context, url, error) => const Icon(
                          Icons.business,
                          color: ColorName.darkColor,
                          size: 30,
                        ),
                      )
                    : const Icon(
                        Icons.business,
                        color: ColorName.darkColor,
                        size: 30,
                      ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextWidget(
                    text: method.name.toUpperCase(),
                    fontSize: 17,
                    weight: FontWeight.bold,
                    color: ColorName.primaryColor,
                  ),
                  const SizedBox(height: 6),
                  _buildDetailRow(
                    label: 'Account Name:',
                    value: method.accountHolder.capitalizeFirstLetter(),
                  ),
                  const SizedBox(height: 4),
                  _buildDetailRow(
                    label: 'Account Number:',
                    value: method.accountNumber,
                    canCopy: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
      {required String label, required String value, bool canCopy = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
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
        if (canCopy)
          IconButton(
            icon: const Icon(Icons.copy, size: 16, color: Colors.white54),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value));
              app_snackbar.showSnackBar(
                context,
                'Account number copied to clipboard!',
                isError: false,
              );
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            tooltip: 'Copy Account Number',
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const TextWidget(
            text: 'No payment methods are available at the moment.',
            color: Colors.white70,
            fontSize: 16,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh, size: 18),
            label: const TextWidget(
                text: "Try Again", fontSize: 14, color: Colors.black87),
            style: ElevatedButton.styleFrom(
                backgroundColor: ColorName.primaryColor.withValues(alpha: 0.9)),
            onPressed: () {
              context.read<PaymentMethodsBloc>().add(FetchPaymentMethods());
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 48),
            const SizedBox(height: 16),
            TextWidget(
              text: 'Error: $message',
              color: Colors.redAccent,
              fontSize: 16,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const TextWidget(text: 'Retry', color: Colors.black),
              onPressed: () {
                context.read<PaymentMethodsBloc>().add(FetchPaymentMethods());
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: ColorName.primaryColor),
            )
          ],
        ),
      ),
    );
  }
}
