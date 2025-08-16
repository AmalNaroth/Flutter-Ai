import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CameraControlsWidget extends StatefulWidget {
  final VoidCallback? onCapturePressed;
  final VoidCallback? onGalleryPressed;
  final VoidCallback? onFlipCamera;
  final String? lastImagePath;

  const CameraControlsWidget({
    Key? key,
    this.onCapturePressed,
    this.onGalleryPressed,
    this.onFlipCamera,
    this.lastImagePath,
  }) : super(key: key);

  @override
  State<CameraControlsWidget> createState() => _CameraControlsWidgetState();
}

class _CameraControlsWidgetState extends State<CameraControlsWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _captureAnimationController;
  late Animation<double> _captureScaleAnimation;
  bool _isCapturing = false;

  @override
  void initState() {
    super.initState();
    _captureAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _captureScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(
      parent: _captureAnimationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _captureAnimationController.dispose();
    super.dispose();
  }

  void _handleCapture() async {
    if (_isCapturing) return;

    setState(() => _isCapturing = true);

    // Haptic feedback
    HapticFeedback.mediumImpact();

    // Animate capture button
    await _captureAnimationController.forward();
    await _captureAnimationController.reverse();

    // Call the capture function
    widget.onCapturePressed?.call();

    setState(() => _isCapturing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 20.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.6),
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Gallery button with last image thumbnail
              GestureDetector(
                onTap: widget.onGalleryPressed,
                child: Container(
                  width: 15.w,
                  height: 15.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: widget.lastImagePath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: CustomImageWidget(
                            imageUrl: widget.lastImagePath!,
                            width: 15.w,
                            height: 15.w,
                            fit: BoxFit.cover,
                          ),
                        )
                      : Center(
                          child: CustomIconWidget(
                            iconName: 'photo_library',
                            color: Colors.white,
                            size: 8.w,
                          ),
                        ),
                ),
              ),

              // Capture button
              GestureDetector(
                onTap: _handleCapture,
                child: AnimatedBuilder(
                  animation: _captureScaleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _captureScaleAnimation.value,
                      child: Container(
                        width: 20.w,
                        height: 20.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.lightTheme.colorScheme.primary,
                            width: 4,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: _isCapturing
                            ? Center(
                                child: SizedBox(
                                  width: 6.w,
                                  height: 6.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      AppTheme.lightTheme.colorScheme.primary,
                                    ),
                                  ),
                                ),
                              )
                            : Center(
                                child: Container(
                                  width: 12.w,
                                  height: 12.w,
                                  decoration: BoxDecoration(
                                    color:
                                        AppTheme.lightTheme.colorScheme.primary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                      ),
                    );
                  },
                ),
              ),

              // Camera flip button
              // GestureDetector(
              //   onTap: widget.onFlipCamera,
              //   child: Container(
              //     width: 15.w,
              //     height: 15.w,
              //     decoration: BoxDecoration(
              //       color: Colors.white.withValues(alpha: 0.2),
              //       borderRadius: BorderRadius.circular(12),
              //       border: Border.all(
              //         color: Colors.white.withValues(alpha: 0.3),
              //         width: 1,
              //       ),
              //     ),
              //     child: Center(
              //       child: CustomIconWidget(
              //         iconName: 'flip_camera_ios',
              //         color: Colors.white,
              //         size: 8.w,
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
