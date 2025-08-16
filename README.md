# FoodScan Recipe - AI-Powered Recipe Generator

A Flutter mobile app that uses Google Gemini AI to detect food ingredients from photos and generate personalized recipes with calorie estimates.

## Features

- 📸 **Camera Integration**: Capture photos or select from gallery
- 🤖 **AI-Powered Detection**: Use Google Gemini API for ingredient recognition
- 🍳 **Recipe Generation**: Get personalized recipes based on detected ingredients
- 📊 **Calorie Estimation**: View nutritional information for each recipe
- 🔄 **Real-time Processing**: Smooth animated UI during AI analysis
- 🌐 **Cross-Platform**: Works on iOS, Android, and Web
- 🛡️ **Error Handling**: Robust network and API error management

## Setup Instructions

### 1. Get Gemini API Key

Visit [Google AI Studio](https://aistudio.google.com/app/apikey) to create your free Gemini API key.

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Run the Application

**With API Key (Recommended):**
```bash
flutter run --dart-define=GEMINI_API_KEY=your_actual_gemini_api_key_here
```

**Without API Key (Fallback Mode):**
```bash
flutter run
```

**For Web:**
```bash
flutter run -d chrome --dart-define=GEMINI_API_KEY=your_actual_gemini_api_key_here
```

**For Release Build:**
```bash
flutter build apk --release --dart-define=GEMINI_API_KEY=your_actual_gemini_api_key_here
```

## How It Works

1. **Capture/Select Image**: Use the camera to capture ingredient photos or select from gallery
2. **AI Analysis**: Gemini AI analyzes the image to detect ingredients with confidence scores
3. **Recipe Generation**: AI generates multiple recipe suggestions based on detected ingredients
4. **Recipe Details**: View detailed instructions, nutritional info, and cooking time
5. **Smart Filtering**: Filter recipes by cooking time, difficulty, cuisine, and dietary preferences

## Architecture

```
lib/
├── core/                 # Core utilities and exports
├── services/            # Gemini AI integration services
│   ├── gemini_service.dart
│   ├── gemini_client.dart
│   └── food_recognition_service.dart
├── presentation/        # UI screens and widgets
│   ├── camera_capture_screen/
│   ├── ai_processing_screen/
│   ├── recipe_results_screen/
│   └── recipe_detail_screen/
├── widgets/             # Reusable components
└── theme/               # App theming
```

## Key Technologies

- **Flutter 3.6+**: Cross-platform mobile framework
- **Google Gemini AI**: Advanced vision and text generation
- **Camera Plugin**: Real-time camera access
- **Dio HTTP Client**: Robust API communication
- **Sizer**: Responsive design system

## API Integration

The app uses Google's Gemini 1.5 Flash model for:

- **Multimodal Analysis**: Image + text processing for ingredient detection
- **Recipe Generation**: Context-aware recipe suggestions
- **Nutritional Analysis**: Calorie and nutrition estimation

## Error Handling

- **Network Failures**: Graceful fallback to cached/sample data
- **API Limits**: User-friendly error messages
- **Camera Issues**: Permission handling and alternative options
- **Invalid Images**: Guidance for better photo capture

## Performance Features

- **Offline Capability**: Basic functionality without internet
- **Image Optimization**: Automatic compression for API efficiency
- **Caching**: Smart caching of API responses
- **Animation**: Smooth loading states and transitions

## Development Notes

### Environment Variables
Store your API key securely using `--dart-define` flag. Never commit API keys to version control.

### Platform Considerations
- **Web**: Limited camera features (no flash/zoom)
- **iOS**: Requires camera permissions in Info.plist
- **Android**: Requires camera permissions in AndroidManifest.xml

### Testing
```bash
# Run tests
flutter test

# Run integration tests
flutter drive --target=test_driver/app.dart
```

## Contributing

1. Fork the repository
2. Create your feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For issues and questions:
- Check the GitHub Issues page
- Review Gemini API documentation
- Flutter documentation and community resources