import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CookingInstructionsWidget extends StatefulWidget {
  final List<Map<String, dynamic>> instructions;
  final bool isCookingMode;
  final Function(bool) onCookingModeChanged;

  const CookingInstructionsWidget({
    Key? key,
    required this.instructions,
    required this.isCookingMode,
    required this.onCookingModeChanged,
  }) : super(key: key);

  @override
  State<CookingInstructionsWidget> createState() =>
      _CookingInstructionsWidgetState();
}

class _CookingInstructionsWidgetState extends State<CookingInstructionsWidget> {
  int currentStep = 0;
  List<bool> completedSteps = [];

  @override
  void initState() {
    super.initState();
    completedSteps =
        List.generate(widget.instructions.length, (index) => false);
  }

  void _startTimer(int minutes) {
    // Timer functionality would be implemented here
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Timer started for $minutes minutes"),
        action: SnackBarAction(
          label: "Cancel",
          onPressed: () {},
        ),
      ),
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
                "Instructions",
                style: AppTheme.lightTheme.textTheme.titleLarge,
              ),
              if (!widget.isCookingMode)
                ElevatedButton.icon(
                  onPressed: () {
                    widget.onCookingModeChanged(true);
                    setState(() {
                      currentStep = 0;
                    });
                  },
                  icon: CustomIconWidget(
                    iconName: 'play_arrow',
                    color: Colors.white,
                    size: 16,
                  ),
                  label: Text("Start Cooking"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  ),
                ),
            ],
          ),
          SizedBox(height: 2.h),
          if (widget.isCookingMode) ...[
            // Cooking Mode View
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primaryContainer
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.primary
                      .withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Step ${currentStep + 1} of ${widget.instructions.length}",
                        style:
                            AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => widget.onCookingModeChanged(false),
                        child: CustomIconWidget(
                          iconName: 'close',
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    widget.instructions[currentStep]["instruction"] ?? "",
                    style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                      fontSize: 16.sp,
                      height: 1.5,
                    ),
                  ),
                  if (widget.instructions[currentStep]["timer"] != null) ...[
                    SizedBox(height: 2.h),
                    ElevatedButton.icon(
                      onPressed: () => _startTimer(
                        int.tryParse(widget.instructions[currentStep]["timer"]
                                .toString()) ??
                            5,
                      ),
                      icon: CustomIconWidget(
                        iconName: 'timer',
                        color: Colors.white,
                        size: 16,
                      ),
                      label: Text(
                          "Start ${widget.instructions[currentStep]["timer"]} min timer"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            AppTheme.lightTheme.colorScheme.secondary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                  SizedBox(height: 3.h),
                  Row(
                    children: [
                      if (currentStep > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                currentStep--;
                              });
                            },
                            child: Text("Previous"),
                          ),
                        ),
                      if (currentStep > 0) SizedBox(width: 2.w),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              completedSteps[currentStep] = true;
                              if (currentStep <
                                  widget.instructions.length - 1) {
                                currentStep++;
                              } else {
                                widget.onCookingModeChanged(false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text("Recipe completed! 🎉")),
                                );
                              }
                            });
                          },
                          child: Text(
                            currentStep < widget.instructions.length - 1
                                ? "Next Step"
                                : "Complete",
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ] else ...[
            // Normal View
            ListView.separated(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: widget.instructions.length,
              separatorBuilder: (context, index) => SizedBox(height: 2.h),
              itemBuilder: (context, index) {
                final instruction = widget.instructions[index];
                return Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: completedSteps[index]
                        ? AppTheme.lightTheme.colorScheme.primaryContainer
                            .withValues(alpha: 0.2)
                        : AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 8.w,
                        height: 8.w,
                        decoration: BoxDecoration(
                          color: completedSteps[index]
                              ? AppTheme.lightTheme.colorScheme.primary
                              : AppTheme.lightTheme.colorScheme.outline
                                  .withValues(alpha: 0.3),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: completedSteps[index]
                              ? CustomIconWidget(
                                  iconName: 'check',
                                  color: Colors.white,
                                  size: 16,
                                )
                              : Text(
                                  "${index + 1}",
                                  style: AppTheme
                                      .lightTheme.textTheme.bodyMedium
                                      ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme
                                        .lightTheme.colorScheme.onSurface,
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              instruction["instruction"] ?? "",
                              style: AppTheme.lightTheme.textTheme.bodyMedium
                                  ?.copyWith(
                                height: 1.4,
                                decoration: completedSteps[index]
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            if (instruction["timer"] != null) ...[
                              SizedBox(height: 1.h),
                              Row(
                                children: [
                                  CustomIconWidget(
                                    iconName: 'timer',
                                    color: AppTheme
                                        .lightTheme.colorScheme.secondary,
                                    size: 16,
                                  ),
                                  SizedBox(width: 1.w),
                                  Text(
                                    "${instruction["timer"]} minutes",
                                    style: AppTheme
                                        .lightTheme.textTheme.bodySmall
                                        ?.copyWith(
                                      color: AppTheme
                                          .lightTheme.colorScheme.secondary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            completedSteps[index] = !completedSteps[index];
                          });
                        },
                        child: Container(
                          padding: EdgeInsets.all(2.w),
                          child: CustomIconWidget(
                            iconName: completedSteps[index]
                                ? 'check_circle'
                                : 'radio_button_unchecked',
                            color: completedSteps[index]
                                ? AppTheme.lightTheme.colorScheme.primary
                                : AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
