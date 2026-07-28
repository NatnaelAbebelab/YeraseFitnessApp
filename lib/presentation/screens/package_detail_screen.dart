import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/data/package_plan_model.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/utils/string_utils.dart';
import 'package:yerase/data/payment_method_model.dart';
import 'package:yerase/bloc/package_subscription_bloc/package_subscription_bloc.dart';
import 'package:yerase/repositories/package_repository.dart';

import '../../core/settings/settings.dart';
import '../../core/utils/show_snackbar.dart' as app_snackbar;
import '../../config/router.dart';
import '../widgets/confirmation_dialog_bottom_sheet.dart';
import 'package:yerase/core/constants/entity_constants.dart';

class PackageDetailScreen extends StatefulWidget {
  final PackagePlan packagePlan;

  const PackageDetailScreen({super.key, required this.packagePlan});

  @override
  State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  File? _paymentProofImage;
  final ImagePicker _picker = ImagePicker();

  List<PaymentMethodModel> _paymentMethods = [];
  PaymentMethodModel? _selectedPaymentMethod;
  bool _isLoadingPaymentMethods = true;
  String? _userEmail;

  @override
  void initState() {
    super.initState();
    _loadUserEmail();
    _fetchPaymentMethods();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _showSubscriptionInfoPopup();
      }
    });
  }

  Future<void> _loadUserEmail() async {
    String? email = await Settings.getUserEmail();
    if (!mounted) return;
    setState(() {
      _userEmail = email;
    });

    if (_userEmail == null) {
      log("User email not found in settings. User might not be logged in.");
    }
  }

  void _showSubscriptionInfoPopup() {
    final currentScreenContext = context;
    if (!mounted || !ModalRoute.of(currentScreenContext)!.isCurrent) {
      log("[WARN] _showSubscriptionInfoPopup: Cannot show, context not active or current.");
      return;
    }

    showReusableConfirmationBottomSheet(
      context: currentScreenContext,
      iconData: Icons.info_outline_rounded,
      iconColor: ColorName.primaryColor,
      iconSize: 36,
      title: 'Payment Confirmation',
      titleColor: Colors.white,
      description:
          'To complete your subscription for "${capitalizeWords(widget.packagePlan.name)}", please pay ETB ${widget.packagePlan.price.toStringAsFixed(0)} '
          'for ${widget.packagePlan.duration} days. Then, upload a screenshot or photo of your payment confirmation below.',
      descriptionColor: Colors.white70,
      actions: [
        BottomSheetAction(
          text: 'OK, GOT IT',
          onPressed: () {},
          isPrimary: true,
        ),
      ],
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
          source: source, imageQuality: 80, maxHeight: 1024, maxWidth: 1024);
      if (pickedFile != null) {
        if (!mounted) return;
        setState(() {
          _paymentProofImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      log("Error picking image: $e");
      if (!mounted) return;
      app_snackbar.showSnackBar(context, 'Error picking image: ${e.toString()}',
          isError: true);
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
        context: context,
        backgroundColor: ColorName.darkColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (BuildContext bc) {
          return SafeArea(
            child: Container(
              decoration: const BoxDecoration(
                color: ColorName.darkColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Wrap(
                children: <Widget>[
                  ListTile(
                      leading: const Icon(Icons.photo_library_outlined,
                          color: ColorName.primaryColor),
                      title: const TextWidget(
                          text: 'Choose from Gallery', color: Colors.white),
                      onTap: () {
                        Navigator.of(context).pop();
                        _pickImage(ImageSource.gallery);
                      }),
                  ListTile(
                    leading: const Icon(Icons.camera_alt_outlined,
                        color: ColorName.primaryColor),
                    title: const TextWidget(
                        text: 'Take a Photo', color: Colors.white),
                    onTap: () {
                      Navigator.of(context).pop();
                      _pickImage(ImageSource.camera);
                    },
                  ),
                ],
              ),
            ),
          );
        });
  }

  Future<void> _fetchPaymentMethods() async {
    if (!mounted) return;
    setState(() {
      _isLoadingPaymentMethods = true;
    });

    try {
      final packageRepository = context.read<PackageRepository>();
      final result = await packageRepository.fetchPaymentMethods();

      if (!mounted) return;

      result.fold(
        (failure) {
          log("Error fetching payment methods: ${failure.reason}");
          if (mounted) {
            app_snackbar.showSnackBar(
                context, 'Failed to load payment methods: ${failure.reason}',
                isError: true);
            setState(() {
              _paymentMethods = [];
            });
          }
        },
        (methods) {
          if (mounted) {
            setState(() {
              _paymentMethods = methods;
            });
            log("Payment methods fetched: ${methods.length}");
          }
        },
      );
    } catch (e, stackTrace) {
      log("Exception during _fetchPaymentMethods: $e\n$stackTrace");
      if (mounted) {
        app_snackbar.showSnackBar(context,
            'An unexpected error occurred while fetching payment methods.',
            isError: true);
        setState(() {
          _paymentMethods = [];
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingPaymentMethods = false;
        });
      }
    }
  }

  void _triggerSubscriptionFlow() {
    if (_paymentProofImage == null) {
      app_snackbar.showSnackBar(
          context, 'Please upload your payment proof image.',
          isError: true);
      return;
    }

    if (_isLoadingPaymentMethods) {
      app_snackbar.showSnackBar(
          context, 'Payment methods are still loading. Please wait.',
          isError: true);
      return;
    }
    if (_paymentMethods.isEmpty && !_isLoadingPaymentMethods) {
      app_snackbar.showSnackBar(
          context, 'No payment methods available. Trying to reload...',
          isError: true);
      _fetchPaymentMethods();
      return;
    }
    if (_userEmail == null || _userEmail!.isEmpty) {
      app_snackbar.showSnackBar(context,
          'User information not found. Please log in again or check your connection.',
          isError: true);
      return;
    }
    _showPaymentMethodSelectionDialog();
  }

  void _showPaymentMethodSelectionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        PaymentMethodModel? dialogScopedSelectedMethod = _selectedPaymentMethod;
        return StatefulBuilder(
          builder: (stfContext, setDialogState) {
            return AlertDialog(
              backgroundColor: ColorName.darkColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                      color: ColorName.primaryColor.withValues(alpha: 0.5))),
              title: const TextWidget(
                text: 'Select Payment Method',
                color: Colors.white,
                fontSize: 19,
                weight: FontWeight.bold,
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: _isLoadingPaymentMethods
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: ColorName.primaryColor))
                    : _paymentMethods.isEmpty
                        ? Center(
                            child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const TextWidget(
                                  text: "No payment methods found.",
                                  color: Colors.white70),
                              const SizedBox(height: 10),
                              TextButton(
                                onPressed: () {
                                  _fetchPaymentMethods();
                                },
                                child: const TextWidget(
                                    text: "RETRY",
                                    color: ColorName.primaryColor),
                              )
                            ],
                          ))
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: _paymentMethods.length,
                            itemBuilder: (BuildContext listContext, int index) {
                              final method = _paymentMethods[index];
                              return RadioListTile<PaymentMethodModel>(
                                title: TextWidget(
                                    text: capitalizeWords(method.name),
                                    color: Colors.white),
                                value: method,
                                groupValue: dialogScopedSelectedMethod,
                                activeColor: ColorName.primaryColor,
                                onChanged: (PaymentMethodModel? value) {
                                  setDialogState(() {
                                    dialogScopedSelectedMethod = value;
                                  });
                                },
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 0, vertical: 4),
                              );
                            },
                          ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const TextWidget(
                      text: 'CANCEL',
                      fontSize: 15,
                      color: Colors.white70,
                      weight: FontWeight.bold),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                ),
                TextButton(
                  child: const TextWidget(
                      text: 'CONFIRM & SUBMIT',
                      fontSize: 16,
                      color: ColorName.primaryColor,
                      weight: FontWeight.bold),
                  onPressed: () {
                    if (dialogScopedSelectedMethod == null) {
                      app_snackbar.showSnackBar(
                          context, 'Please select a payment method.',
                          isError: true);
                      return;
                    }
                    if (_paymentProofImage == null) {
                      app_snackbar.showSnackBar(context,
                          'Payment proof is missing. Please upload it.',
                          isError: true);
                      Navigator.of(dialogContext).pop();
                      return;
                    }
                    if (_userEmail == null || _userEmail!.isEmpty) {
                      app_snackbar.showSnackBar(context,
                          'User information not found. Cannot proceed.',
                          isError: true);
                      Navigator.of(dialogContext).pop();
                      return;
                    }

                    setState(() {
                      _selectedPaymentMethod = dialogScopedSelectedMethod;
                    });

                    Navigator.of(dialogContext).pop();

                    context.read<PackageSubscriptionBloc>().add(
                          SubmitPackageSubscription(
                            userEmail: _userEmail!,
                            planId: widget.packagePlan.id,
                            paymentMethodId: _selectedPaymentMethod!.id,
                            paymentProofImage: _paymentProofImage!,
                          ),
                        );
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSuccessSnackbar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: TextWidget(text: message, color: Colors.black, fontSize: 14),
        backgroundColor: ColorName.primaryColor,
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height * 0.05,
          left: (MediaQuery.of(context).size.width -
                  (MediaQuery.of(context).size.width * 0.9 > 450.0
                      ? 450.0
                      : MediaQuery.of(context).size.width * 0.9)) /
              2,
          right: (MediaQuery.of(context).size.width -
                  (MediaQuery.of(context).size.width * 0.9 > 450.0
                      ? 450.0
                      : MediaQuery.of(context).size.width * 0.9)) /
              2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PackageSubscriptionBloc, PackageSubscriptionState>(
      listener: (context, state) {
        if (state is PackageSubscriptionSuccess) {
          log("BlocListener: PackageSubscriptionSuccess received.");
          _showSuccessSnackbar(state.message);
          if (mounted) {
            setState(() {
              _selectedPaymentMethod = null;
              _paymentProofImage = null;
            });
          }
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) {
              context.goNamed(RouteName.shellHome);
            }
          });
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted)
              context
                  .read<PackageSubscriptionBloc>()
                  .add(ResetPackageSubscriptionState());
          });
        } else if (state is PackageSubscriptionFailure) {
          log("BlocListener: PackageSubscriptionFailure received - ${state.errorMessage}");
          if (mounted) {
            app_snackbar.showSnackBar(
                context, 'Subscription failed: ${state.errorMessage}',
                isError: true);
            context
                .read<PackageSubscriptionBloc>()
                .add(ResetPackageSubscriptionState());
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            const BackgroundImageWidget(),
            Column(
              children: [
                AppBar(
                  title: TextWidget(
                      text:
                          '${capitalizeWords(widget.packagePlan.name)} Subscription',
                      color: Colors.white,
                      fontSize: 20,
                      weight: FontWeight.w600),
                  backgroundColor: Colors.transparent,
                  elevation: 1,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 100.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          Center(
                            child: TextWidget(
                              text: capitalizeWords(widget.packagePlan.name),
                              fontSize: 26,
                              color: ColorName.primaryColor,
                              weight: FontWeight.bold,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: TextWidget(
                              text: widget.packagePlan.overview
                                      .capitalizeFirstLetter(),
                              fontSize: 15,
                              color: Colors.white.withValues(alpha: 0.9),
                              lineHeight: 1.5,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 25),
                          _buildInfoCard('Price:',
                              'Br.${widget.packagePlan.price.toStringAsFixed(0)}',
                              isPrice: true),
                          const SizedBox(height: 12),
                          _buildInfoCard('Duration:',
                              '${widget.packagePlan.duration} days'),
                          const SizedBox(height: 30),
                          const TextWidget(
                            text: 'What\'s Included:',
                            fontSize: 20,
                            color: Colors.white,
                            weight: FontWeight.bold,
                          ),
                          const SizedBox(height: 15),
                          if (widget.packagePlan.offers.isNotEmpty)
                            ...widget.packagePlan.offers
                                .where((offer) => offer.trim().isNotEmpty)
                                .map((offer) {
                              return _buildDetailListItem(
                                  text: offer.capitalizeFirstLetter(),
                                  isIncluded: true,
                                  isOffer: true);
                            }),
                          if (widget.packagePlan.offers
                                  .where((o) => o.trim().isNotEmpty)
                                  .isNotEmpty &&
                              widget.packagePlan.parsedEntities.any(
                                  (entity) => knownEntities
                                      .contains(entity.toLowerCase())))
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12.0),
                              child: Divider(
                                  color: Colors.white.withValues(alpha: 0.35),
                                  thickness: 1),
                            ),
                          ...knownEntities.map((entityKey) {
                            bool isIncluded =
                                widget.packagePlan.parsedEntities
                                    .contains(entityKey.toLowerCase());
                            String displayText = entityKey
                                .split(' ')
                                .map((word) => word.isNotEmpty
                                    ? word[0].toUpperCase() + word.substring(1)
                                    : '')
                                .join(' ');
                            return _buildDetailListItem(
                                text: displayText, isIncluded: isIncluded);
                          }),
                          const SizedBox(height: 35),
                          const TextWidget(
                            text: 'Upload Payment Proof',
                            fontSize: 20,
                            color: Colors.white,
                            weight: FontWeight.bold,
                          ),
                          const SizedBox(height: 15),
                          GestureDetector(
                            onTap: _showImagePickerOptions,
                            child: Container(
                              height: 200,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: _paymentProofImage == null
                                      ? ColorName.primaryColor
                                          .withValues(alpha: 0.7)
                                      : Colors.transparent,
                                  width: _paymentProofImage == null ? 1.5 : 0,
                                ),
                              ),
                              child: _paymentProofImage != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.file(
                                        _paymentProofImage!,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return Center(
                                              child: TextWidget(
                                            text:
                                                'Error loading: ${error.toString().length > 30 ? error.toString().substring(0, 30) : error.toString()}...',
                                            color: Colors.redAccent,
                                            textAlign: TextAlign.center,
                                          ));
                                        },
                                      ),
                                    )
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.cloud_upload_outlined,
                                            color: ColorName.primaryColor,
                                            size: 50),
                                        const SizedBox(height: 10),
                                        const TextWidget(
                                          text: 'Tap to upload image',
                                          color: Colors.white70,
                                          fontSize: 16,
                                        ),
                                        const TextWidget(
                                          text: '(Screenshot or Photo)',
                                          color: Colors.white54,
                                          fontSize: 12,
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          if (_paymentProofImage != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 10.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                    icon: const Icon(Icons.close_rounded,
                                        color: Colors.redAccent, size: 20),
                                    label: const TextWidget(
                                        text: 'Remove Image',
                                        color: Colors.redAccent,
                                        fontSize: 14),
                                    onPressed: () {
                                      setState(() {
                                        _paymentProofImage = null;
                                      });
                                    },
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                    )),
                              ),
                            ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton:
            BlocBuilder<PackageSubscriptionBloc, PackageSubscriptionState>(
          builder: (context, state) {
            if (state is PackageSubscriptionLoading) {
              return const Padding(
                padding: EdgeInsets.only(bottom: 20.0),
                child: CircularProgressIndicator(color: ColorName.primaryColor),
              );
            }
            return Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
              child: ButtonWidget(
                onPressed:
                    _isLoadingPaymentMethods ? null : _triggerSubscriptionFlow,
                backgroundColor: _isLoadingPaymentMethods
                    ? Colors.grey
                    : ColorName.primaryColor,
                height: 50,
                width: double.infinity,
                borderRadius: BorderRadius.circular(25),
                child: const TextWidget(
                  text: 'Proceed to Subscription',
                  color: Colors.black,
                  fontSize: 17,
                  weight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, {bool isPrice = false}) {
    return Card(
      color: ColorName.darkColor.withValues(alpha: 0.85),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextWidget(
              text: label,
              fontSize: 17,
              color: Colors.white.withValues(alpha: 0.9),
              weight: FontWeight.w600,
            ),
            TextWidget(
              text: value,
              fontSize: isPrice ? 20 : 17,
              color: isPrice ? ColorName.primaryColor : Colors.white,
              weight: isPrice ? FontWeight.bold : FontWeight.w500,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailListItem(
      {required String text, required bool isIncluded, bool isOffer = false}) {
    String iconAsset =
        isIncluded ? Assets.svgs.checkMark : Assets.svgs.closeMark;
    Color iconColor = isIncluded
        ? (isOffer ? Colors.amber.shade600 : Colors.greenAccent.shade400)
        : Colors.redAccent.shade200.withValues(alpha: 0.8);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
            iconAsset,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
            width: 18,
            height: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextWidget(
              text: text,
              fontSize: 14,
              color: isIncluded
                  ? Colors.white.withValues(alpha: 0.9)
                  : Colors.white.withValues(alpha: 0.7),
              lineHeight: 1.4,
              weight: isIncluded ? FontWeight.w500 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
