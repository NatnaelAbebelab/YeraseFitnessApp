import 'package:flutter/material.dart';
import 'package:yerase/presentation/screens/course_list_screen.dart'
    show FilterOptions;
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/utils/string_utils.dart';

class FilterModal extends StatefulWidget {
  final FilterOptions currentFilters;
  final List<String> dummyCategories;
  final List<String> dummyLanguages;
  final Function(FilterOptions) onApplyFilters;

  const FilterModal({
    super.key,
    required this.currentFilters,
    required this.dummyCategories,
    required this.dummyLanguages,
    required this.onApplyFilters,
  });

  @override
  State<FilterModal> createState() => _FilterModalState();
}

class _FilterModalState extends State<FilterModal> {
  late FilterOptions _tempFilters;
  final double _minDuration = 0;
  final double _maxDuration = 300;

  @override
  void initState() {
    super.initState();
    _tempFilters = widget.currentFilters.copyWith();
    _tempFilters.selectedDurationRange ??=
        RangeValues(_minDuration, _maxDuration);
  }

  String _formatDurationLabel(double value) {
    final hours = value ~/ 60;
    final minutes = value % 60;
    if (hours > 0) {
      return "${hours.toInt()}h ${minutes.toInt()}m";
    }
    return "${minutes.toInt()}m";
  }

  @override
  Widget build(BuildContext context) {
    final Color onDarkColor = Colors.white;
    final Color onDarkMutedColor = Colors.white70;

    return DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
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
                    text: 'Filters',
                    fontSize: 22,
                    weight: FontWeight.bold,
                    color: onDarkColor,
                  ),
                ),
                Expanded(
                  child: ListView(
                    controller: controller,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 16),
                    children: [
                      _buildFilterSectionTitle('Category', onDarkMutedColor),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children: widget.dummyCategories.map((category) {
                          final bool isSelected =
                              _tempFilters.selectedCategory == category;
                          return ChoiceChip(
                            label: Text(capitalizeWords(category)),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _tempFilters = _tempFilters.copyWith(
                                  selectedCategory: selected ? category : null,
                                  clearCategory: !selected && isSelected,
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
                      _buildFilterSectionTitle('Duration', onDarkMutedColor),
                      RangeSlider(
                        values: _tempFilters.selectedDurationRange ??
                            RangeValues(_minDuration, _maxDuration),
                        min: _minDuration,
                        max: _maxDuration,
                        divisions: (_maxDuration - _minDuration) ~/ 15,
                        labels: RangeLabels(
                          _formatDurationLabel(
                              _tempFilters.selectedDurationRange?.start ??
                                  _minDuration),
                          _formatDurationLabel(
                              _tempFilters.selectedDurationRange?.end ??
                                  _maxDuration),
                        ),
                        onChanged: (RangeValues values) {
                          setState(() {
                            _tempFilters = _tempFilters.copyWith(
                                selectedDurationRange: values);
                          });
                        },
                        activeColor: ColorName.primaryColor,
                        inactiveColor:
                            ColorName.primaryColor.withValues(alpha: 0.3),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              _formatDurationLabel(
                                  _tempFilters.selectedDurationRange?.start ??
                                      _minDuration),
                              style: TextStyle(
                                  color: onDarkMutedColor, fontSize: 12)),
                          Text(
                              _formatDurationLabel(
                                  _tempFilters.selectedDurationRange?.end ??
                                      _maxDuration),
                              style: TextStyle(
                                  color: onDarkMutedColor, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildFilterSectionTitle(
                          'Certification', onDarkMutedColor),
                      SwitchListTile(
                        title: TextWidget(
                            text: 'Offers Certification',
                            color: onDarkColor,
                            fontSize: 16),
                        value: _tempFilters.wantsCertification ?? false,
                        onChanged: (bool value) {
                          setState(() {
                            _tempFilters = _tempFilters.copyWith(
                                wantsCertification: value);
                          });
                        },
                        activeThumbColor: ColorName.primaryColor,
                        inactiveTrackColor: Colors.grey.shade700,
                        tileColor: Colors.transparent,
                        contentPadding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 24),
                      _buildFilterSectionTitle('Language', onDarkMutedColor),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children: widget.dummyLanguages.map((language) {
                          final bool isSelected =
                              _tempFilters.selectedLanguage == language;
                          return ChoiceChip(
                            label: Text(language),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _tempFilters = _tempFilters.copyWith(
                                  selectedLanguage: selected ? language : null,
                                  clearLanguage: !selected && isSelected,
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
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _tempFilters = FilterOptions();
                              _tempFilters.selectedDurationRange ??=
                                  RangeValues(_minDuration, _maxDuration);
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
                            widget.onApplyFilters(_tempFilters);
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
        });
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
