import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/text_field_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/data/get_me_model.dart';

import '../../bloc/profile/profile_bloc.dart';
import '../../core/constants/url_constants.dart';
import '../../core/utils/show_snackbar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

const String baseProfileImageUrl = profilePicUrl;

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _weightController;
  late TextEditingController _heightController;
  DateTime? _selectedBirthday;
  String? _selectedGender;
  File? _profileImageFile;

  String? _networkProfileImageName;
  bool _isLoading = true;

  final ImagePicker _picker = ImagePicker();
  final DateFormat _internalDateFormatter = DateFormat('yyyy-MM-dd');
  final DateFormat _displayDateFormatter = DateFormat('MMM dd, yyyy');

  @override
  void initState() {
    super.initState();

    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _emailController = TextEditingController();
    _phoneController = TextEditingController();
    _weightController = TextEditingController();
    _heightController = TextEditingController();

    context.read<ProfileBloc>().add(const FetchUserProfile());
  }

  void _populateFormFields(UserProfile userProfile) {
    _firstNameController.text = userProfile.firstName;
    _lastNameController.text = userProfile.lastName;
    _emailController.text = userProfile.email;
    _phoneController.text = userProfile.phone ?? '';

    String weightStr = userProfile.weight.toString();
    int existingDecimalPlaces = 0;
    if (weightStr.contains('.')) {
      existingDecimalPlaces = weightStr.split('.')[1].length;
    }
    _weightController.text = userProfile.weight
        .toStringAsFixed(existingDecimalPlaces > 0 ? existingDecimalPlaces : 1);

    String heightStr = userProfile.height.toString();
    if (heightStr.contains('.')) {
      existingDecimalPlaces = heightStr.split('.')[1].length;
      if (existingDecimalPlaces > 2) existingDecimalPlaces = 2;
    } else {
      existingDecimalPlaces = 2;
    }
    _heightController.text =
        userProfile.height.toStringAsFixed(existingDecimalPlaces);

    setState(() {
      _selectedGender = userProfile.gender;
      _networkProfileImageName = userProfile.profile;
      _selectedBirthday = null;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    final XFile? pickedFile =
        await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImageFile = File(pickedFile.path);
        _networkProfileImageName = null;
      });
    }
  }

  Future<void> _selectBirthday(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedBirthday ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: ColorName.primaryColor,
              onPrimary: ColorName.darkColor,
              surface: ColorName.darkColor,
              onSurface: Colors.white,
              secondary: ColorName.primaryColor.withValues(alpha: 0.5),
              onSecondary: Colors.white,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: ColorName.primaryColor,
              ),
            ),
            dialogTheme: DialogThemeData(
                backgroundColor: ColorName.darkColor.withValues(alpha: 0.95)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedBirthday) {
      setState(() {
        _selectedBirthday = picked;
      });
    }
  }

  void _updateNumericField(TextEditingController controller, double change,
      {bool isDouble = false, double minValue = 1}) {
    double currentValue;

    if (controller.text.isEmpty) {
      currentValue = minValue - change;
    } else {
      currentValue = (isDouble
              ? double.tryParse(controller.text)
              : int.tryParse(controller.text)?.toDouble()) ??
          minValue;
    }

    currentValue += change;

    if (currentValue < minValue) {
      currentValue = minValue;
    }

    setState(() {
      if (isDouble) {
        String changeStr = change.abs().toString();
        int decimalPlaces = 0;
        if (changeStr.contains('.')) {
          decimalPlaces = changeStr.split('.')[1].length;
          if (decimalPlaces > 2) decimalPlaces = 2;
        }
        controller.text = currentValue.toStringAsFixed(decimalPlaces);
      } else {
        controller.text = currentValue.toInt().toString();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const TextWidget(
          text: 'Edit Profile Account',
          color: Colors.white,
          fontSize: 20,
          weight: FontWeight.w600,
        ),
        backgroundColor: Colors.transparent,
        elevation: 1,
      ),
      extendBodyBehindAppBar: true,
      body: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileFetchSuccess) {
            _populateFormFields(state.userProfile);
          } else if (state is ProfileFetchFailure) {
            setState(() {
              _isLoading = false;
            });
            showSnackBar(context, 'Error fetching profile: ${state.error}',
                isError: true);
          } else if (state is ProfileUpdateSuccess) {
            showSnackBar(context, state.message, isError: false);
          } else if (state is ProfileUpdateFailure) {
            showSnackBar(context, state.error, isError: true);
          }
        },
        child: Stack(
          children: [
            const BackgroundImageWidget(),
            if (_isLoading)
              const Center(
                  child:
                      CircularProgressIndicator(color: ColorName.primaryColor))
            else
              Padding(
                padding: EdgeInsets.only(
                  top: kToolbarHeight + MediaQuery.of(context).padding.top + 10,
                  left: 16.0,
                  right: 16.0,
                  bottom: 16.0,
                ),
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 20),
                        _buildProfileImagePicker(),
                        const SizedBox(height: 30),
                        _buildTextField(_firstNameController, 'First Name',
                            Icons.person_outline),
                        _buildTextField(_lastNameController, 'Last Name',
                            Icons.person_outline),
                        _buildTextField(_emailController, 'Email',
                            Icons.alternate_email_outlined,
                            keyboardType: TextInputType.emailAddress,
                            enabled: true),
                        _buildTextField(
                            _phoneController, 'Phone', Icons.phone_outlined,
                            keyboardType: TextInputType.phone),
                        _buildNumericInputWithInternalVerticalControls(
                            controller: _weightController,
                            label: 'Weight (kg)',
                            iconData: Icons.fitness_center_outlined,
                            increment: 1,
                            isDouble: true,
                            minValue: 1),
                        _buildNumericInputWithInternalVerticalControls(
                            controller: _heightController,
                            label: 'Height (m)',
                            iconData: Icons.height_outlined,
                            increment: 0.01,
                            isDouble: true,
                            minValue: 0.1),
                        _buildBirthdayPicker(context),
                        _buildGenderDropdown(),
                        const SizedBox(height: 40),
                        BlocBuilder<ProfileBloc, ProfileState>(
                          builder: (context, state) {
                            if (state is ProfileUpdateInProgress) {
                              return const Center(
                                  child: CircularProgressIndicator());
                            }
                            return ButtonWidget(
                              onPressed: () {
                                if (_selectedBirthday == null) {
                                  showSnackBar(
                                      context, 'Please select your birthday.',
                                      isError: true);
                                  return;
                                }
                                if (_formKey.currentState!.validate()) {
                                  context.read<ProfileBloc>().add(
                                        UpdateUserProfileEvent(
                                          fname:
                                              _firstNameController.text.trim(),
                                          lname:
                                              _lastNameController.text.trim(),
                                          email: _emailController.text.trim(),
                                          phone: _phoneController.text.trim(),
                                          weight: _weightController.text.trim(),
                                          height: _heightController.text.trim(),
                                          birthday: _selectedBirthday,
                                          gender: _selectedGender,
                                          profileImageFile: _profileImageFile,
                                        ),
                                      );
                                }
                              },
                              child: const TextWidget(
                                text: 'Save Changes',
                                fontSize: 18,
                                weight: FontWeight.w600,
                                color: ColorName.darkColor,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImagePicker() {
    ImageProvider? backgroundImage;
    if (_profileImageFile != null) {
      backgroundImage = FileImage(_profileImageFile!);
    } else if (_networkProfileImageName != null &&
        _networkProfileImageName!.isNotEmpty) {
      backgroundImage =
          NetworkImage(baseProfileImageUrl + _networkProfileImageName!);
    }

    return Center(
      child: Stack(
        children: [
          CircleAvatar(
            radius: 60,
            backgroundColor: ColorName.blurWhiteColor.withValues(alpha: 0.3),
            backgroundImage: backgroundImage,
            child: (backgroundImage == null)
                ? const Icon(Icons.person,
                    size: 60, color: ColorName.primaryColor)
                : null,
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: InkWell(
              onTap: _pickProfileImage,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: ColorName.primaryColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.edit, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData prefixIcon, {
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: TextFieldWidget(
        controller: controller,
        hintText: label,
        prefix: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 15.0),
          child: Icon(prefixIcon, size: 20, color: ColorName.primaryColor),
        ),
        keyboardType: keyboardType,
        validator: (value) {
          if (validator != null) {
            final customValidationResult = validator(value);
            if (customValidationResult != null) {
              return customValidationResult;
            }
          }

          if (value == null || value.isEmpty) {
            return 'Please enter $label';
          }

          if (keyboardType == TextInputType.emailAddress) {
            final emailRegExp = RegExp(
                r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
            if (!emailRegExp.hasMatch(value)) {
              return 'Please enter a valid email format';
            }

            final allowedDomains = [
              "@gmail.com",
              "@yahoo.com",
              "@hotmail.com",
              "@outlook.com",
            ];

            bool hasAllowedDomain = false;
            for (String domain in allowedDomains) {
              if (value.toLowerCase().endsWith(domain)) {
                hasAllowedDomain = true;
                break;
              }
            }

            if (!hasAllowedDomain) {
              return 'Email must be from Gmail, Yahoo, Hotmail, or Outlook.';
            }
          }

          return null;
        },
      ),
    );
  }

  Widget _buildNumericInputWithInternalVerticalControls({
    required TextEditingController controller,
    required String label,
    required IconData iconData,
    required double increment,
    bool isDouble = false,
    double minValue = 0,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 0),
        decoration: BoxDecoration(
          color: ColorName.blurWhiteColor.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
              color: ColorName.blurWhiteColor.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 12.0, right: 8.0),
              child: Icon(iconData, size: 20, color: ColorName.primaryColor),
            ),
            Expanded(
              child: TextFieldWidget(
                controller: controller,
                hintText: label,
                keyboardType: TextInputType.numberWithOptions(
                    decimal: isDouble, signed: false),
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Please enter $label';
                  if ((isDouble
                          ? double.tryParse(value)
                          : int.tryParse(value)) ==
                      null) return 'Please enter a valid number';
                  return null;
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => _updateNumericField(controller, increment,
                        isDouble: isDouble, minValue: minValue),
                    child: Icon(Icons.arrow_drop_up,
                        color: ColorName.primaryColor.withValues(alpha: 0.9),
                        size: 26),
                  ),
                  InkWell(
                    onTap: () => _updateNumericField(controller, -increment,
                        isDouble: isDouble, minValue: minValue),
                    child: Icon(Icons.arrow_drop_down,
                        color: ColorName.primaryColor.withValues(alpha: 0.7),
                        size: 26),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBirthdayPicker(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: InkWell(
        onTap: () => _selectBirthday(context),
        child: InputDecorator(
          decoration: InputDecoration(
            prefixIcon: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.0),
              child: Icon(Icons.calendar_today_outlined,
                  size: 20, color: ColorName.primaryColor),
            ),
            filled: true,
            fillColor: ColorName.blurWhiteColor.withValues(alpha: 0.05),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide(
                  color: ColorName.blurWhiteColor.withValues(alpha: 0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide(
                  color: ColorName.blurWhiteColor.withValues(alpha: 0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide:
                  const BorderSide(color: ColorName.primaryColor, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide(color: Colors.red.shade700, width: 1.5),
            ),
          ),
          child: TextWidget(
            text: _selectedBirthday == null
                ? 'Select Birthday'
                : _displayDateFormatter.format(_selectedBirthday!),
            color: _selectedBirthday == null
                ? Colors.white70.withValues(alpha: 0.7)
                : Colors.white,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: DropdownButtonFormField<String>(
        initialValue: _selectedGender,
        hint: const TextWidget(text: 'Select Gender', color: Colors.white70),
        dropdownColor: ColorName.darkColor,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          prefixIcon: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0),
            child: Icon(Icons.wc_outlined,
                size: 20, color: ColorName.primaryColor),
          ),
          filled: true,
          fillColor: ColorName.blurWhiteColor.withValues(alpha: 0.05),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(
                color: ColorName.blurWhiteColor.withValues(alpha: 0.2)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide(
                color: ColorName.blurWhiteColor.withValues(alpha: 0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide:
                const BorderSide(color: ColorName.primaryColor, width: 1.5),
          ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
        ),
        items: ['M', 'F', 'O'].map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: TextWidget(
              text: value == 'M' ? 'Male' : (value == 'F' ? 'Female' : 'Other'),
              color: Colors.white,
            ),
          );
        }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            _selectedGender = newValue;
          });
        },
        validator: (value) => value == null ? 'Please select a gender' : null,
      ),
    );
  }
}
