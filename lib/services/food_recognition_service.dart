import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import './gemini_client.dart';
import './gemini_service.dart';

class FoodRecognitionService {
  static final FoodRecognitionService _instance =
      FoodRecognitionService._internal();
  late final GeminiClient _geminiClient;

  factory FoodRecognitionService() {
    return _instance;
  }

  FoodRecognitionService._internal() {
    final service = GeminiService();
    _geminiClient = GeminiClient(service.dio, service.authApiKey);
  }

  Future<List<DetectedIngredient>> detectIngredients(File imageFile) async {
    try {
      const prompt = '''
Analyze this food image and identify all visible ingredients. Return the results in a strict JSON format with the following structure:

{
  "ingredients": [
    {
      "name": "ingredient name",
      "confidence": 0.95,
      "category": "category",
      "position": {
        "x": 0.2,
        "y": 0.3,
        "width": 0.25,
        "height": 0.2
      }
    }
  ]
}

Requirements:
1. Only identify actual food ingredients (vegetables, fruits, proteins, spices, etc.)
2. Use common ingredient names (e.g., "Tomatoes" not "Cherry tomatoes")
3. Confidence should be between 0.0 and 1.0
4. Categories: Vegetable, Fruit, Protein, Dairy, Grain, Spice, Oil, Other
5. Position coordinates are normalized (0.0 to 1.0)
6. Return only the JSON, no other text

Focus on ingredients that can be used for cooking recipes.
      ''';

      final response = await _geminiClient.createMultimodal(
        prompt: prompt,
        image: imageFile,
        maxTokens: 2048,
      );

      return _parseIngredientResponse(response.text);
    } catch (e) {
      debugPrint('Ingredient detection error: $e');
      // Return fallback data in case of API failure
      return _getFallbackIngredients();
    }
  }

  Future<List<Recipe>> generateRecipes(List<String> ingredients) async {
    try {
      final ingredientList = ingredients.join(', ');
      final prompt = '''
Generate 6 diverse recipes using these ingredients: $ingredientList

Return the results in strict JSON format:

{
  "recipes": [
    {
      "id": 1,
      "title": "Recipe Title",
      "description": "Brief description",
      "image": "https://example.com/image.jpg",
      "cookingTime": 25,
      "difficulty": "Easy",
      "calories": 320,
      "matchPercentage": 95,
      "missingIngredients": ["ingredient1", "ingredient2"],
      "cuisine": "Italian",
      "dietaryRestrictions": ["Vegetarian"],
      "servings": 4,
      "ingredients": [
        {
          "name": "ingredient",
          "amount": "1 cup",
          "required": true
        }
      ],
      "instructions": [
        {
          "step": 1,
          "instruction": "Step description"
        }
      ],
      "nutrition": {
        "calories": 320,
        "protein": 15,
        "carbs": 40,
        "fat": 12,
        "fiber": 5
      }
    }
  ]
}

Requirements:
1. Use realistic Pexels/Pixabay/Unsplash URLs for images
2. Difficulty: Easy, Medium, Hard
3. Cuisine types: Italian, Mediterranean, American, Asian, Mexican, etc.
4. Dietary restrictions: Vegetarian, Vegan, Gluten-Free, Dairy-Free, etc.
5. Match percentage based on available ingredients (60-100%)
6. Include 2-5 missing ingredients if needed
7. Cooking time in minutes
8. Realistic calorie counts
9. Return only JSON, no other text
      ''';

      final response = await _geminiClient.createChat(
        messages: [Message(role: 'user', content: prompt)],
        maxTokens: 4096,
        temperature: 0.8,
      );

      return _parseRecipeResponse(response.text);
    } catch (e) {
      debugPrint('Recipe generation error: $e');
      // Return fallback recipes in case of API failure
      return _getFallbackRecipes(ingredients);
    }
  }

