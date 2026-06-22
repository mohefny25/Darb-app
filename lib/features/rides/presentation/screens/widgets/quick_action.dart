import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final bool comingSoon;

  const QuickAction({
    super.key,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.comingSoon = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 140.w,
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: comingSoon
                  ? AppColors.card.withValues(alpha: 0.7)
                  : AppColors.card,
              borderRadius: BorderRadius.circular(18.r),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 12.r,
                  offset: Offset(0, 4.h),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44.r,
                  height: 44.r,
                  decoration: BoxDecoration(
                    color: comingSoon
                        ? AppColors.border
                        : AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(icon,
                      color: comingSoon
                          ? AppColors.textSecondary
                          : AppColors.primary,
                      size: 24.r),
                ),
                SizedBox(height: 10.h),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: comingSoon
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Text(
                  comingSoon ? l10n.comingSoon : subtitle,
                  style: TextStyle(
                      fontSize: 11.sp,
                      color: comingSoon
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      fontWeight: comingSoon
                          ? FontWeight.w600
                          : FontWeight.normal),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
