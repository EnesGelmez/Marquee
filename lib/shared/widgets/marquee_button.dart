import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/extensions.dart';

// Primary filled button with haptic + pressed shadow animation.
class MarqueeButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  final bool isLoading;
  final bool isDestructive;

  const MarqueeButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading    = false,
    this.isDestructive= false,
  });

  @override
  State<MarqueeButton> createState() => _MarqueeButtonState();
}

class _MarqueeButtonState extends State<MarqueeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.isDestructive
        ? const Color(0xFFE47070)
        : context.accentColor;

    return GestureDetector(
      onTapDown:   (_) => _ctrl.forward(),
      onTapUp:     (_) { _ctrl.reverse(); _onTap(); },
      onTapCancel: ()  => _ctrl.reverse(),
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          height:     52,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x3l),
          decoration: BoxDecoration(
            color:        color,
            borderRadius: AppRadius.buttonRadius,
            boxShadow:    widget.onPressed != null
                ? AppShadows.floating(color)
                : [],
          ),
          child: Row(
            mainAxisSize:     MainAxisSize.min,
            mainAxisAlignment:MainAxisAlignment.center,
            children: [
              if (widget.isLoading)
                SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color:       Colors.white,
                  ),
                )
              else ...[
                if (widget.icon != null) ...[
                  IconTheme(
                    data: const IconThemeData(color: Colors.white, size: 18),
                    child: widget.icon!,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Text(
                  widget.label,
                  style: AppTypography.labelLarge(color: Colors.white),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _onTap() {
    if (widget.onPressed == null || widget.isLoading) return;
    HapticFeedback.lightImpact();
    widget.onPressed!();
  }
}
