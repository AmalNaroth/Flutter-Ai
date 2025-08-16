import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class FloatingIngredientsWidget extends StatefulWidget {
  final bool isVisible;

  const FloatingIngredientsWidget({
    Key? key,
    required this.isVisible,
  }) : super(key: key);

  @override
  State<FloatingIngredientsWidget> createState() =>
      _FloatingIngredientsWidgetState();
}

class _FloatingIngredientsWidgetState extends State<FloatingIngredientsWidget>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<Offset>> _animations;
  late List<Animation<double>> _rotationAnimations;
  late List<Animation<double>> _scaleAnimations;

  final List<Map<String, dynamic>> _floatingIngredients = [
    {'icon': 'eco', 'color': Colors.green, 'delay': 0},
    {'icon': 'apple', 'color': Colors.orange, 'delay': 500},
    {'icon': 'restaurant', 'color': Colors.red, 'delay': 1000},
    {'icon': 'local_drink', 'color': Colors.blue, 'delay': 1500},
    {'icon': 'grain', 'color': Colors.brown, 'delay': 2000},
    {'icon': 'fastfood', 'color': Colors.purple, 'delay': 2500},
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _controllers = List.generate(
      _floatingIngredients.length,
      (index) => AnimationController(
        duration: Duration(milliseconds: 3000 + (index * 200)),
        vsync: this,
      ),
    );

    _animations = _controllers.asMap().entries.map((entry) {
      final index = entry.key;
      final controller = entry.value;

      return Tween<Offset>(
        begin: Offset(
          (index % 2 == 0 ? -0.2 : 1.2) + (index * 0.1),
          1.5 + (index * 0.1),
        ),
        end: Offset(
          (index % 2 == 0 ? 0.8 : 0.2) + (index * 0.05),
          -0.5 - (index * 0.1),
        ),
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeInOut,
      ));
    }).toList();

    _rotationAnimations = _controllers.map((controller) {
      return Tween<double>(
        begin: 0.0,
        end: 2.0,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.linear,
      ));
    }).toList();

    _scaleAnimations = _controllers.map((controller) {
      return Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: const Interval(0.0, 0.3, curve: Curves.elasticOut),
      ));
    }).toList();

    if (widget.isVisible) {
      _startAnimations();
    }
  }

  void _startAnimations() {
    for (int i = 0; i < _controllers.length; i++) {
      final delay = _floatingIngredients[i]['delay'] as int;
      Future.delayed(Duration(milliseconds: delay), () {
        if (mounted && widget.isVisible) {
          _controllers[i].repeat();
        }
      });
    }
  }

  void _stopAnimations() {
    for (final controller in _controllers) {
      controller.stop();
    }
  }

  @override
  void didUpdateWidget(FloatingIngredientsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible != oldWidget.isVisible) {
      if (widget.isVisible) {
        _startAnimations();
      } else {
        _stopAnimations();
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: _floatingIngredients.asMap().entries.map((entry) {
            final index = entry.key;
            final ingredient = entry.value;

            return AnimatedBuilder(
              animation: _controllers[index],
              builder: (context, child) {
                return SlideTransition(
                  position: _animations[index],
                  child: RotationTransition(
                    turns: _rotationAnimations[index],
                    child: ScaleTransition(
                      scale: _scaleAnimations[index],
                      child: _buildFloatingIngredient(
                        ingredient['icon'] as String,
                        ingredient['color'] as Color,
                        index,
                      ),
                    ),
                  ),
                );
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildFloatingIngredient(String iconName, Color color, int index) {
    final size = 8.w + (index % 3) * 2.w;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(size / 2),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: CustomIconWidget(
          iconName: iconName,
          color: color,
          size: size * 0.4,
        ),
      ),
    );
  }
}
