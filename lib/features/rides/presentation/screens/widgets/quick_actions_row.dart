import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/quick_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class QuickActionsRow extends StatelessWidget {
  final VoidCallback onRideTap;

  const QuickActionsRow({super.key, required this.onRideTap});

  void _showComingSoon(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Row(
          children: [
            Icon(Icons.hourglass_top_rounded, color: Colors.white, size: 18.r),
            SizedBox(width: 10.w),
            Text(l10n.comingSoon,
                style: TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14.sp)),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 100.h),
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r)),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 128.h,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        scrollDirection: Axis.horizontal,
        children: [
          QuickAction(
            icon: Icons.electric_rickshaw_rounded,
            label: 'DARB Ride',
            subtitle: l10n.fastAndReliable,
            onTap: onRideTap,
          ),
          SizedBox(width: 14.w),
          QuickAction(
            icon: Icons.delivery_dining_rounded,
            label: 'DARB Delivery',
            subtitle: l10n.sendAndReceive,
            comingSoon: true,
            onTap: () => _showComingSoon(context),
          ),
          SizedBox(width: 14.w),
          QuickAction(
            icon: Icons.schedule_rounded,
            label: l10n.bookAhead,
            subtitle: l10n.bookAhead,
            comingSoon: true,
            onTap: () => _showComingSoon(context),
          ),
        ],
      ),
    );
  }
}
