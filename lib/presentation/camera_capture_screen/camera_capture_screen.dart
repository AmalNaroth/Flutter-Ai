import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../theme/app_theme.dart';
import './widgets/camera_controls_widget.dart';
import './widgets/camera_overlay_widget.dart';
import './widgets/focus_indicator_widget.dart';
import './widgets/ingredient_detection_frame_widget.dart';
import './widgets/quick_tips_overlay_widget.dart';

class CameraCaptureScreen extends StatefulWidget {
  const CameraCaptureScreen({Key? key}) : super(key: key);

  @override
  State<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends State<CameraCaptureScreen>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _isFlashOn = false;
  bool _showQuickTips = false;
  String? _lastImagePath;
  Offset? _focusPoint;
  bool _showFocusIndicator = false;
  final ImagePicker _imagePicker = ImagePicker();
  bool _isInitializing = false;
  String _initializationError = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeController();
    super.dispose();
  }

  void _disposeController() {
    _cameraController?.dispose();
    _cameraController = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _cameraController;

    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      _disposeController();
      setState(() {
        _isCameraInitialized = false;
      });
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true;
    
    final status = await Permission.camera.status;
    if (status.isGranted) return true;
    
    final result = await Permission.camera.request();
    return result.isGranted;
  }

  Future<void> _initializeCamera() async {
    if (_isInitializing) return;
    
    setState(() {
      _isInitializing = true;
      _initializationError = '';
      _isCameraInitialized = false;
    });

    try {
      debugPrint('Starting camera initialization...');
      
      if (!await _requestCameraPermission()) {
        setState(() {
          _initializationError = 'Camera permission denied';
          _isInitializing = false;
        });
        _showPermissionDialog();
        return;
      }

      _cameras = await availableCameras();
      debugPrint('Available cameras: ${_cameras.length}');
      
      if (_cameras.isEmpty) {
        setState(() {
          _initializationError = 'No cameras available';
          _isInitializing = false;
        });
        _showNoCameraDialog();
        return;
      }

      // Dispose existing controller
      _disposeController();

      // Select camera based on platform
      final camera = kIsWeb
          ? _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras.first,
            )
          : _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.back,
              orElse: () => _cameras.first,
            );

      debugPrint('Selected camera: ${camera.name}');

      _cameraController = CameraController(
        camera,
        kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg, // Add this for better compatibility
      );

      debugPrint('Initializing camera controller...');
      await _cameraController!.initialize();
      
      // Wait a bit for the camera to fully initialize
      await Future.delayed(const Duration(milliseconds: 100));
      
      debugPrint('Camera initialized, applying settings...');
      await _applySettings();

      if (mounted && _cameraController != null && _cameraController!.value.isInitialized) {
        debugPrint('Camera initialization successful');
        setState(() {
          _isCameraInitialized = true;
          _isInitializing = false;
        });
      } else {
        throw Exception('Camera failed to initialize properly');
      }
    } catch (e) {
      debugPrint('Camera initialization error: $e');
      setState(() {
        _initializationError = e.toString();
        _isInitializing = false;
      });
      _showCameraErrorDialog();
    }
  }

  Future<void> _applySettings() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) return;

    try {
      // Apply settings with error handling
      await _cameraController!.setFocusMode(FocusMode.auto);
      
      if (!kIsWeb) {
        await _cameraController!.setFlashMode(FlashMode.off);
        await _cameraController!.setExposureMode(ExposureMode.auto);
      }
      
      debugPrint('Camera settings applied successfully');
    } catch (e) {
      debugPrint('Settings error: $e');
      // Don't throw here, just log the error
    }
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      _showErrorSnackBar('Camera not ready. Please wait.');
      return;
    }

    try {
      debugPrint('Capturing photo...');
      final XFile photo = await _cameraController!.takePicture();
      
      setState(() {
        _lastImagePath = photo.path;
      });

      debugPrint('Photo captured: ${photo.path}');

      // Navigate to AI processing screen with captured image
      Navigator.pushNamed(
        context,
        '/ai-processing-screen',
        arguments: {'imagePath': photo.path},
      );
    } catch (e) {
      debugPrint('Capture error: $e');
      _showErrorSnackBar('Failed to capture photo. Please try again.');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _lastImagePath = image.path;
        });

        // Navigate to AI processing screen with selected image
        Navigator.pushNamed(
          context,
          '/ai-processing-screen',
          arguments: {'imagePath': image.path},
        );
      }
    } catch (e) {
      debugPrint('Gallery pick error: $e');
      _showErrorSnackBar('Failed to select image from gallery.');
    }
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null || kIsWeb || !_cameraController!.value.isInitialized) return;

    try {
      final newFlashMode = _isFlashOn ? FlashMode.off : FlashMode.torch;
      await _cameraController!.setFlashMode(newFlashMode);
      setState(() {
        _isFlashOn = !_isFlashOn;
      });
    } catch (e) {
      debugPrint('Flash toggle error: $e');
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2 || _isInitializing) return;

    try {
      setState(() {
        _isInitializing = true;
      });

      final currentCamera = _cameraController!.description;
      final newCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection != currentCamera.lensDirection,
        orElse: () => _cameras.first,
      );

      _disposeController();
      
      _cameraController = CameraController(
        newCamera,
        kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _cameraController!.initialize();
      await Future.delayed(const Duration(milliseconds: 100));
      await _applySettings();

      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    } catch (e) {
      debugPrint('Camera flip error: $e');
      setState(() {
        _isInitializing = false;
      });
      _showErrorSnackBar('Failed to switch camera.');
    }
  }

  void _onTapToFocus(TapDownDetails details) async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    
    final Offset localPoint = renderBox.globalToLocal(details.globalPosition);

    setState(() {
      _focusPoint = localPoint;
      _showFocusIndicator = true;
    });

    try {
      final double x = localPoint.dx / renderBox.size.width;
      final double y = localPoint.dy / renderBox.size.height;
      
      // Clamp values to valid range
      final clampedX = x.clamp(0.0, 1.0);
      final clampedY = y.clamp(0.0, 1.0);
      
      await _cameraController!.setFocusPoint(Offset(clampedX, clampedY));
      await _cameraController!.setExposurePoint(Offset(clampedX, clampedY));

      // Hide focus indicator after animation
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          setState(() {
            _showFocusIndicator = false;
          });
        }
      });
    } catch (e) {
      debugPrint('Focus error: $e');
    }
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          'Camera Permission Required',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: Text(
          'This app needs camera access to capture ingredient photos. Please grant permission in settings.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
            child: const Text('Settings'),
          ),
        ],
      ),
    );
  }

  void _showNoCameraDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'No Camera Available',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: Text(
          'No camera was detected on this device.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showCameraErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Camera Error',
          style: AppTheme.lightTheme.textTheme.titleLarge,
        ),
        content: Text(
          _initializationError.isNotEmpty 
            ? 'Camera initialization failed:\n$_initializationError'
            : 'Failed to initialize camera. Please try again.',
          style: AppTheme.lightTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _initializeCamera();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.lightTheme.colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _handleSwipeUp() {
    setState(() {
      _showQuickTips = true;
    });
  }

  Widget _buildCameraPreview() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const SizedBox.shrink();
    }

    // Get the screen size and camera aspect ratio
    final size = MediaQuery.of(context).size;
    final cameraAspectRatio = _cameraController!.value.aspectRatio;
    
    return SizedBox(
      width: size.width,
      height: size.height,
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: size.width,
          height: size.width * cameraAspectRatio,
          child: CameraPreview(_cameraController!),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _isCameraInitialized && _cameraController != null
          ? GestureDetector(
              onTapDown: _onTapToFocus,
              onVerticalDragEnd: (details) {
                if (details.primaryVelocity != null &&
                    details.primaryVelocity! < -500) {
                  _handleSwipeUp();
                }
              },
              child: Stack(
                children: [
                  // Camera preview with proper sizing
                  _buildCameraPreview(),

                  // Top overlay with close and flash buttons
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: CameraOverlayWidget(
                      onClosePressed: () => Navigator.of(context).pop(),
                      onFlashToggle: _toggleFlash,
                      isFlashOn: _isFlashOn,
                    ),
                  ),

                  // Ingredient detection frame
                  const Positioned.fill(
                    child: IngredientDetectionFrameWidget(),
                  ),

                  // Bottom controls
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: CameraControlsWidget(
                      onCapturePressed: _capturePhoto,
                      onGalleryPressed: _pickFromGallery,
                      onFlipCamera: _flipCamera,
                      lastImagePath: _lastImagePath,
                    ),
                  ),

                  // Focus indicator
                  FocusIndicatorWidget(
                    focusPoint: _focusPoint,
                    isVisible: _showFocusIndicator,
                  ),

                  // Quick tips overlay
                  QuickTipsOverlayWidget(
                    isVisible: _showQuickTips,
                    onDismiss: () {
                      setState(() {
                        _showQuickTips = false;
                      });
                    },
                  ),
                ],
              ),
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 15.w,
                    height: 15.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    _initializationError.isNotEmpty 
                        ? 'Camera Error'
                        : 'Initializing Camera...',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  if (_initializationError.isNotEmpty) ...[
                    SizedBox(height: 2.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 5.w),
                      child: Text(
                        _initializationError,
                        textAlign: TextAlign.center,
                        style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    SizedBox(height: 3.h),
                    ElevatedButton(
                      onPressed: _initializeCamera,
                      child: const Text('Retry'),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}