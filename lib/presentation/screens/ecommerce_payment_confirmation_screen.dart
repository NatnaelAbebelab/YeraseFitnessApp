import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:yerase/data/payment_method_model.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/repositories/package_repository.dart';
import 'package:yerase/core/utils/show_snackbar.dart' as app_snackbar;
import 'package:dotted_border/dotted_border.dart';
import '../../bloc/shop/cart/cart_bloc.dart';
import '../../config/router.dart';

class PaymentConfirmationScreen extends StatefulWidget {
  final double totalPrice;
  final int totalItems;

  const PaymentConfirmationScreen({
    super.key,
    required this.totalPrice,
    required this.totalItems,
  });

  @override
  State<PaymentConfirmationScreen> createState() =>
      _PaymentConfirmationScreenState();
}

class _PaymentConfirmationScreenState extends State<PaymentConfirmationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  PaymentMethodModel? _selectedPaymentMethod;
  File? _selectedProofImage;
  final ImagePicker _picker = ImagePicker();

  List<PaymentMethodModel> _paymentMethods = [];
  bool _isLoadingMethods = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _fetchPaymentMethods();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  String _formatNumberWithCommas(double number) {
    final numberFormat = NumberFormat("#,##0.00", "en_US");
    return numberFormat.format(number);
  }

  Future<void> _fetchPaymentMethods() async {
    if (!mounted) return;
    setState(() => _isLoadingMethods = true);
    final result =
        await context.read<PackageRepository>().fetchPaymentMethods();
    if (!mounted) return;

    result.fold(
      (failure) {
        app_snackbar.showSnackBar(
            context, 'Failed to load payment methods: ${failure.reason}',
            isError: true);
      },
      (methods) {
        setState(() {
          _paymentMethods = methods;
          if (methods.isNotEmpty) {
            _selectedPaymentMethod = methods.first;
          }
        });
      },
    );
    setState(() => _isLoadingMethods = false);
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image =
        await _picker.pickImage(source: source, imageQuality: 80);
    if (image != null) {
      setState(() {
        _selectedProofImage = File(image.path);
      });
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
        context: context,
        backgroundColor: ColorName.darkColor,
        builder: (context) {
          return SafeArea(
            child: Wrap(
              children: <Widget>[
                ListTile(
                    leading: const Icon(Icons.photo_library,
                        color: ColorName.primaryColor),
                    title: const TextWidget(
                        text: 'Photo Library', color: Colors.white),
                    onTap: () {
                      _pickImage(ImageSource.gallery);
                      Navigator.of(context).pop();
                    }),
                ListTile(
                  leading: const Icon(Icons.photo_camera,
                      color: ColorName.primaryColor),
                  title: const TextWidget(text: 'Camera', color: Colors.white),
                  onTap: () {
                    _pickImage(ImageSource.camera);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          );
        });
  }

  void _submitPayment() {
    if (_isSubmitting) return;

    if (_formKey.currentState!.validate()) {
      if (_selectedPaymentMethod == null) {
        app_snackbar.showSnackBar(context, "Please select a payment method.",
            isError: true);
        return;
      }
      if (_selectedProofImage == null) {
        app_snackbar.showSnackBar(
            context, "Please upload a payment proof/receipt.",
            isError: true);
        return;
      }

      setState(() => _isSubmitting = true);

      context.read<CartBloc>().add(
            ConfirmPayment(
              phone: _phoneController.text,
              paymentMethodId: _selectedPaymentMethod!.id,
              proofImage: _selectedProofImage!,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CartBloc, CartState>(
        listener: (context, state) {
          if (!mounted) return;

          if (state is CartLoading) {
            setState(() => _isSubmitting = true);
          }

          if (state is CartActionFailure) {
            setState(() => _isSubmitting = false);
            app_snackbar.showSnackBar(context, state.message, isError: true);
          }

          if (state is CheckoutSuccess) {
            app_snackbar.showSnackBar(context, state.message);
            context.read<CartBloc>().add(ClearCart());
            context.goNamed(RouteName.transactionHistory);
          }
        },
        child: Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const TextWidget(
              text: 'Confirm Payment',
              color: Colors.white,
              fontSize: 20,
              weight: FontWeight.w600,
            ),
            backgroundColor: ColorName.darkColor.withValues(alpha: 0.85),
            elevation: 2.0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_outlined, color: Colors.white),
              onPressed: () => context.pop(),
            ),
          ),
          body: Stack(
            children: [
              const Positioned.fill(child: BackgroundImageWidget()),
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildOrderSummary(),
                        const SizedBox(height: 24),
                        _buildTextFormField(
                          controller: _phoneController,
                          label: 'Phone Number',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        const TextWidget(
                            text: 'Payment Method',
                            color: Colors.white70,
                            fontSize: 14),
                        const SizedBox(height: 8),
                        _isLoadingMethods
                            ? const Center(
                                child: CircularProgressIndicator(
                                    color: ColorName.primaryColor))
                            : _buildPaymentMethodDropdown(),
                        const SizedBox(height: 24),
                        const TextWidget(
                            text: 'Upload Payment Proof',
                            color: Colors.white70,
                            fontSize: 14),
                        const SizedBox(height: 8),
                        _buildImagePicker(),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: _buildConfirmButton(),
        ));
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextWidget(
            text: 'Total (${widget.totalItems} items)',
            color: Colors.white.withValues(alpha: 0.8),
            fontSize: 16,
          ),
          TextWidget(
            text: 'Br. ${_formatNumberWithCommas(widget.totalPrice)}',
            color: Colors.white,
            fontSize: 22,
            weight: FontWeight.bold,
          ),
        ],
      ),
    );
  }

  Widget _buildTextFormField(
      {required TextEditingController controller,
      required String label,
      required IconData icon,
      TextInputType? keyboardType}) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        prefixIcon: Icon(icon, color: Colors.white54),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.1),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: ColorName.primaryColor)),
      ),
      validator: (value) => (value == null || value.isEmpty)
          ? 'This field cannot be empty'
          : null,
    );
  }

  Widget _buildPaymentMethodDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<PaymentMethodModel>(
          value: _selectedPaymentMethod,
          isExpanded: true,
          dropdownColor: ColorName.darkColor,
          icon: const Icon(Icons.arrow_drop_down, color: Colors.white54),
          style: const TextStyle(color: Colors.white),
          items: _paymentMethods.map((method) {
            return DropdownMenuItem(
                value: method, child: Text(method.name.toUpperCase()));
          }).toList(),
          onChanged: (value) {
            setState(() => _selectedPaymentMethod = value);
          },
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _showImagePickerOptions,
      child: DottedBorder(
        color: Colors.white.withValues(alpha: 0.4),
        strokeWidth: 1.5,
        radius: const Radius.circular(12),
        dashPattern: const [6, 5],
        borderType: BorderType.RRect,
        child: Container(
          height: 120,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            image: _selectedProofImage != null
                ? DecorationImage(
                    image: FileImage(_selectedProofImage!),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: _selectedProofImage == null
              ? const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.cloud_upload_outlined,
                        color: Colors.white54, size: 30),
                    SizedBox(height: 8),
                    Text("Tap to upload receipt",
                        style: TextStyle(color: Colors.white54)),
                  ],
                )
              : Align(
                  alignment: Alignment.topRight,
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: Colors.white,
                        shadows: [Shadow(color: Colors.black, blurRadius: 4)]),
                    onPressed: () => setState(() => _selectedProofImage = null),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, MediaQuery.of(context).padding.bottom + 16),
      color: ColorName.darkColor.withValues(alpha: 0.95),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _submitPayment,
          style: ElevatedButton.styleFrom(
            backgroundColor: ColorName.primaryColor,
            foregroundColor: ColorName.darkColor,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                      strokeWidth: 3, color: ColorName.darkColor),
                )
              : const TextWidget(
                  text: 'Confirm & Pay', weight: FontWeight.bold),
        ),
      ),
    );
  }
}