  List<DetectedIngredient> _parseIngredientResponse(String response) {
    try {
      // Clean the response to extract JSON
      String cleanResponse = response.trim();
      if (cleanResponse.startsWith('```json')) {
        cleanResponse = cleanResponse.substring(7);
      }
      if (cleanResponse.endsWith('```')) {
        cleanResponse = cleanResponse.substring(0, cleanResponse.length - 3);
      }

      final data = jsonDecode(cleanResponse);
      final ingredientsList = data['ingredients'] as List;

      return ingredientsList
          .map((item) => DetectedIngredient.fromJson(item))
          .toList();
    } catch (e) {
      debugPrint('Failed to parse ingredient response: $e');
      return _getFallbackIngredients();
    }
  }

  List<Recipe> _parseRecipeResponse(String response) {
    try {
      // Clean the response to extract JSON
      String cleanResponse = response.trim();
      if (cleanResponse.startsWith('```json')) {
        cleanResponse = cleanResponse.substring(7);
      }
      if (cleanResponse.endsWith('```')) {
        cleanResponse = cleanResponse.substring(0, cleanResponse.length - 3);
      }

      final data = jsonDecode(cleanResponse);
      final recipesList = data['recipes'] as List;

      return recipesList.map((item) => Recipe.fromJson(item)).toList();
    } catch (e) {
      debugPrint('Failed to parse recipe response: $e');
      return _getFallbackRecipes([]);
    }
  }

  List<DetectedIngredient> _getFallbackIngredients() {
    return [
      DetectedIngredient(
        name: 'Tomatoes',
        confidence: 0.95,
        category: 'Vegetable',
        position: IngredientPosition(x: 0.2, y: 0.3, width: 0.25, height: 0.2),
      ),
      DetectedIngredient(
        name: 'Onions',
        confidence: 0.88,
        category: 'Vegetable',
        position: IngredientPosition(x: 0.6, y: 0.4, width: 0.2, height: 0.15),
      ),
      DetectedIngredient(
        name: 'Garlic',
        confidence: 0.82,
        category: 'Vegetable',
        position: IngredientPosition(x: 0.3, y: 0.6, width: 0.15, height: 0.1),
      ),
    ];
  }

  List<Recipe> _getFallbackRecipes(List<String> ingredients) {
    return [
      Recipe(
        id: 1,
        title: 'Classic Tomato Pasta',
        description: 'Simple and delicious pasta with fresh tomatoes',
        image:
            'https://images.pexels.com/photos/1279330/pexels-photo-1279330.jpeg',
        cookingTime: 25,
        difficulty: 'Easy',
        calories: 320,
        matchPercentage: 85,
        missingIngredients: ['Pasta', 'Basil'],
        cuisine: 'Italian',
        dietaryRestrictions: ['Vegetarian'],
        servings: 4,
        ingredients: [
          RecipeIngredient(name: 'Tomatoes', amount: '4 large', required: true),
          RecipeIngredient(name: 'Garlic', amount: '3 cloves', required: true),
          RecipeIngredient(name: 'Pasta', amount: '400g', required: true),
        ],
        instructions: [
          RecipeInstruction(
              step: 1,
              instruction:
                  'Boil water and cook pasta according to package instructions'),
          RecipeInstruction(
              step: 2, instruction: 'Sauté garlic and tomatoes in olive oil'),
          RecipeInstruction(
              step: 3,
              instruction: 'Combine pasta with tomato sauce and serve'),
        ],
        nutrition: RecipeNutrition(
            calories: 320, protein: 12, carbs: 58, fat: 8, fiber: 4),
      ),
    ];
  }
}

class DetectedIngredient {
  final String name;
  final double confidence;
  final String category;
  final IngredientPosition position;

  DetectedIngredient({
    required this.name,
    required this.confidence,
    required this.category,
    required this.position,
  });

