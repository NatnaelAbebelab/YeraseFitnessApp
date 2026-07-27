import 'package:flutter/material.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import '../screens/shop_items_list_screen.dart' show ShopFilterOptions;

String capitalizeWords(String input) {
  if (input.isEmpty) return input;
  return input.split(' ').map((word) {
    if (word.isEmpty) return '';
    return word[0].toUpperCase() + word.substring(1).toLowerCase();
  }).join(' ');
}

class ShopFilterModal extends StatefulWidget {
  final ShopFilterOptions currentFilters;
  final List<String> availableShopCategories;
  final Function(ShopFilterOptions) onApplyFilters;
  final double maxPriceLimit;

  const ShopFilterModal({
    super.key,
    required this.currentFilters,
    required this.availableShopCategories,
    required this.onApplyFilters,
    this.maxPriceLimit = 50000.0,
  });

  @override
  State<ShopFilterModal> createState() => _ShopFilterModalState();
}

class _ShopFilterModalState extends State<ShopFilterModal> {
  late ShopFilterOptions _tempShopFilters;
  final double _minPrice = 0;

  @override
  void initState() {
    super.initState();
    _tempShopFilters = widget.currentFilters.copyWith();

    if (_tempShopFilters.selectedPriceRange == null) {
      _tempShopFilters = _tempShopFilters.copyWith(
        selectedPriceRange: RangeValues(_minPrice, widget.maxPriceLimit),
      );
    }
    _tempShopFilters = _tempShopFilters.copyWith(
      selectedPriceRange: RangeValues(
        (_tempShopFilters.selectedPriceRange?.start ?? _minPrice)
            .clamp(_minPrice, widget.maxPriceLimit),
        (_tempShopFilters.selectedPriceRange?.end ?? widget.maxPriceLimit)
            .clamp(_minPrice, widget.maxPriceLimit),
      ),
    );
    if (_tempShopFilters.selectedPriceRange!.start >
        _tempShopFilters.selectedPriceRange!.end) {
      _tempShopFilters = _tempShopFilters.copyWith(
          selectedPriceRange: RangeValues(
        _tempShopFilters.selectedPriceRange!.end,
        _tempShopFilters.selectedPriceRange!.end,
      ));
    }
  }

  String _formatPriceLabel(double value) {
    return '\$${value.toInt()}';
  }

  @override
  Widget build(BuildContext context) {
    final Color onDarkColor = Colors.white;
    final Color onDarkMutedColor = Colors.white70;

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.85,
      expand: false,
      builder: (_, controller) {
        return Container(
          decoration: BoxDecoration(
              color: ColorName.darkColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(24),
                topRight: Radius.circular(24),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 10,
                  spreadRadius: 2,
                )
              ]),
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
                  text: 'Filter Products',
                  fontSize: 22,
                  weight: FontWeight.bold,
                  color: onDarkColor,
                ),
              ),
              Expanded(
                child: ListView(
                  controller: controller,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  children: [
                    if (widget.availableShopCategories.isNotEmpty) ...[
                      _buildFilterSectionTitle('Category', onDarkMutedColor),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children:
                            widget.availableShopCategories.map((categoryName) {
                          final bool isSelected =
                              _tempShopFilters.selectedCategoryName ==
                                  categoryName;
                          return ChoiceChip(
                            label: Text(capitalizeWords(categoryName)),
                            selected: isSelected,
                            onSelected: (selected) {
                              setState(() {
                                _tempShopFilters = _tempShopFilters.copyWith(
                                  selectedCategoryName:
                                      selected ? categoryName : null,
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
                                  : FontWeight.normal,
                            ),
                            checkmarkColor: ColorName.darkColor,
                            shape: StadiumBorder(
                              side: BorderSide(
                                color: isSelected
                                    ? ColorName.primaryColor
                                    : Colors.grey.shade700,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                    ],
                    _buildFilterSectionTitle('Price Range', onDarkMutedColor),
                    RangeSlider(
                      values: _tempShopFilters.selectedPriceRange ??
                          RangeValues(_minPrice, widget.maxPriceLimit),
                      min: _minPrice,
                      max: widget.maxPriceLimit,
                      divisions: (widget.maxPriceLimit - _minPrice) ~/
                          (widget.maxPriceLimit > 500 ? 50 : 10),
                      labels: RangeLabels(
                        _formatPriceLabel(
                            _tempShopFilters.selectedPriceRange?.start ??
                                _minPrice),
                        _formatPriceLabel(
                            _tempShopFilters.selectedPriceRange?.end ??
                                widget.maxPriceLimit),
                      ),
                      onChanged: (RangeValues values) {
                        setState(() {
                          final newStart = values.start > values.end
                              ? values.end
                              : values.start;
                          final newEnd = values.end;
                          _tempShopFilters = _tempShopFilters.copyWith(
                              selectedPriceRange:
                                  RangeValues(newStart, newEnd));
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
                            _formatPriceLabel(
                                _tempShopFilters.selectedPriceRange?.start ??
                                    _minPrice),
                            style: TextStyle(
                                color: onDarkMutedColor, fontSize: 12)),
                        Text(
                            _formatPriceLabel(
                                _tempShopFilters.selectedPriceRange?.end ??
                                    widget.maxPriceLimit),
                            style: TextStyle(
                                color: onDarkMutedColor, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 20.0),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _tempShopFilters = ShopFilterOptions(
                              selectedPriceRange:
                                  RangeValues(_minPrice, widget.maxPriceLimit),
                            );
                          });
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(
                              color: onDarkMutedColor.withValues(alpha: 0.5)),
                          foregroundColor: onDarkMutedColor,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Reset',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          widget.onApplyFilters(_tempShopFilters);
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
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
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
