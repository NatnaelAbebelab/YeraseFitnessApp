import 'package:flutter/material.dart';
import 'package:yerase/presentation/screens/meal_plan_list_screen.dart'
    show MealPlanFilterOptions;
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/utils/string_utils.dart';

class MealPlanFilterModal extends StatefulWidget {
  final MealPlanFilterOptions currentFilters;
  final List<String> availableCourseNames;
  final Function(MealPlanFilterOptions) onApplyFilters;

  final double minPossibleRecipes;
  final double maxPossibleRecipes;

  const MealPlanFilterModal({
    super.key,
    required this.currentFilters,
    required this.availableCourseNames,
    required this.onApplyFilters,
    this.minPossibleRecipes = 0,
    this.maxPossibleRecipes = 50,
  });

  @override
  State<MealPlanFilterModal> createState() => _MealPlanFilterModalState();
}

class _MealPlanFilterModalState extends State<MealPlanFilterModal> {
  late MealPlanFilterOptions _tempFilters;

  @override
  void initState() {
    super.initState();
    _tempFilters = widget.currentFilters.copyWith();
    _tempFilters.recipeCountRange ??= RangeValues(
      widget.minPossibleRecipes,
      widget.maxPossibleRecipes,
    );
  }

  String _formatRecipeCountLabel(double value) {
    return "${value.toInt()} recipes";
  }

  @override
  Widget build(BuildContext context) {
    final Color onDarkColor = Colors.white;
    final Color onDarkMutedColor = Colors.white70;
    double safeMinPossible = widget.minPossibleRecipes;
    double safeMaxPossible = widget.maxPossibleRecipes;

    if (safeMinPossible > safeMaxPossible) {
      final temp = safeMinPossible;
      safeMinPossible = safeMaxPossible;
      safeMaxPossible = temp;
    }

    if (safeMinPossible == safeMaxPossible) {
      if (safeMaxPossible < 200) {
        safeMaxPossible = safeMinPossible + 1;
      } else {
        safeMinPossible = safeMaxPossible - 1;
      }
    }

    if (safeMinPossible < 0) safeMinPossible = 0;
    if (safeMaxPossible <= safeMinPossible) {
      safeMaxPossible = safeMinPossible + 1;
    }

    final int divisions =
        ((safeMaxPossible - safeMinPossible).abs().toInt()).clamp(1, 200);

    final currentRecipeStart =
        (_tempFilters.recipeCountRange?.start ?? safeMinPossible)
            .clamp(safeMinPossible, safeMaxPossible);
    final currentRecipeEnd =
        (_tempFilters.recipeCountRange?.end ?? safeMaxPossible)
            .clamp(safeMinPossible, safeMaxPossible);

    final validatedRecipeStart = currentRecipeStart <= currentRecipeEnd
        ? currentRecipeStart
        : currentRecipeEnd;
    final validatedRecipeEnd = currentRecipeEnd >= validatedRecipeStart
        ? currentRecipeEnd
        : validatedRecipeStart;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.8,
      expand: false,
      builder: (_, controller) {
        return Container(
          decoration: BoxDecoration(
            color: ColorName.darkColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey[700],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: TextWidget(
                  text: 'Filter Meal Plans',
                  fontSize: 22,
                  weight: FontWeight.bold,
                  color: onDarkColor,
                ),
              ),
              Expanded(
                child: ListView(
                  controller: controller,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  children: [
                    _buildFilterSectionTitle('Course', onDarkMutedColor),
                    if (widget.availableCourseNames.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: TextWidget(
                          text: "No categories available to filter by.",
                          color: onDarkMutedColor,
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children: widget.availableCourseNames.map((courseName) {
                          final bool isSelected =
                              _tempFilters.selectedCourseName == courseName;
                          return ChoiceChip(
                            label: Text(capitalizeWords(courseName)),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _tempFilters = _tempFilters.copyWith(
                                  selectedCourseName:
                                      selected ? courseName : null,
                                  clearCourseName: !selected && isSelected,
                                );
                              });
                            },
                            backgroundColor: Colors.grey.shade800,
                            selectedColor: ColorName.primaryColor,
                            labelStyle: TextStyle(
                                color: isSelected
                                    ? ColorName.darkColor
                                    : onDarkMutedColor,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal),
                            checkmarkColor: ColorName.darkColor,
                            shape: StadiumBorder(
                                side: BorderSide(
                                    color: isSelected
                                        ? ColorName.primaryColor
                                        : Colors.grey.shade700)),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 24),
                    _buildFilterSectionTitle(
                        'Number of Recipes', onDarkMutedColor),
                    RangeSlider(
                      values:
                          RangeValues(validatedRecipeStart, validatedRecipeEnd),
                      min: safeMinPossible,
                      max: safeMaxPossible,
                      divisions: divisions,
                      labels: RangeLabels(
                        _formatRecipeCountLabel(validatedRecipeStart),
                        _formatRecipeCountLabel(validatedRecipeEnd),
                      ),
                      onChanged: (RangeValues values) {
                        setState(() {
                          _tempFilters = _tempFilters.copyWith(
                              recipeCountRange: RangeValues(
                            values.start
                                .clamp(safeMinPossible, safeMaxPossible),
                            values.end.clamp(safeMinPossible, safeMaxPossible),
                          ));
                        });
                      },
                      activeColor: ColorName.primaryColor,
                      inactiveColor:
                          ColorName.primaryColor.withValues(alpha: 0.3),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_formatRecipeCountLabel(validatedRecipeStart),
                            style: TextStyle(
                                color: onDarkMutedColor, fontSize: 12)),
                        Text(_formatRecipeCountLabel(validatedRecipeEnd),
                            style: TextStyle(
                                color: onDarkMutedColor, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 20.0),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _tempFilters = MealPlanFilterOptions(
                              recipeCountRange: RangeValues(
                                  widget.minPossibleRecipes,
                                  widget.maxPossibleRecipes),
                            );
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(
                              color: Colors.white70.withValues(alpha: 0.5)),
                          foregroundColor: onDarkMutedColor,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Reset',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          bool noRecipeRangeFilter =
                              _tempFilters.recipeCountRange?.start ==
                                      widget.minPossibleRecipes &&
                                  _tempFilters.recipeCountRange?.end ==
                                      widget.maxPossibleRecipes;

                          if (noRecipeRangeFilter) {
                            widget.onApplyFilters(_tempFilters.copyWith(
                                clearRecipeCountRange: true));
                          } else {
                            widget.onApplyFilters(_tempFilters);
                          }
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorName.primaryColor,
                          foregroundColor: ColorName.darkColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Apply Filters',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterSectionTitle(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 8.0),
      child: TextWidget(
        text: title,
        fontSize: 16,
        weight: FontWeight.w600,
        color: textColor,
      ),
    );
  }
}
