import 'dart:io';

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/food_recognition_service.dart';
import './widgets/discovered_ingredients_widget.dart';
import './widgets/floating_ingredients_widget.dart';
import './widgets/ingredient_detection_widget.dart';
import './widgets/processing_status_widget.dart';

class AiProcessingScreen extends StatefulWidget {
  const AiProcessingScreen({Key? key}) : super(key: key);

  @override
  State<AiProcessingScreen> createState() => _AiProcessingScreenState();
}

class _AiProcessingScreenState extends State<AiProcessingScreen>
    with TickerProviderStateMixin {
  late AnimationController _celebrationController;
  late Animation<double> _celebrationAnimation;

  bool _isProcessing = true;
  bool _showError = false;
  bool _isRetrying = false;
  bool _hasInitialized = false;
  String _currentStage = 'Analyzing image';
  double _progress = 0.0;
  String _capturedImagePath = '';
  List<DetectedIngredient> _detectedIngredients = [];
  List<Map<String, dynamic>> _discoveredIngredients = [];
  List<Recipe> _generatedRecipes = [];

  final FoodRecognitionService _foodService = FoodRecognitionService();

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    // Don't extract image path or start processing here
    // Move to didChangeDependencies
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Only initialize once when dependencies are available
    if (!_hasInitialized) {
      _hasInitialized = true;
      _extractImagePath();
      // Start processing after the current frame
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _startProcessing();
        }
      });
    }
  }

  void _initializeAnimations() {
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _celebrationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.elasticOut,
    ));
  }

  void _extractImagePath() {
    final arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _capturedImagePath = arguments?['imagePath'] ?? '';
    
    debugPrint('Extracted image path: $_capturedImagePath');
  }

  void _startProcessing() {
    if (!mounted) return;
    
    if (_capturedImagePath.isEmpty) {
      debugPrint('Error: No image path provided');
      setState(() {
        _showError = true;
        _isProcessing = false;
      });
      return;
    }
    
    // Verify file exists
    final imageFile = File(_capturedImagePath);
    if (!imageFile.existsSync()) {
      debugPrint('Error: Image file does not exist at path: $_capturedImagePath');
      setState(() {
        _showError = true;
        _isProcessing = false;
      });
      return;
    }
    
    _processImageWithGemini();
  }

  Future<void> _processImageWithGemini() async {
    if (!mounted) return;

    setState(() {
      _isProcessing = true;
      _showError = false;
      _currentStage = 'Analyzing image';
      _progress = 0.0;
      _detectedIngredients.clear();
      _discoveredIngredients.clear();
    });

    try {
      // Stage 1: Detect ingredients using Gemini API
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;

      setState(() {
        _progress = 0.25;
        _currentStage = 'Detecting ingredients';
      });

      final imageFile = File(_capturedImagePath);
      debugPrint('Starting ingredient detection...');
      
      final detectedIngredients =
          await _foodService.detectIngredients(imageFile);

      if (!mounted) return;
      
      debugPrint('Detected ${detectedIngredients.length} ingredients');

      setState(() {
        _detectedIngredients = detectedIngredients;
        _progress = 0.5;
      });

      // Stage 2: Process detected ingredients
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;

      setState(() {
        _currentStage = 'Identifying ingredients';
        _progress = 0.7;
      });

      // Convert detected ingredients to display format
      for (int i = 0; i < _detectedIngredients.length; i++) {
        await Future.delayed(const Duration(milliseconds: 300));
        if (!mounted) return;

        final ingredient = _detectedIngredients[i];
        setState(() {
          _discoveredIngredients.add({
            'name': ingredient.name,
            'confidence': ingredient.confidence,
            'category': ingredient.category,
            'confirmed': ingredient.confidence > 0.8,
          });
        });
      }

      // Stage 3: Generate recipes
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;

      setState(() {
        _currentStage = 'Generating recipes';
        _progress = 0.9;
      });

      final ingredientNames = _detectedIngredients.map((e) => e.name).toList();
      debugPrint('Generating recipes for: $ingredientNames');

      if(ingredientNames.isNotEmpty){
         _generatedRecipes = await _foodService.generateRecipes(ingredientNames);
      }else{
        
      }
      
      
      
      debugPrint('Generated ${_generatedRecipes.length} recipes');

      // Complete processing
      await Future.delayed(const Duration(milliseconds: 800));
      if (!mounted) return;

      setState(() {
        _progress = 1.0;
        _isProcessing = false;
      });

      // Celebration animation
      _celebrationController.forward();

      // Navigate to results after celebration
      await Future.delayed(const Duration(milliseconds: 2000));
      if (!mounted) return;

      _navigateToResults();
    } catch (e, stackTrace) {
      debugPrint('Processing error: $e');
      debugPrint('Stack trace: $stackTrace');
      
      if (!mounted) return;

      setState(() {
        _isProcessing = false;
        _showError = true;
      });
    }
  }

  void _navigateToResults() {
    if (!mounted) return;
    
    // Pass the generated recipes to the results screen
    Navigator.pushReplacementNamed(
      context,
      '/recipe-results-screen',
      arguments: {
        'recipes': _generatedRecipes,
        'ingredients': _detectedIngredients.map((e) => e.name).toList(),
      },
    );
  }

  void _handleRetry() {
    if (!mounted) return;
    
    setState(() {
      _isRetrying = true;
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _isRetrying = false;
        });
        _startProcessing();
      }
    });
  }

  void _handleCancel() {
    if (!mounted) return;
    Navigator.pop(context);
  }

  void _simulateNetworkError() {
    setState(() {
      _isProcessing = false;
      _showError = true;
    });
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Show loading if not initialized yet
    if (!_hasInitialized) {
      return Scaffold(
        backgroundColor: Colors.black.withValues(alpha: 0.8),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'Initializing...',
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.8),
      body: SafeArea(
        child: Stack(
          children: [
            _buildMainContent(),
            FloatingIngredientsWidget(isVisible: _isProcessing),
            _buildTopControls(),
            if (_showError) _buildErrorOverlay(),
            if (!_isProcessing && !_showError) _buildSuccessOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    return Column(
      children: [
        SizedBox(height: 8.h),
        Expanded(
          flex: 3,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: IngredientDetectionWidget(
              capturedImagePath: _capturedImagePath,
              detectedIngredients: _detectedIngredients
                  .map((ingredient) => {
                        'name': ingredient.name,
                        'confidence': ingredient.confidence,
                        'position': ingredient.position.toJson(),
                      })
                  .toList(),
              isProcessing: _isProcessing,
            ),
          ),
        ),
        SizedBox(height: 2.h),
        Expanded(
          flex: 2,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: ProcessingStatusWidget(
              currentStage: _currentStage,
              progress: _progress,
              isProcessing: _isProcessing,
            ),
          ),
        ),
        SizedBox(height: 2.h),
        if (_discoveredIngredients.isNotEmpty)
          Expanded(
            flex: 2,
            child: DiscoveredIngredientsWidget(
              ingredients: _discoveredIngredients,
              isProcessing: _isProcessing,
            ),
          ),
      ],
    );
  }

  Widget _buildTopControls() {
    return Positioned(
      top: 2.h,
      left: 4.w,
      right: 4.w,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: _handleCancel,
            child: Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: CustomIconWidget(
                iconName: 'close',
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 2.w,
                  height: 2.w,
                  decoration: BoxDecoration(
                    color: _isProcessing ? Colors.green : Colors.grey,
                    borderRadius: BorderRadius.circular(1.w),
                  ),
                ),
                SizedBox(width: 2.w),
                Text(
                  _isProcessing ? 'Processing...' : 'Complete',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w), // Placeholder for symmetry
        ],
      ),
    );
  }

  Widget _buildErrorOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.8),
        child: Center(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 8.w),
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.lightTheme.colorScheme.shadow
                      .withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: CustomIconWidget(
                    iconName: 'error_outline',
                    color: Colors.red,
                    size: 48,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  'Processing failed',
                  style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.lightTheme.colorScheme.onSurface,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  _capturedImagePath.isEmpty 
                      ? 'No image provided for processing.'
                      : 'Unable to analyze the image. Please check your connection and try again.',
                  textAlign: TextAlign.center,
                  style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.7),
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _handleCancel,
                        child: Text('Cancel'),
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: (_isRetrying || _capturedImagePath.isEmpty) 
                            ? null 
                            : _handleRetry,
                        child: _isRetrying
                            ? SizedBox(
                                width: 5.w,
                                height: 5.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppTheme.lightTheme.colorScheme.onPrimary,
                                  ),
                                ),
                              )
                            : Text('Try Again'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessOverlay() {
    return AnimatedBuilder(
      animation: _celebrationAnimation,
      builder: (context, child) {
        return Positioned.fill(
          child: IgnorePointer(
            child: Container(
              color: Colors.black
                  .withValues(alpha: 0.3 * _celebrationAnimation.value),
              child: Center(
                child: Transform.scale(
                  scale: _celebrationAnimation.value,
                  child: Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primary
                          .withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomIconWidget(
                          iconName: 'check_circle',
                          color: AppTheme.lightTheme.colorScheme.onPrimary,
                          size: 64,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'Analysis Complete!',
                          style: AppTheme.lightTheme.textTheme.titleLarge
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        Text(
                          'Found ${_discoveredIngredients.length} ingredients',
                          style: AppTheme.lightTheme.textTheme.bodyMedium
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.onPrimary
                                .withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}