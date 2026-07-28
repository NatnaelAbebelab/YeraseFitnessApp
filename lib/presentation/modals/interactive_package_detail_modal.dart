import 'dart:developer';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:yerase/bloc/package_subscription_bloc/package_subscription_bloc.dart';
import 'package:yerase/data/package_plan_model.dart';
import 'package:yerase/data/payment_method_model.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/core/utils/show_snackbar.dart' as app_snackbar;
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/gen/assets.gen.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:yerase/repositories/package_repository.dart';
import 'package:yerase/core/settings/settings.dart';
import 'package:yerase/core/constants/entity_constants.dart';
import 'package:yerase/utils/string_utils.dart';

import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/subscription/subscription_bloc.dart';

class InteractivePackageDetailModal extends StatefulWidget {
  final PackagePlan packagePlan;
  final Function(String successMessage)? onSubscriptionSuccess;
  final bool isUpgradeFlow;
  final String? currentSubscriptionId;

  const InteractivePackageDetailModal({
    super.key,
    required this.packagePlan,
    this.onSubscriptionSuccess,
    this.isUpgradeFlow = false,
    this.currentSubscriptionId,
  });

  @override
  State<InteractivePackageDetailModal> createState() =>
      _InteractivePackageDetailModalState();
}

class _InteractivePackageDetailModalState
    extends State<InteractivePackageDetailModal> {
  File? _paymentProofImage;
  final ImagePicker _picker = ImagePicker();

  List<PaymentMethodModel> _paymentMethods = [];
  PaymentMethodModel? _selectedPaymentMethod;
  bool _isLoadingPaymentMethods = true;
  String? _userEmail;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadUserEmailAndPaymentMethods();
  }

  Future<void> _loadUserEmailAndPaymentMethods() async {
    await _loadUserEmail();
    if (mounted && _userEmail != null) {
      await _fetchPaymentMethods();
    } else if (mounted && _userEmail == null) {
      setState(() {
        _isLoadingPaymentMethods = false;
      });
      log("[ModalDetail] User email not loaded. Subscription submission will be disabled/prompt login.");
    }
  }

  Future<void> _loadUserEmail() async {
    String? email = await Settings.getUserEmail();
    if (!mounted) return;
    setState(() {
      _userEmail = email;
    });
    if (_userEmail == null) {
      log("[ModalDetail] User email not found in settings for modal.");
    }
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
      log("[ModalDetail] Error picking image: $e");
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
                        Navigator.of(bc).pop();
                        _pickImage(ImageSource.gallery);
                      }),
                  ListTile(
                    leading: const Icon(Icons.camera_alt_outlined,
                        color: ColorName.primaryColor),
                    title: const TextWidget(
                        text: 'Take a Photo', color: Colors.white),
                    onTap: () {
                      Navigator.of(bc).pop();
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
          log("[ModalDetail] Error fetching payment methods: ${failure.reason}");
          if (mounted) {
            app_snackbar.showSnackBar(
                context, 'Failed to load payment options: ${failure.reason}',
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
            log("[ModalDetail] Payment methods fetched: ${methods.length}");
          }
        },
      );
    } catch (e, stackTrace) {
      log("[ModalDetail] Exception during _fetchPaymentMethods: $e\n$stackTrace");
      if (mounted) {
        app_snackbar.showSnackBar(
            context, 'An unexpected error occurred loading payment options.',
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
    if (_userEmail == null || _userEmail!.isEmpty) {
      app_snackbar.showSnackBar(context,
          'Your session might have expired. Please log in again to subscribe.',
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
    if (_selectedPaymentMethod == null) {
      app_snackbar.showSnackBar(context, 'Please select a payment method.',
          isError: true);
      return;
    }

    if (_paymentProofImage == null) {
      app_snackbar.showSnackBar(
          context, 'Please upload your payment proof image.',
          isError: true);
      return;
    }

    if (mounted) {
      setState(() {
        _isSubmitting = true;
      });
    }

    if (widget.isUpgradeFlow) {
      log("[ModalDetail] Dispatching UpgradeSubscriptionRequested for plan ${widget.packagePlan.id}");
      context.read<SubscriptionBloc>().add(
            UpgradeSubscriptionRequested(
              userEmail: _userEmail!,
              newPlanId: widget.packagePlan.id,
              paymentMethodId: _selectedPaymentMethod!.id,
              paymentProofImage: _paymentProofImage!,
            ),
          );
    } else {
      log("[ModalDetail] Dispatching SubmitPackageSubscription for new plan ${widget.packagePlan.id}");
      context.read<PackageSubscriptionBloc>().add(
            SubmitPackageSubscription(
              userEmail: _userEmail!,
              planId: widget.packagePlan.id,
              paymentMethodId: _selectedPaymentMethod!.id,
              paymentProofImage: _paymentProofImage!,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<PackageSubscriptionBloc, PackageSubscriptionState>(
          listener: (modalContext, state) {
            log("[ModalDetail NewSub Listener] State: ${state.runtimeType}");
            if (mounted) {
              setState(() {
                _isSubmitting = state is PackageSubscriptionLoading;
              });
            }

            if (state is PackageSubscriptionSuccess) {
              log("[ModalDetail NewSub Listener] PackageSubscriptionSuccess: ${state.message}");
              widget.onSubscriptionSuccess?.call(state.message);
            } else if (state is PackageSubscriptionFailure) {
              log("[ModalDetail NewSub Listener] PackageSubscriptionFailure: ${state.errorMessage}");
              if (mounted) {
                app_snackbar.showSnackBar(
                    modalContext, 'Subscription failed: ${state.errorMessage}',
                    isError: true);
              }
            }
          },
        ),
        BlocListener<SubscriptionBloc, SubscriptionState>(
          listener: (modalContext, state) {
            log("[ModalDetail Upgrade Listener] State: ${state.runtimeType}");
            if (mounted) {
              setState(() {
                _isSubmitting = state is SubscriptionUpgradeInProgress ||
                    state is SubscriptionLoading;
              });
            }

            if (state is SubscriptionUpgradeSuccessful) {
              log("[ModalDetail Upgrade Listener] SubscriptionUpgradeSuccessful: ${state.message}");
              widget.onSubscriptionSuccess?.call(state.message);
              final authState = context.read<AuthBloc>().state;
              if (authState is UserProfileLoaded) {
                context.read<SubscriptionBloc>().add(
                    FetchUserActiveSubscription(
                        userId: authState.userProfile.id.toString()));
              }
            } else if (state is SubscriptionUpgradeFailed) {
              log("[ModalDetail Upgrade Listener] SubscriptionUpgradeFailed: ${state.errorMessage}");
              if (mounted) {
                app_snackbar.showSnackBar(
                    modalContext, 'Upgrade failed: ${state.errorMessage}',
                    isError: true);
              }
            } else if (state is SubscriptionError && _isSubmitting) {
              log("[ModalDetail Upgrade Listener] SubscriptionError during upgrade: ${state.message}");
              if (mounted) {
                app_snackbar.showSnackBar(
                    modalContext, 'An error occurred: ${state.message}',
                    isError: true);
              }
            }
          },
        ),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12.0, bottom: 4.0),
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade600,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextWidget(
                    text: capitalizeWords(widget.packagePlan.name),
                    fontSize: 22,
                    color: ColorName.primaryColor,
                    weight: FontWeight.bold,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  if (widget.packagePlan.overview.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: TextWidget(
                        text:
                            widget.packagePlan.overview.capitalizeFirstLetter(),
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.85),
                        lineHeight: 1.4,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  const SizedBox(height: 20),
                  _buildInfoRow('Price:',
                      'Br. ${widget.packagePlan.price.toStringAsFixed(0)}'),
                  _buildInfoRow(
                      'Duration:', '${widget.packagePlan.duration} days'),
                  const SizedBox(height: 20),
                  const TextWidget(
                    text: 'What\'s Included:',
                    fontSize: 16,
                    color: Colors.white,
                    weight: FontWeight.w600,
                  ),
                  const SizedBox(height: 10),
                  if (widget.packagePlan.offers.isNotEmpty)
                    ...widget.packagePlan.offers
                        .where((offer) => offer.trim().isNotEmpty)
                        .map((offer) => _buildDetailListItem(
                            text: offer.capitalizeFirstLetter(),
                            isIncluded: true,
                            isOffer: true)),
                  if (widget.packagePlan.offers
                          .where((o) => o.trim().isNotEmpty)
                          .isNotEmpty &&
                      (widget.packagePlan.parsedEntities).any((entity) =>
                          knownEntities
                              .contains(entity.toLowerCase())))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Divider(
                          color: Colors.white.withValues(alpha: 0.2),
                          thickness: 0.5),
                    ),
                  ...knownEntities.map((entityKey) {
                    bool isIncluded = (widget.packagePlan.parsedEntities)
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
                  const SizedBox(height: 25),
                  TextWidget(
                    text: 'Select Payment Method',
                    fontSize: 16,
                    color: Colors.white,
                    weight: FontWeight.w600,
                  ),
                  const SizedBox(height: 10),
                  _isLoadingPaymentMethods
                      ? const Center(
                          child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: ColorName.primaryColor)))
                      : _paymentMethods.isEmpty
                          ? Row(
                              children: [
                                const Expanded(
                                    child: TextWidget(
                                        text: "No payment methods loaded.",
                                        color: Colors.white70,
                                        fontSize: 13)),
                                TextButton(
                                    onPressed: _isSubmitting
                                        ? null
                                        : _fetchPaymentMethods,
                                    child: const TextWidget(
                                        text: "RETRY",
                                        color: ColorName.primaryColor,
                                        fontSize: 13)),
                              ],
                            )
                          : DropdownButtonFormField<PaymentMethodModel>(
                              initialValue: _selectedPaymentMethod,
                              items: _paymentMethods
                                  .map((PaymentMethodModel method) {
                                return DropdownMenuItem<PaymentMethodModel>(
                                  value: method,
                                  child: Text(capitalizeWords(method.name)),
                                );
                              }).toList(),
                              onChanged: _isSubmitting
                                  ? null
                                  : (PaymentMethodModel? newValue) {
                                      setState(() {
                                        _selectedPaymentMethod = newValue;
                                      });
                                    },
                              decoration: InputDecoration(
                                hint: const Text(
                                  'Select payment method',
                                  style: TextStyle(
                                    color: Colors.white60,
                                    fontSize: 14,
                                  ),
                                ),
                                hintStyle: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    fontSize: 14),
                                filled: true,
                                fillColor: Colors.black.withValues(alpha: 0.2),
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                        color: Colors.white
                                            .withValues(alpha: 0.3))),
                                enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                        color: Colors.white
                                            .withValues(alpha: 0.3))),
                                focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: ColorName.primaryColor,
                                        width: 1.5)),
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 15, vertical: 14),
                              ),
                              dropdownColor: ColorName.darkColor,
                              iconEnabledColor: ColorName.primaryColor,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 14),
                            ),
                  const SizedBox(height: 25),
                  TextWidget(
                    text: 'Upload Payment Proof',
                    fontSize: 16,
                    color: Colors.white,
                    weight: FontWeight.w600,
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: _isSubmitting ? null : _showImagePickerOptions,
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _paymentProofImage == null
                              ? ColorName.primaryColor.withValues(alpha: 0.6)
                              : Colors.transparent,
                          width: _paymentProofImage == null ? 1 : 0,
                        ),
                      ),
                      child: _paymentProofImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: Image.file(
                                _paymentProofImage!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Center(
                                        child: TextWidget(
                                            text: 'Error preview',
                                            color: Colors.redAccent)),
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.cloud_upload_outlined,
                                    color: ColorName.primaryColor, size: 40),
                                const SizedBox(height: 8),
                                const TextWidget(
                                    text: 'Tap to upload image',
                                    color: Colors.white70,
                                    fontSize: 14),
                              ],
                            ),
                    ),
                  ),
                  if (_paymentProofImage != null && !_isSubmitting)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        icon: const Icon(Icons.close_rounded,
                            color: Colors.redAccent, size: 18),
                        label: const TextWidget(
                            text: 'Remove',
                            color: Colors.redAccent,
                            fontSize: 13),
                        onPressed: () =>
                            setState(() => _paymentProofImage = null),
                        style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4)),
                      ),
                    ),
                  const SizedBox(height: 30),
                  ButtonWidget(
                    onPressed: _isSubmitting || _userEmail == null
                        ? null
                        : _triggerSubscriptionFlow,
                    backgroundColor: _userEmail == null
                        ? Colors.grey.shade600
                        : ColorName.primaryColor,
                    height: 50,
                    width: double.infinity,
                    borderRadius: BorderRadius.circular(15),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                                color: Colors.black, strokeWidth: 3))
                        : TextWidget(
                            text: _userEmail == null
                                ? 'Login to Subscribe'
                                : 'Confirm & Subscribe',
                            color: Colors.black,
                            fontSize: 16,
                            weight: FontWeight.bold,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextWidget(
              text: label,
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.8)),
          TextWidget(
              text: value,
              fontSize: 14,
              color: Colors.white,
              weight: FontWeight.w600),
        ],
      ),
    );
  }

  Widget _buildDetailListItem(
      {required String text, required bool isIncluded, bool isOffer = false}) {
    String iconAsset =
        isIncluded ? Assets.svgs.checkMark : Assets.svgs.closeMark;
    Color iconColor = isIncluded
        ? (isOffer ? Colors.amber.shade700 : Colors.greenAccent.shade400)
        : Colors.redAccent.shade200.withValues(alpha: 0.8);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(iconAsset,
              colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
              width: 16,
              height: 16),
          const SizedBox(width: 12),
          Expanded(
            child: TextWidget(
              text: text,
              fontSize: 13,
              color: isIncluded
                  ? Colors.white.withValues(alpha: 0.9)
                  : Colors.white.withValues(alpha: 0.65),
              lineHeight: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
