import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/cooking_instructions_widget.dart';
import './widgets/ingredient_list_widget.dart';
import './widgets/nutrition_info_widget.dart';
import './widgets/recipe_header_widget.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Map<String, dynamic> recipeData;
  const RecipeDetailScreen({Key? key, required this.recipeData}) : super(key: key);

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {

  bool isCookingMode = false;
  // int servings = ;
  bool isFavorite = false;
  ScrollController _scrollController = ScrollController();

  // // Mock recipe data
  // final Map<String, dynamic> recipeData = {
  //   "id": 1,
  //   "title": "Mediterranean Grilled Chicken with Quinoa",
  //   "image":
  //       "https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?fm=jpg&q=60&w=3000",
  //   "cookTime": 35,
  //   "servings": 4,
  //   "difficulty": "Medium",
  //   "description":
  //       "A healthy and flavorful Mediterranean-inspired dish featuring perfectly grilled chicken breast served over fluffy quinoa with fresh vegetables and herbs.",
  //   "calories": 420,
  //   "rating": 4.8,
  //   "reviews": 127,
  // };

  // final List<Map<String, dynamic>> ingredients = [
  //   {
  //     "name": "Chicken breast",
  //     "quantity": "4",
  //     "unit": "pieces",
  //     "note": "boneless, skinless",
  //     "substitutions": [
  //       "Turkey breast",
  //       "Chicken thighs",
  //       "Tofu for vegetarian option"
  //     ]
  //   },
  //   {
  //     "name": "Quinoa",
  //     "quantity": "1.5",
  //     "unit": "cups",
  //     "substitutions": ["Brown rice", "Couscous", "Bulgur wheat"]
  //   },
  //   {
  //     "name": "Olive oil",
  //     "quantity": "3",
  //     "unit": "tbsp",
  //     "substitutions": ["Avocado oil", "Coconut oil"]
  //   },
  //   {
  //     "name": "Lemon juice",
  //     "quantity": "2",
  //     "unit": "tbsp",
  //     "substitutions": ["Lime juice", "White wine vinegar"]
  //   },
  //   {
  //     "name": "Garlic cloves",
  //     "quantity": "3",
  //     "unit": "cloves",
  //     "note": "minced",
  //     "substitutions": ["Garlic powder (1 tsp)", "Shallots"]
  //   },
  //   {
  //     "name": "Cherry tomatoes",
  //     "quantity": "2",
  //     "unit": "cups",
  //     "note": "halved",
  //     "substitutions": ["Regular tomatoes", "Sun-dried tomatoes"]
  //   },
  //   {
  //     "name": "Red onion",
  //     "quantity": "1",
  //     "unit": "medium",
  //     "note": "sliced",
  //     "substitutions": ["Yellow onion", "Green onions"]
  //   },
  //   {
  //     "name": "Fresh oregano",
  //     "quantity": "2",
  //     "unit": "tbsp",
  //     "substitutions": ["Dried oregano (1 tbsp)", "Fresh thyme"]
  //   },
  //   {
  //     "name": "Feta cheese",
  //     "quantity": "1/2",
  //     "unit": "cup",
  //     "note": "crumbled",
  //     "substitutions": ["Goat cheese", "Ricotta cheese"]
  //   },
  //   {
  //     "name": "Cucumber",
  //     "quantity": "1",
  //     "unit": "large",
  //     "note": "diced",
  //     "substitutions": ["Zucchini", "Bell peppers"]
  //   }
  // ];

  // final List<Map<String, dynamic>> instructions = [
  //   {
  //     "instruction":
  //         "Rinse quinoa under cold water until water runs clear. In a medium saucepan, bring 3 cups of water to boil. Add quinoa, reduce heat to low, cover and simmer for 15 minutes until water is absorbed.",
  //     "timer": 15
  //   },
  //   {
  //     "instruction":
  //         "While quinoa cooks, season chicken breasts with salt, pepper, and 1 tablespoon of olive oil. Let marinate for 10 minutes at room temperature.",
  //     "timer": 10
  //   },
  //   {
  //     "instruction":
  //         "Heat a grill pan or outdoor grill to medium-high heat. Grill chicken for 6-7 minutes per side until internal temperature reaches 165°F (74°C).",
  //     "timer": 14
  //   },
  //   {
  //     "instruction":
  //         "In a large bowl, whisk together remaining olive oil, lemon juice, minced garlic, and oregano to make the dressing.",
  //   },
  //   {
  //     "instruction":
  //         "Add cooked quinoa, cherry tomatoes, red onion, and cucumber to the bowl with dressing. Toss gently to combine.",
  //   },
  //   {
  //     "instruction":
  //         "Let grilled chicken rest for 5 minutes, then slice into strips. Arrange over the quinoa mixture and top with crumbled feta cheese.",
  //     "timer": 5
  //   },
  //   {
  //     "instruction":
  //         "Serve immediately while chicken is still warm. Garnish with additional fresh oregano and a lemon wedge if desired.",
  //   }
  // ];

  // final Map<String, dynamic> nutritionData = {
  //   "calories": 420,
  //   "protein": 35,
  //   "carbs": 42,
  //   "fat": 14,
  //   "fiber": 6,
  //   "sugar": 8,
  //   "sodium": 380,
  //   "cholesterol": 85,
  //   "vitaminC": 25,
  //   "iron": 4,
  //   "calcium": 150,
  //   "potassium": 650,
  //   "isLowCalorie": false,
  //   "isHighProtein": true,
  //   "isLowSodium": true,
  //   "isGlutenFree": true,
  // };

  void _shareRecipe() {
    // Share functionality would be implemented here
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Recipe shared successfully!"),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }

  void _toggleFavorite() {
    setState(() {
      isFavorite = !isFavorite;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content:
            Text(isFavorite ? "Added to favorites" : "Removed from favorites"),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }

  void _addToShoppingList() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Ingredients added to shopping list"),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        action: SnackBarAction(
          label: "View",
          onPressed: () {},
        ),
      ),
    );
  }

  void _startCookingMode() {
    setState(() {
      isCookingMode = true;
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              // Recipe Header
              SliverToBoxAdapter(
                child: RecipeHeaderWidget(
                  recipe: widget.recipeData,
                  onBack: () => Navigator.pop(context),
                  onShare: _shareRecipe,
                  onSave: _toggleFavorite,
                ),
              ),

              // Recipe Description
              SliverToBoxAdapter(
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'star',
                            color: Colors.amber,
                            size: 16,
                          ),
                          SizedBox(width: 1.w),
                          Text(
                            "${widget.recipeData["rating"]} (${widget.recipeData["reviews"]} reviews)",
                            style: AppTheme.lightTheme.textTheme.bodyMedium
                                ?.copyWith(
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        widget.recipeData["description"] ?? "",
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Ingredients Section
              SliverToBoxAdapter(
                child: IngredientListWidget(
                  ingredients: widget.recipeData["ingredients"],
                  servings: widget.recipeData["servings"],
                  onServingsChanged: (newServings) {
                    setState(() {
                      //servings = newServings;
                    });
                  },
                ),
              ),

              // Instructions Section
              SliverToBoxAdapter(
                child: CookingInstructionsWidget(
                  instructions: widget.recipeData["instructions"],
                  isCookingMode: isCookingMode,
                  onCookingModeChanged: (isActive) {
                    setState(() {
                      isCookingMode = isActive;
                    });
                  },
                ),
              ),

              // Nutrition Section
              SliverToBoxAdapter(
                child: NutritionInfoWidget(
                  nutritionData: widget.recipeData["nutrition"],
                ),
              ),

              // Bottom spacing for FAB
              SliverToBoxAdapter(
                child: SizedBox(height: 10.h),
              ),
            ],
          ),

          // Bottom Action Buttons
          if (!isCookingMode)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.scaffoldBackgroundColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _toggleFavorite,
                          icon: CustomIconWidget(
                            iconName:
                                isFavorite ? 'favorite' : 'favorite_border',
                            color: isFavorite
                                ? Colors.red
                                : AppTheme.lightTheme.colorScheme.primary,
                            size: 18,
                          ),
                          label: Text(
                              isFavorite ? "Favorited" : "Add to Favorites"),
                          style: OutlinedButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 1.5.h),
                            side: BorderSide(
                              color: isFavorite
                                  ? Colors.red
                                  : AppTheme.lightTheme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _addToShoppingList,
                          icon: CustomIconWidget(
                            iconName: 'shopping_cart',
                            color: Colors.white,
                            size: 18,
                          ),
                          label: Text("Shopping List"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                AppTheme.lightTheme.colorScheme.primary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 1.5.h),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),

      // Floating Action Button for Start Cooking
      floatingActionButton: !isCookingMode
          ? FloatingActionButton.extended(
              onPressed: _startCookingMode,
              backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
              foregroundColor: Colors.white,
              icon: CustomIconWidget(
                iconName: 'play_arrow',
                color: Colors.white,
                size: 20,
              ),
              label: Text(
                "Start Cooking",
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
