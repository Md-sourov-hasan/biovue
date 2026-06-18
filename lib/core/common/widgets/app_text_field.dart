import 'package:biovue/core/utils/constants/colors.dart';
import 'package:biovue/core/utils/constants/app_texts.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class AppTextField extends StatefulWidget {
  final String hint;
  final IconData? prefixIcon;
  final bool obscureText;
  final Widget? suffix;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final bool enabled;

  const AppTextField({
    super.key,
    required this.hint,
    this.prefixIcon,
    this.obscureText = false,
    this.suffix,
    this.controller,
    this.keyboardType,
    this.onChanged,
    this.enabled = true,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final TextEditingController _internalController;
  bool _useInternalController = false;

  @override
  void initState() {
    super.initState();
    _internalController = TextEditingController();
    _initializeController();
  }

  void _initializeController() {
    if (widget.controller != null) {
      // Check if the provided controller is usable
      try {
        final isDead = !_isUsable(widget.controller!);
        if (isDead) {
          _internalController.text = '';
          _useInternalController = true;
        } else {
          _useInternalController = false;
        }
      } catch (e) {
        // If any error occurs, use internal controller
        _internalController.text = '';
        _useInternalController = true;
      }
    } else {
      _useInternalController = true;
    }
  }

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      _initializeController();
    }
  }

  @override
  void dispose() {
    _internalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provided = widget.controller;
    final bool isUsable = provided != null ? _isUsable(provided) : false;
    final controller =
        (_useInternalController || !isUsable) ? _internalController : provided;

    return TextField(
      controller: controller,
      keyboardType: widget.keyboardType,
      onChanged: widget.onChanged,
      obscureText: widget.obscureText,
      enabled: widget.enabled,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surfaceLight.withValues(alpha: 0.35),
        hintText: widget.hint,
        hintStyle: AppTextStyles.body.copyWith(
          color: AppColors.textSecondary,
        ),
        prefixIcon: widget.prefixIcon == null
            ? null
            : Icon(widget.prefixIcon, color: AppColors.textSecondary, size: 20),
        suffixIcon: widget.suffix,
        contentPadding: EdgeInsets.symmetric(vertical: 1.6.h),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: AppColors.primarybutton,
            width: 1.4,
          ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  bool _isUsable(TextEditingController controller) {
    try {
      void listener() {}
      controller.addListener(listener);
      controller.removeListener(listener);
      return true;
    } catch (_) {
      return false;
    }
  }
}
