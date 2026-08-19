import 'package:flutter/material.dart';
import '../constants.dart';

class ModernButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isEnabled;
  final ButtonVariant variant;
  final double? width;
  final double height;
  final IconData? icon;
  final bool isFullWidth;

  const ModernButton({
    Key? key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.variant = ButtonVariant.primary,
    this.width,
    this.height = 48,
    this.icon,
    this.isFullWidth = false,
  }) : super(key: key);

  @override
  State<ModernButton> createState() => _ModernButtonState();
}

enum ButtonVariant { primary, secondary, success, danger, outline }

class _ModernButtonState extends State<ModernButton> {
  bool _isPressed = false;

  Color _getBackgroundColor() {
    if (!widget.isEnabled) {
      return kSecondaryLight;
    }

    switch (widget.variant) {
      case ButtonVariant.primary:
        return _isPressed ? kPrimaryDark : kPrimary;
      case ButtonVariant.secondary:
        return _isPressed ? kSecondaryDark : kSecondary;
      case ButtonVariant.success:
        return _isPressed ? Color(0xFF059669) : kSuccess;
      case ButtonVariant.danger:
        return _isPressed ? Color(0xFFB91C1C) : kErrorText;
      case ButtonVariant.outline:
        return Colors.transparent;
    }
  }

  Color _getTextColor() {
    if (widget.variant == ButtonVariant.outline) {
      return !widget.isEnabled ? kTextTertiary : kPrimary;
    }
    return !widget.isEnabled ? kTextTertiary : Colors.white;
  }

  Color _getBorderColor() {
    if (widget.variant != ButtonVariant.outline) return Colors.transparent;
    return !widget.isEnabled ? kBorder : kPrimary;
  }

  @override
  Widget build(BuildContext context) {
    final buttonWidth = widget.isFullWidth ? double.infinity : widget.width;

    return GestureDetector(
      onTapDown: widget.isEnabled
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: widget.isEnabled
          ? (_) => setState(() => _isPressed = false)
          : null,
      onTapCancel: widget.isEnabled
          ? () => setState(() => _isPressed = false)
          : null,
      onTap: widget.isEnabled && !widget.isLoading ? widget.onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        transform: widget.isEnabled && _isPressed
            ? Matrix4.diagonal3Values(0.97, 0.97, 1.0)
            : Matrix4.identity(),
        child: Container(
          width: buttonWidth,
          height: widget.height,
          decoration: BoxDecoration(
            color: _getBackgroundColor(),
            border: Border.all(color: _getBorderColor(), width: 1.5),
            borderRadius: BorderRadius.circular(kBorderRadiusMedium),
            boxShadow: widget.isEnabled && !_isPressed ? [kShadowSmall] : [],
          ),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getTextColor(),
                      ),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.icon != null) ...[
                        Icon(widget.icon, color: _getTextColor(), size: 20),
                        const SizedBox(width: kSpacingM),
                      ],
                      Text(
                        widget.label,
                        style: TextStyle(
                          color: _getTextColor(),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class ModernTextButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isEnabled;
  final IconData? icon;

  const ModernTextButton({
    Key? key,
    required this.label,
    required this.onPressed,
    this.isEnabled = true,
    this.icon,
  }) : super(key: key);

  @override
  State<ModernTextButton> createState() => _ModernTextButtonState();
}

class _ModernTextButtonState extends State<ModernTextButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.isEnabled ? widget.onPressed : null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.icon != null) ...[
              Icon(
                widget.icon,
                color: !widget.isEnabled
                    ? kTextTertiary
                    : (_isHovered ? kPrimaryDark : kPrimary),
                size: 18,
              ),
              const SizedBox(width: kSpacingM),
            ],
            Text(
              widget.label,
              style: TextStyle(
                color: !widget.isEnabled
                    ? kTextTertiary
                    : (_isHovered ? kPrimaryDark : kPrimary),
                fontSize: 14,
                fontWeight: FontWeight.w600,
                decoration: _isHovered ? TextDecoration.underline : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
