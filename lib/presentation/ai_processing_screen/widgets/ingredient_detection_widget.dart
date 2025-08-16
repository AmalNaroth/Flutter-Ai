import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';

class IngredientDetectionWidget extends StatefulWidget {
  final String capturedImagePath;
  final List<Map<String, dynamic>> detectedIngredients;
  final bool isProcessing;

  const IngredientDetectionWidget({
    Key? key,
    required this.capturedImagePath,
    required this.detectedIngredients,
    required this.isProcessing,
  }) : super(key: key);

  @override
  State<IngredientDetectionWidget> createState() =>
      _IngredientDetectionWidgetState();
}

class _IngredientDetectionWidgetState extends State<IngredientDetectionWidget>
    with TickerProviderStateMixin {
  late AnimationController _scanController;
  late AnimationController _pulseController;
  late Animation<double> _scanAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _scanController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _scanAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scanController,
      curve: Curves.easeInOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    if (widget.isProcessing) {
      _scanController.repeat();
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(IngredientDetectionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isProcessing != oldWidget.isProcessing) {
      if (widget.isProcessing) {
        _scanController.repeat();
        _pulseController.repeat(reverse: true);
      } else {
        _scanController.stop();
        _pulseController.stop();
      }
    }
  }

  @override
  void dispose() {
    _scanController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 45.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            _buildBackgroundImage(),
            _buildProcessingOverlay(),
            if (widget.isProcessing) _buildScanningLines(),
            _buildDetectionBoxes(),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundImage() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: widget.capturedImagePath.isNotEmpty
          ? CustomImageWidget(
              imageUrl: widget.capturedImagePath,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
            )
          : Container(
              color: AppTheme.lightTheme.colorScheme.surface,
              child: Center(
                child: CustomIconWidget(
                  iconName: 'camera_alt',
                  color: AppTheme.lightTheme.colorScheme.onSurface
                      .withValues(alpha: 0.3),
                  size: 48,
                ),
              ),
            ),
    );
  }

  Widget _buildProcessingOverlay() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0.3),
            Colors.black.withValues(alpha: 0.1),
            Colors.black.withValues(alpha: 0.3),
          ],
        ),
      ),
    );
  }

  Widget _buildScanningLines() {
    return AnimatedBuilder(
      animation: _scanAnimation,
      builder: (context, child) {
        return Positioned(
          top: _scanAnimation.value * (45.h - 4),
          left: 0,
          right: 0,
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppTheme.lightTheme.colorScheme.primary
                      .withValues(alpha: 0.8),
                  AppTheme.lightTheme.colorScheme.primary,
                  AppTheme.lightTheme.colorScheme.primary
                      .withValues(alpha: 0.8),
                  Colors.transparent,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.lightTheme.colorScheme.primary
                      .withValues(alpha: 0.5),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetectionBoxes() {
    return Stack(
      children: widget.detectedIngredients.asMap().entries.map((entry) {
        final index = entry.key;
        final ingredient = entry.value;
        return _buildDetectionBox(ingredient, index);
      }).toList(),
    );
  }

  Widget _buildDetectionBox(Map<String, dynamic> ingredient, int index) {
    final double left = (ingredient['position']?['x'] as double? ?? 0.2) * 80.w;
    final double top = (ingredient['position']?['y'] as double? ?? 0.3) * 35.h;
    final double width =
        (ingredient['position']?['width'] as double? ?? 0.2) * 60.w;
    final double height =
        (ingredient['position']?['height'] as double? ?? 0.15) * 20.h;

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Positioned(
          left: left,
          top: top,
          child: Transform.scale(
            scale: widget.isProcessing ? _pulseAnimation.value : 1.0,
            child: Container(
              width: 60, //width,
              height: 60, //height,
              padding: EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Positioned(
                  //   top: 1,
                  //   left: 0,
                  //   child: ,
                  // ),
                  Flexible(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 2.w, vertical: 0.5.h),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        ingredient['name'] as String? ?? 'Unknown',
                        style:
                            AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                          color: AppTheme.lightTheme.colorScheme.onPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 7,
                        ),
                      ),
                    ),
                  ),

                  Spacer(),
                  if (ingredient['confidence'] != null)
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 1.5.w, vertical: 0.3.h),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.colorScheme.secondary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${((ingredient['confidence'] as double? ?? 0.0) * 100).toInt()}%',
                        style: AppTheme.lightTheme.textTheme.labelSmall
                            ?.copyWith(
                                color:
                                    AppTheme.lightTheme.colorScheme.onSecondary,
                                fontWeight: FontWeight.w500,
                                fontSize: 7),
                      ),
                    )
                  // Positioned(
                  //   bottom: 1,
                  //   right: 0,
                  //   child: ,
                  // ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}