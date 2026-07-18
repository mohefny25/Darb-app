import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/features/rides/data/models/ride_model.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/route_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class RideHistoryItem extends StatelessWidget {
  final RideModel ride;

  const RideHistoryItem({super.key, required this.ride});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCompleted = ride.status == 'completed';
    final isCancelled = ride.status == 'cancelled';
    final statusColor = isCompleted
        ? AppColors.success
        : isCancelled
            ? AppColors.error
            : AppColors.warning;
    final statusLabel = isCompleted
        ? l10n.statusCompleted
        : isCancelled
            ? l10n.statusCancelled
            : l10n.statusInProgress;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
              color: AppColors.shadow,
              blurRadius: 8.r,
              offset: Offset(0, 2.h)),
        ],
      ),
      padding: EdgeInsets.all(16.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40.r,
                height: 40.r,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.electric_rickshaw_rounded,
                    color: AppColors.primary, size: 20.r),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ride',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.sp,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (ride.createdAt != null)
                      Text(
                        DateFormat('MMM d, y • hh:mm a')
                            .format(ride.createdAt!),
                        style: TextStyle(
                            fontSize: 12.sp, color: AppColors.textSecondary),
                      ),
                  ],
                ),
              ),
              Text(
                'EGP ${ride.price.toStringAsFixed(2)}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16.sp,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          RouteRow(
            icon: Icons.my_location_rounded,
            text: ride.pickupAddress,
            color: AppColors.primary,
          ),
          SizedBox(height: 4.h),
          RouteRow(
            icon: Icons.location_on_rounded,
            text: ride.destinationAddress,
            color: AppColors.error,
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8.r,
                      height: 8.r,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      statusLabel,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (isCompleted)
                TextButton.icon(
                  onPressed: () {},
                  icon: Icon(Icons.receipt_rounded, size: 16.r),
                  label: Text(l10n.rideDetails),
                  style: TextButton.styleFrom(
                    padding:
                        EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  ),
                ),
              if (isCancelled)
                TextButton.icon(
                  onPressed: () {},
                  icon: Icon(Icons.help_outline_rounded, size: 16.r),
                  label: const Text('Help'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
