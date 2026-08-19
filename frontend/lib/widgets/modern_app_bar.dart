import 'package:flutter/material.dart';
import '../constants.dart';
import 'modern_button.dart';

class ModernAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;
  final bool showBackButton;
  final Color backgroundColor;
  final Color textColor;

  const ModernAppBar({
    Key? key,
    required this.title,
    this.onBackPressed,
    this.actions,
    this.showBackButton = true,
    this.backgroundColor = kSurface,
    this.textColor = kTextPrimary,
  }) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(bottom: BorderSide(color: kBorder, width: 1)),
        boxShadow: [kShadowSmall],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: kSpacingL,
            vertical: kSpacingM,
          ),
          child: Row(
            children: [
              if (showBackButton) ...[
                GestureDetector(
                  onTap: onBackPressed ?? () => Navigator.pop(context),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: kSurfaceVariant,
                      borderRadius: BorderRadius.circular(kBorderRadiusMedium),
                    ),
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      color: textColor,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: kSpacingL),
              ],
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              if (actions != null) ...[...actions!],
            ],
          ),
        ),
      ),
    );
  }
}

class ModernBottomNavBar extends StatefulWidget {
  final int selectedIndex;
  final List<BottomNavItem> items;
  final void Function(int) onTap;

  const ModernBottomNavBar({
    Key? key,
    required this.selectedIndex,
    required this.items,
    required this.onTap,
  }) : super(key: key);

  @override
  State<ModernBottomNavBar> createState() => _ModernBottomNavBarState();
}

class BottomNavItem {
  final String label;
  final IconData icon;
  final Color? activeColor;

  BottomNavItem({required this.label, required this.icon, this.activeColor});
}

class _ModernBottomNavBarState extends State<ModernBottomNavBar> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        border: Border(top: BorderSide(color: kBorder, width: 1)),
        boxShadow: [kShadowMedium],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: kSpacingM,
            vertical: kSpacingM,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(widget.items.length, (index) {
              final item = widget.items[index];
              final isSelected = index == widget.selectedIndex;
              final itemColor = item.activeColor ?? kPrimary;

              return GestureDetector(
                onTap: () => widget.onTap(index),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(kSpacingM),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? itemColor.withOpacity(0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(
                          kBorderRadiusMedium,
                        ),
                      ),
                      child: Icon(
                        item.icon,
                        color: isSelected ? itemColor : kTextTertiary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: kSpacingXS),
                    Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: isSelected ? itemColor : kTextTertiary,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class ModernAlertDialog extends StatelessWidget {
  final String title;
  final String message;
  final String? primaryButtonLabel;
  final String? secondaryButtonLabel;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;
  final IconData? icon;
  final Color? iconColor;

  const ModernAlertDialog({
    Key? key,
    required this.title,
    required this.message,
    this.primaryButtonLabel = 'OK',
    this.secondaryButtonLabel,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
    this.icon,
    this.iconColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kBorderRadiusLarge),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: kSurface,
          borderRadius: BorderRadius.circular(kBorderRadiusLarge),
          boxShadow: [kShadowLarge],
        ),
        child: Padding(
          padding: const EdgeInsets.all(kSpacingXL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: (iconColor ?? kPrimary).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(kBorderRadiusLarge),
                  ),
                  child: Icon(icon, color: iconColor ?? kPrimary, size: 32),
                ),
                const SizedBox(height: kSpacingL),
              ],
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: kSpacingM),
              Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: kTextSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: kSpacingXL),
              Row(
                children: [
                  if (secondaryButtonLabel != null) ...[
                    Expanded(
                      child: ModernButton(
                        label: secondaryButtonLabel!,
                        onPressed: () {
                          onSecondaryPressed?.call();
                          Navigator.pop(context);
                        },
                        variant: ButtonVariant.secondary,
                        isFullWidth: true,
                      ),
                    ),
                    const SizedBox(width: kSpacingL),
                  ],
                  Expanded(
                    child: ModernButton(
                      label: primaryButtonLabel ?? 'OK',
                      onPressed: () {
                        onPrimaryPressed?.call();
                        Navigator.pop(context);
                      },
                      isFullWidth: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Import this at the top: import 'modern_button.dart';
