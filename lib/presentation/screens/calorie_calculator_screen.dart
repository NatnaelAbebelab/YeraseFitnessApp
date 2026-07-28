import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yerase/bloc/calorie_calculator/calorie_calculator_bloc.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/button_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:go_router/go_router.dart';
import 'calorie_result_screen.dart';

class CalorieCalculatorScreen extends StatelessWidget {
  const CalorieCalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const TextWidget(
            text: 'Calorie Calculator', color: Colors.white, fontSize: 20),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          const BackgroundImageWidget(),
          BlocConsumer<CalorieCalculatorBloc, CalorieCalculatorState>(
            listener: (context, state) {
              if (state is CalorieCalculatorError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is CalorieCalculatorLoading) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: ColorName.primaryColor));
              }
              if (state is CalorieCalculatorLoaded) {
                return CalorieResultScreen(
                  result: state.result,
                  onReset: () {
                    context
                        .read<CalorieCalculatorBloc>()
                        .add(ResetCalorieCalculator());
                  },
                );
              }
              return const _CalorieInputForm();
            },
          ),
        ],
      ),
    );
  }
}

class _CalorieInputForm extends StatefulWidget {
  const _CalorieInputForm();

  @override
  State<_CalorieInputForm> createState() => _CalorieInputFormState();
}

class _CalorieInputFormState extends State<_CalorieInputForm> {
  final _formKey = GlobalKey<FormState>();
  String _gender = 'male';
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _ageController = TextEditingController();

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _calculate() {
    if (_formKey.currentState!.validate()) {
      context.read<CalorieCalculatorBloc>().add(
            CalculateCalorie(
              weight: double.parse(_weightController.text),
              height: double.parse(_heightController.text),
              age: int.parse(_ageController.text),
              gender: _gender,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TextWidget(
                  text: "Tell us about yourself",
                  fontSize: 28,
                  weight: FontWeight.bold,
                  color: Colors.white),
              const SizedBox(height: 8),
              const TextWidget(
                  text: "To calculate your daily calorie needs.",
                  color: Colors.white70,
                  fontSize: 16),
              const SizedBox(height: 30),
              _buildGenderSelector(),
              const SizedBox(height: 20),
              _buildTextFormField(
                controller: _weightController,
                label: 'Weight (kg)',
                incrementValue: 0.5,
              ),
              const SizedBox(height: 20),
              _buildTextFormField(
                controller: _heightController,
                label: 'Height (cm)',
                incrementValue: 1.0,
              ),
              const SizedBox(height: 20),
              _buildTextFormField(
                controller: _ageController,
                label: 'Age',
                isIntegerOnly: true,
                incrementValue: 1,
              ),
              const SizedBox(height: 40),
              ButtonWidget(
                onPressed: _calculate,
                child: const TextWidget(
                    text: 'Calculate My Calories', fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderSelector() {
    return Row(
      children: [
        Expanded(
          child: _genderOption(
            label: 'Male',
            icon: Icons.male,
            isSelected: _gender == 'male',
            onTap: () => setState(() => _gender = 'male'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _genderOption(
            label: 'Female',
            icon: Icons.female,
            isSelected: _gender == 'female',
            onTap: () => setState(() => _gender = 'female'),
          ),
        ),
      ],
    );
  }

  Widget _genderOption({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? ColorName.primaryColor
              : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? ColorName.primaryColor : Colors.white24,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                size: 36,
                color: isSelected ? ColorName.darkColor : Colors.white),
            const SizedBox(height: 8),
            TextWidget(
                text: label,
                weight: FontWeight.w600,
                color: isSelected ? ColorName.darkColor : Colors.white),
          ],
        ),
      ),
    );
  }

  TextFormField _buildTextFormField({
    required TextEditingController controller,
    required String label,
    bool isIntegerOnly = false,
    double incrementValue = 1.0,
  }) {
    void adjustValue(bool increment) {
      double currentValue = double.tryParse(controller.text) ?? 0;
      double newValue = increment
          ? currentValue + incrementValue
          : currentValue - incrementValue;

      if (newValue < 0) newValue = 0;

      if (isIntegerOnly) {
        controller.text = newValue.round().toString();
      } else {
        controller.text = newValue
            .toStringAsFixed(newValue.truncateToDouble() == newValue ? 0 : 1);
      }
      _formKey.currentState?.validate();
    }

    return TextFormField(
      controller: controller,
      textAlign: TextAlign.center,
      keyboardType: isIntegerOnly
          ? TextInputType.number
          : const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(
          color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
            color: Colors.white70, fontWeight: FontWeight.normal),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.1),
        prefixIcon: IconButton(
          icon: const Icon(Icons.remove, color: Colors.white70),
          onPressed: () => adjustValue(false),
        ),
        suffixIcon: IconButton(
          icon: const Icon(Icons.add, color: Colors.white70),
          onPressed: () => adjustValue(true),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ColorName.primaryColor, width: 2),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'This field cannot be empty';
        }
        if (isIntegerOnly) {
          if (int.tryParse(value) == null) {
            return 'Please enter a valid whole number';
          }
        } else {
          if (double.tryParse(value) == null) {
            return 'Please enter a valid number';
          }
        }
        return null;
      },
    );
  }
}
