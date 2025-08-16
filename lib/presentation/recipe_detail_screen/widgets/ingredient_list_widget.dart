import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class IngredientListWidget extends StatefulWidget {
  final List<Map<String, dynamic>> ingredients;
  final int servings;
  final Function(int) onServingsChanged;

  const IngredientListWidget({
    Key? key,
    required this.ingredients,
    required this.servings,
    required this.onServingsChanged,
  }) : super(key: key);

  @override
  State<IngredientListWidget> createState() => _IngredientListWidgetState();
}

class _IngredientListWidgetState extends State<IngredientListWidget> {
  List<bool> checkedItems = [];

  @override
  void initState() {
    super.initState();
    checkedItems = List.generate(widget.ingredients.length, (index) => false);
  }

  void _showSubstitutionSheet(
      BuildContext context, Map<String, dynamic> ingredient) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        final substitutions = (ingredient["substitutions"] as List?) ?? [];
        return Container(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Substitutions for ${ingredient["name"]}",
                style: AppTheme.lightTheme.textTheme.titleLarge,
              ),
              SizedBox(height: 2.h),
              ...substitutions.map((sub) => ListTile(
                    leading: CustomIconWidget(
                      iconName: 'swap_horiz',
                      color: AppTheme.lightTheme.colorScheme.primary,
                      size: 20,
                    ),
                    title: Text(
                      sub.toString(),
                      style: AppTheme.lightTheme.textTheme.bodyMedium,
                    ),
                    onTap: () => Navigator.pop(context),
                  )),
              if (substitutions.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  child: Text(
                    "No substitutions available for this ingredient.",
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Ingredients",
                style: AppTheme.lightTheme.textTheme.titleLarge,
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.outline,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (widget.servings > 1) {
                          widget.onServingsChanged(widget.servings - 1);
                        }
                      },
                      child: CustomIconWidget(
                        iconName: 'remove',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 16,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      "${widget.servings}",
                      style: AppTheme.lightTheme.textTheme.titleMedium,
                    ),
                    SizedBox(width: 2.w),
                    GestureDetector(
                      onTap: () {
                        if (widget.servings < 12) {
                          widget.onServingsChanged(widget.servings + 1);
                        }
                      },
                      child: CustomIconWidget(
                        iconName: 'add',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: widget.ingredients.length,
            separatorBuilder: (context, index) => SizedBox(height: 1.h),
            itemBuilder: (context, index) {
              final ingredient = widget.ingredients[index];
              final baseQuantity =
                  double.tryParse(ingredient["quantity"]?.toString() ?? "1") ??
                      1.0;
              final adjustedQuantity =
                  (baseQuantity * widget.servings / 4).toStringAsFixed(1);

              return GestureDetector(
                onLongPress: () => _showSubstitutionSheet(context, ingredient),
                child: Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: checkedItems[index]
                        ? AppTheme.lightTheme.colorScheme.primaryContainer
                            .withValues(alpha: 0.3)
                        : AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            checkedItems[index] = !checkedItems[index];
                          });
                        },
                        child: Container(
                          width: 6.w,
                          height: 6.w,
                          decoration: BoxDecoration(
                            color: checkedItems[index]
                                ? AppTheme.lightTheme.colorScheme.primary
                                : Colors.transparent,
                            border: Border.all(
                              color: checkedItems[index]
                                  ? AppTheme.lightTheme.colorScheme.primary
                                  : AppTheme.lightTheme.colorScheme.outline,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: checkedItems[index]
                              ? Center(
                                  child: CustomIconWidget(
                                    iconName: 'check',
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                )
                              : null,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${adjustedQuantity} ${ingredient["unit"] ?? ""} ${ingredient["name"] ?? ""}",
                              style: AppTheme.lightTheme.textTheme.bodyMedium
                                  ?.copyWith(
                                decoration: checkedItems[index]
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: checkedItems[index]
                                    ? AppTheme
                                        .lightTheme.colorScheme.onSurfaceVariant
                                    : AppTheme.lightTheme.colorScheme.onSurface,
                              ),
                            ),
                            if (ingredient["note"] != null)
                              Text(
                                ingredient["note"].toString(),
                                style: AppTheme.lightTheme.textTheme.bodySmall
                                    ?.copyWith(
                                  color: AppTheme
                                      .lightTheme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if ((ingredient["substitutions"] as List?)?.isNotEmpty ==
                          true)
                        CustomIconWidget(
                          iconName: 'more_vert',
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          size: 16,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
