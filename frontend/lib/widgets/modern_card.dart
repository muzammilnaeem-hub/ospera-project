import 'package:flutter/material.dart';
import '../constants.dart';

class ModernCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color backgroundColor;
  final double borderRadius;
  final BoxBorder? border;

  const ModernCard({
    Key? key,
    required this.child,
    this.padding = const EdgeInsets.all(kSpacingL),
    this.onTap,
    this.backgroundColor = kSurface,
    this.borderRadius = kBorderRadiusMedium,
    this.border,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final card = Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border ?? Border.all(color: kBorder, width: 1),
        boxShadow: [kShadowSmall],
      ),
      child: Padding(padding: padding, child: child),
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: card);
    }

    return card;
  }
}

class ModernStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? iconColor;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  const ModernStatCard({
    Key? key,
    required this.label,
    required this.value,
    required this.icon,
    this.iconColor,
    this.backgroundColor,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      onTap: onTap,
      backgroundColor: backgroundColor ?? kSurfaceVariant,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: kTextSecondary,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: kSpacingM),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: kTextPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: (iconColor ?? kPrimary).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(kBorderRadiusLarge),
                ),
                child: Icon(icon, color: iconColor ?? kPrimary, size: 28),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ModernMenuCard extends StatefulWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;
  final bool showArrow;

  const ModernMenuCard({
    Key? key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.onTap,
    this.iconColor,
    this.showArrow = true,
  }) : super(key: key);

  @override
  State<ModernMenuCard> createState() => _ModernMenuCardState();
}

class _ModernMenuCardState extends State<ModernMenuCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: _isHovered ? kSurfaceHover : kSurface,
            borderRadius: BorderRadius.circular(kBorderRadiusMedium),
            border: Border.all(
              color: _isHovered ? kPrimary : kBorder,
              width: _isHovered ? 1.5 : 1,
            ),
            boxShadow: _isHovered ? [kShadowMedium] : [kShadowSmall],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: kSpacingL,
              vertical: kSpacingL,
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: (widget.iconColor ?? kPrimary).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(kBorderRadiusMedium),
                  ),
                  child: Icon(
                    widget.icon,
                    color: widget.iconColor ?? kPrimary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: kSpacingL),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: kTextPrimary,
                        ),
                      ),
                      if (widget.subtitle != null) ...[
                        const SizedBox(height: kSpacingXS),
                        Text(
                          widget.subtitle!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: kTextSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.showArrow) ...[
                  const SizedBox(width: kSpacingL),
                  Icon(Icons.arrow_forward_ios, color: kTextTertiary, size: 16),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
