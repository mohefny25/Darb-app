import 'package:darp_app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LocationTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final bool isPlaceholder;
  final bool isLoading;
  final VoidCallback onTap;
  final VoidCallback? onConfirm;

  const LocationTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
    this.isPlaceholder = false,
    this.isLoading = false,
    this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20.r),
          SizedBox(width: 14.w),
          Expanded(
            child: isLoading
                ? SizedBox(
                    height: 14.h,
                    child: const LinearProgressIndicator(
                        color: AppColors.primary, minHeight: 2),
                  )
                : Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight:
                          isPlaceholder ? FontWeight.w400 : FontWeight.w600,
                      color: isPlaceholder
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                    ),
                  ),
          ),
          // if (onConfirm != null)
          //   GestureDetector(
          //     onTap: onConfirm,
          //     child: Container(
          //       padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
          //       decoration: BoxDecoration(
          //         color: AppColors.primary,
          //         borderRadius: BorderRadius.circular(12.r),
          //       ),
          //       child: Icon(Icons.arrow_forward_rounded,
          //           color: Colors.white, size: 16.r),
          //     ),
          //   ),
        ],
      ),
    );
  }
}
