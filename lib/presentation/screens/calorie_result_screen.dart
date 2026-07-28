import 'package:flutter/material.dart';
import 'package:yerase/data/calorie_calculator_result_model.dart';
import 'package:yerase/gen/colors.gen.dart';
import 'package:yerase/presentation/modals/shop_filter_modal.dart';
import 'package:yerase/presentation/widgets/background_image_widget.dart';
import 'package:yerase/presentation/widgets/text_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:yerase/core/constants/url_constants.dart';
import 'package:yerase/utils/string_utils.dart' hide capitalizeWords;

class CalorieResultScreen extends StatelessWidget {
  final CalorieCalculatorResult result;
  final VoidCallback onReset;

  const CalorieResultScreen({
    super.key,
    required this.result,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final isUnderweight = result.bodyState.toLowerCase() == 'underweight';
    final slightPlanTitle = isUnderweight ? 'Slight Gain' : 'Slight Loss';
    final extremePlanTitle = isUnderweight ? 'Weight Gain' : 'Extreme Loss';

    final List<({String title, CaloriePlan plan})> plans = [
      (title: 'Maintain', plan: result.maintainWeight),
      if (result.slight != null) (title: slightPlanTitle, plan: result.slight!),
      if (result.extreme != null)
        (title: extremePlanTitle, plan: result.extreme!),
    ];

    return DefaultTabController(
      length: plans.length,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            const BackgroundImageWidget(),
            Column(
              children: [
                _buildHeader(context),
                _buildTabBar(context, plans.map((p) => p.title).toList()),
                Expanded(
                  child: TabBarView(
                    children: plans
                        .map((p) => _buildPlanDetailsView(context, p.plan))
                        .toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.refresh, color: ColorName.darkColor),
                    label: const TextWidget(
                      text: 'Calculate Again',
                      color: ColorName.darkColor,
                      weight: FontWeight.bold,
                    ),
                    onPressed: onReset,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorName.primaryColor,
                      foregroundColor: ColorName.darkColor,
                      padding: const EdgeInsets.symmetric(
                          vertical: 12, horizontal: 32),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 3,
                    ),
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final Color statusColor = _getStatusColor(result.bodyState);

    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 10,
        left: 24,
        right: 24,
        bottom: 20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          TextWidget(
            text: 'Your Results',
            fontSize: 28,
            weight: FontWeight.bold,
            color: Colors.white,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBmiIndicator(context),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor, width: 1.5),
                ),
                child: TextWidget(
                  text: result.bodyState,
                  fontSize: 18,
                  weight: FontWeight.w600,
                  color: statusColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBmiIndicator(BuildContext context) {
    return Column(
      children: [
        TextWidget(
          text: result.bmi.toStringAsFixed(1),
          fontSize: 40,
          weight: FontWeight.bold,
          color: ColorName.primaryColor,
        ),
        const TextWidget(text: 'Your BMI', fontSize: 14, color: Colors.white70),
      ],
    );
  }

  Widget _buildTabBar(BuildContext context, List<String> titles) {
    return TabBar(
      isScrollable: true,
      tabs: titles.map((title) => Tab(text: title)).toList(),
      tabAlignment: TabAlignment.start,
      indicatorColor: ColorName.primaryColor,
      dividerColor: Colors.transparent,
      splashFactory: NoSplash.splashFactory,
      labelColor: ColorName.primaryColor,
      unselectedLabelColor: Colors.white60,
      indicatorWeight: 3.0,
      labelStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildPlanDetailsView(BuildContext context, CaloriePlan plan) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 100.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCalorieAndMacrosCard(context, plan),
          const SizedBox(height: 24),
          const TextWidget(
            text: 'Suggested Meals',
            fontSize: 20,
            weight: FontWeight.bold,
            color: Colors.white,
          ),
          const SizedBox(height: 5),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: plan.meals.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return _buildMealCard(context, plan.meals[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCalorieAndMacrosCard(BuildContext context, CaloriePlan plan) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          TextWidget(
            text: '${plan.calorie}',
            fontSize: 42,
            weight: FontWeight.bold,
            color: ColorName.primaryColor,
          ),
          const TextWidget(text: 'Calories/day', color: Colors.white70),
          const SizedBox(height: 20),
          Divider(color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _macroPill(
                  'Protein', plan.macros.proteinG, 'g', Colors.green.shade300),
              _macroPill(
                  'Carbs', plan.macros.carbsG, 'g', Colors.orange.shade300),
              _macroPill('Fats', plan.macros.fatsG, 'g', Colors.red.shade300),
            ],
          ),
        ],
      ),
    );
  }

  Widget _macroPill(String name, double value, String unit, Color color) {
    return Column(
      children: [
        TextWidget(
            text: name,
            fontSize: 13,
            color: Colors.white.withValues(alpha: 0.8)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color, width: 1),
          ),
          child: TextWidget(
            text: '${value.toStringAsFixed(0)}$unit',
            color: color,
            weight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  Widget _buildMealCard(BuildContext context, Meal meal) {
    final imageUrl = '$mealImageUrl${meal.image}';

    return Container(
      decoration: BoxDecoration(
        color: ColorName.darkColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
            ),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              width: 120,
              height: 120,
              fit: BoxFit.cover,
              placeholder: (context, url) =>
                  Container(color: Colors.grey.shade800),
              errorWidget: (context, url, error) =>
                  const Icon(Icons.fastfood, color: Colors.white30, size: 40),
            ),
          ),
          Expanded(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextWidget(
                    text: capitalizeWords(meal.name),
                    fontSize: 16,
                    weight: FontWeight.w600,
                    color: Colors.white,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  TextWidget(
                    text:
                        '${meal.calorie} kcal • ${meal.category.capitalizeFirstLetter()}',
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _macroInfo('P', meal.protein, Colors.green.shade300),
                      _macroInfo('C', meal.carbs, Colors.orange.shade300),
                      _macroInfo('F', meal.fats, Colors.red.shade300),
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _macroInfo(String label, double value, Color color) {
    return Text.rich(
      TextSpan(
        text: '$label: ',
        style:
            TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12),
        children: [
          TextSpan(
            text: '${value.toStringAsFixed(0)}g',
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String bodyState) {
    switch (bodyState.toLowerCase()) {
      case 'underweight':
        return Colors.blue.shade300;
      case 'overweight':
        return Colors.red.shade300;
      case 'normal':
        return Colors.green.shade300;
      default:
        return Colors.orange.shade300;
    }
  }
}
