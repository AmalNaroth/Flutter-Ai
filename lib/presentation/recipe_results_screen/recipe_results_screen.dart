import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:foodscan_recipe/presentation/recipe_detail_screen/recipe_detail_screen.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/food_recognition_service.dart';
import './widgets/empty_state_widget.dart';
import './widgets/filter_bottom_sheet_widget.dart';
import './widgets/ingredient_chip_widget.dart';
import './widgets/quick_actions_widget.dart';
import './widgets/recipe_card_widget.dart';
import './widgets/sort_menu_widget.dart';

class RecipeResultsScreen extends StatefulWidget {
  const RecipeResultsScreen({Key? key}) : super(key: key);

  @override
  State<RecipeResultsScreen> createState() => _RecipeResultsScreenState();
}

class _RecipeResultsScreenState extends State<RecipeResultsScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _argumentsExtracted = false; // Add this flag
  String _currentSort = 'bestMatch';
  Map<String, dynamic> _currentFilters = {};

  List<String> _detectedIngredients = [];
  List<Recipe> _generatedRecipes = [];
  List<Map<String, dynamic>> _displayRecipes = [];

  final FoodRecognitionService _foodService = FoodRecognitionService();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // Remove _extractArguments() from here
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Extract arguments here instead, and only once
    if (!_argumentsExtracted) {
      _extractArguments();
      _argumentsExtracted = true;
    }
  }

  void _extractArguments() {
    final arguments =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (arguments != null) {
      _generatedRecipes = arguments['recipes'] as List<Recipe>? ?? [];
      _detectedIngredients = List<String>.from(arguments['ingredients'] ?? []);

      // Convert Recipe objects to Map for compatibility with existing widgets
      _displayRecipes =
          _generatedRecipes.map((recipe) => recipe.toJson()).toList();
    } else {
      /*
      _detectedIngredients = [
        'Tomatoes',
        'Onions',
        'Garlic',
        'Basil',
        'Olive Oil',
        'Mozzarella',
      ];
      _loadFallbackRecipes();

      */
      log("message");
    }
  }

  void _loadFallbackRecipes() {
    _displayRecipes = [
      {
        "id": 1,
        "title": "Classic Margherita Pizza",
        "image":
            "https://images.pexels.com/photos/315755/pexels-photo-315755.jpeg",
        "cookingTime": 25,
        "difficulty": "Medium",
        "calories": 320,
        "matchPercentage": 95,
        "missingIngredients": [],
        "cuisine": "Italian",
        "dietaryRestrictions": ["Vegetarian"],
      },
      {
        "id": 2,
        "title": "Caprese Salad with Fresh Basil",
        "image":
            "https://images.pexels.com/photos/1059905/pexels-photo-1059905.jpeg",
        "cookingTime": 10,
        "difficulty": "Easy",
        "calories": 180,
        "matchPercentage": 88,
        "missingIngredients": ["Balsamic Vinegar"],
        "cuisine": "Italian",
        "dietaryRestrictions": ["Vegetarian", "Gluten-Free"],
      },
      {
        "id": 3,
        "title": "Garlic Herb Roasted Vegetables",
        "image":
            "https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg",
        "cookingTime": 35,
        "difficulty": "Easy",
        "calories": 150,
        "matchPercentage": 82,
        "missingIngredients": ["Bell Peppers", "Zucchini"],
        "cuisine": "Mediterranean",
        "dietaryRestrictions": ["Vegan", "Gluten-Free"],
      },
    ];
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreRecipes();
    }
  }

  Future<void> _refreshRecipes() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Generate new recipes using Gemini API
      final newRecipes =
          await _foodService.generateRecipes(_detectedIngredients);

      setState(() {
        _generatedRecipes = newRecipes;
        _displayRecipes = newRecipes.map((recipe) => recipe.toJson()).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _showSnackBar('Failed to refresh recipes. Please try again.');
    }

    HapticFeedback.lightImpact();
  }

  Future<void> _loadMoreRecipes() async {
    if (_isLoadingMore) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      // Generate additional recipes
      final moreRecipes =
          await _foodService.generateRecipes(_detectedIngredients);

      setState(() {
        _generatedRecipes.addAll(moreRecipes);
        _displayRecipes
            .addAll(moreRecipes.map((recipe) => recipe.toJson()).toList());
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  void _removeIngredient(String ingredient) {
    setState(() {
      _detectedIngredients.remove(ingredient);
    });
    _applyFiltersAndSort();
    HapticFeedback.selectionClick();
  }

  void _onSortChanged(String sortType) {
    setState(() {
      _currentSort = sortType;
    });
    _applyFiltersAndSort();
    HapticFeedback.selectionClick();
  }

  void _onFiltersChanged(Map<String, dynamic> filters) {
    setState(() {
      _currentFilters = filters;
    });
    _applyFiltersAndSort();
    HapticFeedback.lightImpact();
  }

  void _applyFiltersAndSort() {
    List<Map<String, dynamic>> filtered = List.from(_displayRecipes);

    // Apply filters
    if (_currentFilters['maxCookingTime'] != null) {
      filtered = filtered
          .where((recipe) =>
              (recipe['cookingTime'] as int) <=
              (_currentFilters['maxCookingTime'] as double).round())
          .toList();
    }

    if (_currentFilters['difficulty'] != null) {
      filtered = filtered
          .where(
              (recipe) => recipe['difficulty'] == _currentFilters['difficulty'])
          .toList();
    }

    if (_currentFilters['cuisineType'] != null) {
      filtered = filtered
          .where(
              (recipe) => recipe['cuisine'] == _currentFilters['cuisineType'])
          .toList();
    }

    if (_currentFilters['dietaryRestrictions'] != null &&
        (_currentFilters['dietaryRestrictions'] as List).isNotEmpty) {
      filtered = filtered.where((recipe) {
        final recipeDietary = recipe['dietaryRestrictions'] as List;
        final requiredDietary = _currentFilters['dietaryRestrictions'] as List;
        return requiredDietary
            .every((restriction) => recipeDietary.contains(restriction));
      }).toList();
    }

    // Apply sorting
    switch (_currentSort) {
      case 'cookingTime':
        filtered.sort((a, b) =>
            (a['cookingTime'] as int).compareTo(b['cookingTime'] as int));
        break;
      case 'calories':
        filtered.sort(
            (a, b) => (a['calories'] as int).compareTo(b['calories'] as int));
        break;
      case 'difficulty':
        final difficultyOrder = {'Easy': 1, 'Medium': 2, 'Hard': 3};
        filtered.sort((a, b) => (difficultyOrder[a['difficulty']] ?? 2)
            .compareTo(difficultyOrder[b['difficulty']] ?? 2));
        break;
      case 'bestMatch':
      default:
        filtered.sort((a, b) => (b['matchPercentage'] as int)
            .compareTo(a['matchPercentage'] as int));
        break;
    }

    setState(() {
      _displayRecipes = filtered;
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: 80.h,
        child: FilterBottomSheetWidget(
          currentFilters: _currentFilters,
          onFiltersChanged: _onFiltersChanged,
        ),
      ),
    );
  }

  void _showQuickActions(Map<String, dynamic> recipe) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        margin: EdgeInsets.all(4.w),
        child: QuickActionsWidget(
          recipe: recipe,
          onSaveToFavorites: () {
            Navigator.pop(context);
            _showSnackBar('Recipe saved to favorites!');
          },
          onShareRecipe: () {
            Navigator.pop(context);
            _showSnackBar('Recipe shared successfully!');
          },
          onSimilarRecipes: () {
            Navigator.pop(context);
            _showSnackBar('Finding similar recipes...');
          },
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _navigateToRecipeDetail(Map<String, dynamic> recipe) {
    print(recipe);
    Navigator.push(
    context,
      MaterialPageRoute(
        builder: (context) => RecipeDetailScreen(recipeData: recipe),
      ),
    );
  }

  void _navigateToCamera() {
    Navigator.pushNamed(context, '/camera-capture-screen');
  }

  void _generateMoreRecipes() {
    _refreshRecipes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Recipe Results',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.lightTheme.colorScheme.onSurface,
            size: 24,
          ),
        ),
        actions: [
          SortMenuWidget(
            currentSort: _currentSort,
            onSortChanged: _onSortChanged,
          ),
          // IconButton(
          //   onPressed: () => _showSnackBar('Recipe shared!'),
          //   icon: CustomIconWidget(
          //     iconName: 'share',
          //     color: AppTheme.lightTheme.colorScheme.onSurface,
          //     size: 24,
          //   ),
          //),
        ],
        elevation: 0,
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      ),
      body: Column(
        children: [
          // Detected Ingredients Section
          Container(
            height: 8.h,
            padding: EdgeInsets.symmetric(vertical: 1.h),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              itemCount: _detectedIngredients.length,
              itemBuilder: (context, index) {
                return IngredientChipWidget(
                  ingredient: _detectedIngredients[index],
                  onRemove: () =>
                      _removeIngredient(_detectedIngredients[index]),
                );
              },
            ),
          ),

          Divider(height: 1),

          // Recipe Results
          Expanded(
            child: _displayRecipes.isEmpty
                ? EmptyStateWidget(
                    onAddMoreIngredients: _navigateToCamera,
                  )
                : RefreshIndicator(
                    onRefresh: _refreshRecipes,
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: EdgeInsets.only(bottom: 10.h),
                      itemCount:
                          _displayRecipes.length + (_isLoadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _displayRecipes.length) {
                          return Container(
                            padding: EdgeInsets.all(4.w),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppTheme.lightTheme.colorScheme.primary,
                              ),
                            ),
                          );
                        }

                        final recipe = _displayRecipes[index];
                        return RecipeCardWidget(
                          recipe: recipe,
                          onTap: () => _navigateToRecipeDetail(recipe),
                          onLongPress: () => _showQuickActions(recipe),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Filter Button
          FloatingActionButton(
            heroTag: "filter",
            onPressed: _showFilterBottomSheet,
            backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
            child: CustomIconWidget(
              iconName: 'tune',
              color: AppTheme.lightTheme.colorScheme.onSecondary,
              size: 24,
            ),
          ),

          SizedBox(height: 2.h),

          // Generate More Button
          if (_displayRecipes.isNotEmpty)
            FloatingActionButton.extended(
              heroTag: "generate",
              onPressed: _generateMoreRecipes,
              backgroundColor: AppTheme.lightTheme.colorScheme.primary,
              icon: CustomIconWidget(
                iconName: 'auto_awesome',
                color: AppTheme.lightTheme.colorScheme.onPrimary,
                size: 20,
              ),
              label: Text(
                'Generate More',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
