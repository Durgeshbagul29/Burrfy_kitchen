import 'package:flutter/material.dart';

import 'package:burrfy_kitchen/core/utils/constants/colors.dart';
import 'header_pill_button.dart';

class KitchenTogglePill extends StatelessWidget {
  const KitchenTogglePill({
    super.key,
    required this.isOpen,
    required this.backgroundColor,
    required this.shadowColor,
    required this.textColor,
    required this.onTap,
  });

  final bool isOpen;
  final Color backgroundColor;
  final Color shadowColor;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final activeColor = isOpen ? AppColors.success : AppColors.error;

    return HeaderPillButton(
      backgroundColor: backgroundColor,
      shadowColor: shadowColor,
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            width: 32,
            height: 18,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: activeColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOut,
              alignment: isOpen ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                width: 14,
                height: 14,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isOpen ? 'Open' : 'Closed',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
