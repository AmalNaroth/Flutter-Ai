
# FoodScan: AI-Powered Recipe Discovery

A presentation on the FoodScan mobile application.

---

## Slide 1: Title

**FoodScan**

**AI-Powered Recipe Discovery**

Transforming your leftovers into delicious meals.

---

## Slide 2: The Problem

**The "What to Cook?" Dilemma**

*   Wasted food is a major problem.
*   People often have random ingredients but lack inspiration.
*   Finding recipes that match available ingredients can be tedious.
*   Busy lifestyles demand quick and easy meal solutions.

---

## Slide 3: Our Solution

**Introducing FoodScan**

A mobile application that turns your ingredients into culinary inspiration.

*   **Scan:** Take a photo of your ingredients.
*   **Discover:** Our AI analyzes the image and identifies the food items.
*   **Cook:** Get a list of delicious recipes you can make right now.

---

## Slide 4: Key Features

*   **AI Ingredient Recognition:** Utilizes the power of Google's Gemini AI to accurately identify ingredients from a single photo.
*   **Instant Recipe Generation:** Creates diverse and relevant recipes based on the detected ingredients.
*   **Interactive Camera:** A user-friendly camera interface with tips for optimal ingredient capture.
*   **Detailed Recipe View:** Comprehensive recipe details including cooking time, difficulty, nutritional information, and step-by-step instructions.
*   **Cooking Mode:** A guided, step-by-step cooking experience.
*   **Smart Filtering & Sorting:** Easily find the perfect recipe by filtering based on cooking time, difficulty, cuisine, and dietary restrictions.
*   **Ingredient Management:** View detected ingredients and get substitution suggestions.

---

## Slide 5: User Flow

1.  **Splash & Home:** A welcoming entry point to the app.
2.  **Capture:** The user is prompted to scan ingredients using the camera or gallery.
3.  **AI Processing:** The app provides real-time feedback as it analyzes the image, detects ingredients, and generates recipes.
4.  **Results:** A list of generated recipes is displayed, which can be sorted and filtered.
5.  **Details:** The user can select a recipe to view its full details.
6.  **Cook:** The user can enter a "Cooking Mode" for a guided cooking experience.

---

## Slide 6: Technology Stack

*   **Frontend:** Flutter & Dart
*   **AI & Machine Learning:** Google Gemini API (for multimodal input and text generation)
*   **API Communication:** Dio
*   **UI Libraries:**
    *   `sizer` for responsive design
    *   `cached_network_image` for efficient image loading
    *   `google_fonts` for modern typography
*   **Permissions & Camera:** `permission_handler`, `camera`, `image_picker`

---

## Slide 7: App Architecture

The application follows a clean, feature-based architecture:

*   **`lib/`**
    *   **`presentation/`**: Contains all the UI screens, each with its own widgets.
        *   `home_screen/`
        *   `camera_capture_screen/`
        *   `ai_processing_screen/`
        *   `recipe_results_screen/`
        *   `recipe_detail_screen/`
    *   **`services/`**: Handles business logic and external API communication.
        *   `food_recognition_service.dart`: Core service for interacting with the Gemini API.
        *   `gemini_client.dart`: A dedicated client for Gemini API calls.
        *   `gemini_service.dart`: Dio setup and API key management.
    *   **`widgets/`**: A collection of reusable custom widgets (`CustomIconWidget`, `CustomImageWidget`, etc.).
    *   **`routes/`**: Defines app navigation.
    *   **`theme/`**: Centralized theme and styling.
    *   **`core/`**: Core utilities like `app_export.dart`.

---

## Slide 8: Future Enhancements

*   **Shopping List Integration:** Automatically add missing ingredients to a shopping list.
*   **User Accounts & Favorites:** Allow users to create accounts, save favorite recipes, and view their cooking history.
*   **Pantry Tracking:** Let users maintain a digital pantry of their ingredients.
*   **Video Instructions:** Integrate video tutorials for recipes.
*   **Social Sharing:** Enhanced sharing capabilities for recipes and cooking achievements.
*   **Offline Mode:** Provide limited functionality when the user is offline.

---

## Slide 9: Q&A

**Thank you!**

**Any questions?**

