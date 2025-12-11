import 'package:flutter/material.dart';
import '../config/theme.dart';

/// Global SnackBar configuration and helper methods
class AppSnackBar {
  // Default durations
  static const Duration shortDuration = Duration(seconds: 2);
  static const Duration normalDuration = Duration(seconds: 3);
  static const Duration longDuration = Duration(seconds: 5);

  /// Show a success SnackBar (green background)
  static void showSuccess(BuildContext context, String message) {
    _show(
      context,
      message: message,
      backgroundColor: AppColors.success,
      icon: Icons.check_circle_rounded,
      duration: shortDuration,
    );
  }

  /// Show an error SnackBar (red background)
  static void showError(BuildContext context, String message) {
    _show(
      context,
      message: message,
      backgroundColor: AppColors.error,
      icon: Icons.error_rounded,
      duration: normalDuration,
    );
  }

  /// Show an info SnackBar (blue background)
  static void showInfo(BuildContext context, String message) {
    _show(
      context,
      message: message,
      backgroundColor: AppColors.info,
      icon: Icons.info_rounded,
      duration: shortDuration,
    );
  }

  /// Show a warning SnackBar (orange background)
  static void showWarning(BuildContext context, String message) {
    _show(
      context,
      message: message,
      backgroundColor: AppColors.warning,
      icon: Icons.warning_rounded,
      duration: normalDuration,
    );
  }

  /// Show a neutral SnackBar (uses theme default)
  static void show(BuildContext context, String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: shortDuration,
      ),
    );
  }

  /// Internal method to show styled SnackBars
  static void _show(
    BuildContext context, {
    required String message,
    required Color backgroundColor,
    required IconData icon,
    required Duration duration,
  }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
}