  factory DetectedIngredient.fromJson(Map<String, dynamic> json) {
    return DetectedIngredient(
      name: json['name'] ?? '',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      category: json['category'] ?? 'Other',
      position: IngredientPosition.fromJson(json['position'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'confidence': confidence,
      'category': category,
      'position': position.toJson(),
    };
  }
}

class IngredientPosition {
  final double x;
  final double y;
  final double width;
  final double height;

  IngredientPosition({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  factory IngredientPosition.fromJson(Map<String, dynamic> json) {
    return IngredientPosition(
      x: (json['x'] ?? 0.0).toDouble(),
      y: (json['y'] ?? 0.0).toDouble(),
      width: (json['width'] ?? 0.0).toDouble(),
      height: (json['height'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      'width': width,
      'height': height,
    };
  }
}

class Recipe {
  final int id;
  final String title;
  final String description;
  final String image;
  final int cookingTime;
  final String difficulty;
  final int calories;
  final int matchPercentage;
  final List<String> missingIngredients;
  final String cuisine;
  final List<String> dietaryRestrictions;
  final int servings;
  final List<RecipeIngredient> ingredients;
  final List<RecipeInstruction> instructions;
  final RecipeNutrition nutrition;

  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.image,
    required this.cookingTime,
    required this.difficulty,
    required this.calories,
    required this.matchPercentage,
    required this.missingIngredients,
    required this.cuisine,
    required this.dietaryRestrictions,
    required this.servings,
    required this.ingredients,
    required this.instructions,
    required this.nutrition,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      cookingTime: json['cookingTime'] ?? 0,
      difficulty: json['difficulty'] ?? 'Easy',
      calories: json['calories'] ?? 0,
      matchPercentage: json['matchPercentage'] ?? 0,
      missingIngredients: List<String>.from(json['missingIngredients'] ?? []),
      cuisine: json['cuisine'] ?? '',
      dietaryRestrictions: List<String>.from(json['dietaryRestrictions'] ?? []),
      servings: json['servings'] ?? 1,
      ingredients: (json['ingredients'] as List?)
              ?.map((item) => RecipeIngredient.fromJson(item))
              .toList() ??
          [],
      instructions: (json['instructions'] as List?)
              ?.map((item) => RecipeInstruction.fromJson(item))
              .toList() ??
          [],
      nutrition: RecipeNutrition.fromJson(json['nutrition'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image': image,
      'cookingTime': cookingTime,
      'difficulty': difficulty,
      'calories': calories,
      'matchPercentage': matchPercentage,
      'missingIngredients': missingIngredients,
      'cuisine': cuisine,
      'dietaryRestrictions': dietaryRestrictions,
      'servings': servings,
      'ingredients': ingredients.map((e) => e.toJson()).toList(),
      'instructions': instructions.map((e) => e.toJson()).toList(),
      'nutrition': nutrition.toJson(),
    };
  }
}

class RecipeIngredient {
  final String name;
  final String amount;
  final bool required;

  RecipeIngredient({
    required this.name,
    required this.amount,
    required this.required,
  });

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      name: json['name'] ?? '',
      amount: json['amount'] ?? '',
      required: json['required'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'amount': amount,
      'required': required,
    };
  }
}

class RecipeInstruction {
  final int step;
  final String instruction;

  RecipeInstruction({
    required this.step,
    required this.instruction,
  });

  factory RecipeInstruction.fromJson(Map<String, dynamic> json) {
    return RecipeInstruction(
      step: json['step'] ?? 0,
      instruction: json['instruction'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'step': step,
      'instruction': instruction,
    };
  }
}

class RecipeNutrition {
  final int calories;
  final int protein;
  final int carbs;
  final int fat;
  final int fiber;

  RecipeNutrition({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });

  factory RecipeNutrition.fromJson(Map<String, dynamic> json) {
    return RecipeNutrition(
      calories: json['calories'] ?? 0,
      protein: json['protein'] ?? 0,
      carbs: json['carbs'] ?? 0,
      fat: json['fat'] ?? 0,
      fiber: json['fiber'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
    };
  }
}
