import 'package:flutter/material.dart';
import '../presentation/home_screen/home_screen.dart';
import '../presentation/recipe_results_screen/recipe_results_screen.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/recipe_detail_screen/recipe_detail_screen.dart';
import '../presentation/ai_processing_screen/ai_processing_screen.dart';
import '../presentation/camera_capture_screen/camera_capture_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String home = '/home-screen';
  static const String recipeResults = '/recipe-results-screen';
  static const String splash = '/splash-screen';
  static const String recipeDetail = '/recipe-detail-screen';
  static const String aiProcessing = '/ai-processing-screen';
  static const String cameraCapture = '/camera-capture-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    home: (context) => const HomeScreen(),
    recipeResults: (context) => const RecipeResultsScreen(),
    splash: (context) => const SplashScreen(),
   // recipeDetail: (context) => const RecipeDetailScreen(recipe: ,),
    aiProcessing: (context) => const AiProcessingScreen(),
    cameraCapture: (context) => const CameraCaptureScreen(),
    // TODO: Add your other routes here
  };
}
