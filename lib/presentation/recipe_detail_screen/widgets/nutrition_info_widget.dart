import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class NutritionInfoWidget extends StatelessWidget {
  final Map<String, dynamic> nutritionData;

  const NutritionInfoWidget({
    Key? key,
    required this.nutritionData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Nutritional Information",
            style: AppTheme.lightTheme.textTheme.titleLarge,
          ),
          SizedBox(height: 2.h),
          Container(
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              children: [
                // Calories - Main highlight
                Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primaryContainer
                        .withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Calories",
                        style:
                            AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "${nutritionData["calories"] ?? "320"} kcal",
                        style:
                            AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 2.h),

                // Macronutrients
                Row(
                  children: [
                    Expanded(
                      child: _buildNutrientCard(
                        "Protein",
                        "${nutritionData["protein"] ?? "25"}g",
                        AppTheme.lightTheme.colorScheme.secondary,
                        'fitness_center',
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: _buildNutrientCard(
                        "Carbs",
                        "${nutritionData["carbs"] ?? "45"}g",
                        AppTheme.lightTheme.colorScheme.tertiary,
                        'grain',
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: _buildNutrientCard(
                        "Fat",
                        "${nutritionData["fat"] ?? "12"}g",
                        Colors.orange,
                        'opacity',
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),

                // Additional nutrients
                _buildNutrientRow("Fiber", "${nutritionData["fiber"] ?? "8"}g"),
                _buildNutrientRow("Sugar", "${nutritionData["sugar"] ?? "6"}g"),
                _buildNutrientRow(
                    "Sodium", "${nutritionData["sodium"] ?? "450"}mg"),
                _buildNutrientRow(
                    "Cholesterol", "${nutritionData["cholesterol"] ?? "35"}mg"),

                SizedBox(height: 2.h),

                // Vitamins & Minerals
                ExpansionTile(
                  title: Text(
                    "Vitamins & Minerals",
                    style: AppTheme.lightTheme.textTheme.titleMedium,
                  ),
                  leading: CustomIconWidget(
                    iconName: 'local_pharmacy',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 20,
                  ),
                  children: [
                    _buildNutrientRow(
                        "Vitamin C", "${nutritionData["vitaminC"] ?? "15"}mg"),
                    _buildNutrientRow(
                        "Iron", "${nutritionData["iron"] ?? "3"}mg"),
                    _buildNutrientRow(
                        "Calcium", "${nutritionData["calcium"] ?? "120"}mg"),
                    _buildNutrientRow("Potassium",
                        "${nutritionData["potassium"] ?? "380"}mg"),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 2.h),

          // Health indicators
          Wrap(
            spacing: 2.w,
            runSpacing: 1.h,
            children: [
              if ((nutritionData["isLowCalorie"] as bool?) == true)
                _buildHealthTag("Low Calorie", Colors.green),
              if ((nutritionData["isHighProtein"] as bool?) == true)
                _buildHealthTag("High Protein", Colors.blue),
              if ((nutritionData["isLowSodium"] as bool?) == true)
                _buildHealthTag("Low Sodium", Colors.orange),
              if ((nutritionData["isGlutenFree"] as bool?) == true)
                _buildHealthTag("Gluten Free", Colors.purple),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientCard(
      String label, String value, Color color, String iconName) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: color,
            size: 20,
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.bodyMedium,
          ),
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHealthTag(String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        label,
        style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
