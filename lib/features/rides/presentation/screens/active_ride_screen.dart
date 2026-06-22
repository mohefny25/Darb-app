import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/constants/images.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/routes/route_paths.dart';
import 'package:darp_app/features/rides/data/models/ride_model.dart';
import 'package:darp_app/features/rides/data/repo/ride_repo_impl.dart';
import 'package:darp_app/features/rides/presentation/cubit/ride_cubit/ride_cubit.dart';
import 'package:darp_app/features/rides/presentation/cubit/ride_cubit/ride_states.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/action_button.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/map_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class ActiveRideScreen extends StatefulWidget {
  final String rideId;

  const ActiveRideScreen({super.key, required this.rideId});

  @override
  State<ActiveRideScreen> createState() => _ActiveRideScreenState();
}

class _ActiveRideScreenState extends State<ActiveRideScreen> {
  RideModel? _ride;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => RideCubit(RideRepoImpl())..getActiveRide(),
      child: BlocConsumer<RideCubit, RideState>(
        listener: (context, state) {
          if (state is ActiveRideSuccessState && state.ride != null) {
            setState(() => _ride = state.ride);
          } else if (state is CancelRideSuccessState) {
            context.go(RoutePaths.home);
          } else if (state is CompleteRideSuccessState) {
            context.go(
              RoutePaths.tripCompleted,
              extra: {
                'rideId': _ride?.id ?? widget.rideId,
                'driverId': _ride?.driverId ?? '',
                'driverName': _ride?.driverName.isNotEmpty == true
                    ? _ride!.driverName
                    : l10n.driver,
                'fare': _ride?.price ?? 0.0,
              },
            );
          } else if (state is CompleteRideErrorState) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r)),
              ));
          }
        },
        builder: (context, state) {
          final fare = _ride?.price ?? 0.0;
          final driverName = _ride?.driverName.isNotEmpty == true
              ? _ride!.driverName
              : l10n.driver;

          return Scaffold(
            body: Stack(
              children: [
                // Map placeholder
                Container(
                  color: const Color(0xFFE8EAF0),
                  child: Center(
                    child: Icon(Icons.map_rounded,
                        size: 120.r, color: const Color(0xFFBEC3D0)),
                  ),
                ),

                // Top bar
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 16.w, vertical: 8.h),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                    color: AppColors.shadow, blurRadius: 8.r),
                              ],
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.arrow_back_rounded),
                              onPressed: () => context.pop(),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Image.asset(AppImages.img, height: 22.h),
                          const Spacer(),
                          Container(
                            width: 40.r,
                            height: 40.r,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.border),
                              color: AppColors.card,
                            ),
                            child: Icon(Icons.person_rounded,
                                color: AppColors.textSecondary, size: 20.r),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Zoom controls
                Positioned(
                  right: 16,
                  bottom: 480,
                  child: Column(
                    children: [
                      MapButton(icon: Icons.add, onTap: () {}),
                      SizedBox(height: 8.h),
                      MapButton(icon: Icons.remove, onTap: () {}),
                    ],
                  ),
                ),

                // Bottom tray
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(24.r)),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.shadow,
                          blurRadius: 20.r,
                          offset: Offset(0, -4.h),
                        ),
                      ],
                    ),
                    padding:
                        EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 32.h),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40.w,
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                        SizedBox(height: 20.h),

                        // Status & ETA
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 10.r,
                                      height: 10.r,
                                      decoration: const BoxDecoration(
                                        color: AppColors.success,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      l10n.onTheWay,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  '${l10n.arrivingIn} 5 mins',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall,
                                ),
                              ],
                            ),
                            const Spacer(),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10.w, vertical: 5.h),
                              decoration: BoxDecoration(
                                color: AppColors.error.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(
                                l10n.liveTracking,
                                style: TextStyle(
                                  color: AppColors.error,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 20.h),
                        const Divider(),
                        SizedBox(height: 16.h),

                        // Driver info
                        Row(
                          children: [
                            Container(
                              width: 56.r,
                              height: 56.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.border,
                                border: Border.all(
                                    color: AppColors.primary, width: 2),
                              ),
                              child: Icon(Icons.person_rounded,
                                  color: AppColors.textSecondary,
                                  size: 28.r),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    driverName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16.sp,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    'Toyota Camry',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                Icon(Icons.star_rounded,
                                    color: AppColors.primary, size: 16.r),
                                Text(
                                  '4.9',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13.sp,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        SizedBox(height: 20.h),

                        // Actions
                        Row(
                          children: [
                            Expanded(
                              child: ActionButton(
                                icon: Icons.message_rounded,
                                label: l10n.message,
                                onTap: () => context.push(RoutePaths.chat,
                                    extra: {
                                      'rideId': widget.rideId,
                                      'driverName': driverName,
                                    }),
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: ActionButton(
                                icon: Icons.phone_rounded,
                                label: l10n.call,
                                onTap: () {},
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 16.h),

                        // Payment + cancel + end trip
                        Row(
                          children: [
                            Container(
                              width: 36.r,
                              height: 36.r,
                              decoration: BoxDecoration(
                                color:
                                    AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Icon(Icons.payment_rounded,
                                  color: AppColors.primary, size: 18.r),
                            ),
                            SizedBox(width: 10.w),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.payment,
                                    style: TextStyle(
                                        fontSize: 12.sp,
                                        color: AppColors.textSecondary)),
                                Text(
                                  'EGP ${fare.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 16.sp,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            if (state is CompleteRideLoadingState ||
                                state is CancelRideLoadingState)
                              SizedBox(
                                width: 20.r,
                                height: 20.r,
                                child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary),
                              )
                            else
                              Row(
                                children: [
                                  TextButton.icon(
                                    onPressed: () => context
                                        .read<RideCubit>()
                                        .cancelRide(widget.rideId),
                                    icon: Icon(Icons.cancel_rounded,
                                        size: 18.r),
                                    label: Text(l10n.cancelRide),
                                    style: TextButton.styleFrom(
                                        foregroundColor: AppColors.error),
                                  ),
                                  SizedBox(width: 8.w),
                                  TextButton.icon(
                                    onPressed: () => context
                                        .read<RideCubit>()
                                        .completeRide(widget.rideId),
                                    icon: Icon(Icons.check_circle_rounded,
                                        size: 18.r),
                                    label: Text(l10n.endTrip),
                                    style: TextButton.styleFrom(
                                        foregroundColor: AppColors.success),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
