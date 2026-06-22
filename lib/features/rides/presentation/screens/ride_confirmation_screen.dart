import 'dart:math';
import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/routes/route_paths.dart';
import 'package:darp_app/core/widgets/custom_button.dart';
import 'package:darp_app/features/rides/data/repo/ride_repo_impl.dart';
import 'package:darp_app/features/rides/presentation/cubit/ride_cubit/ride_cubit.dart';
import 'package:darp_app/features/rides/presentation/cubit/ride_cubit/ride_states.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/location_row.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/section_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  final dLat = (lat2 - lat1) * pi / 180;
  final dLng = (lng2 - lng1) * pi / 180;
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(lat1 * pi / 180) *
          cos(lat2 * pi / 180) *
          sin(dLng / 2) *
          sin(dLng / 2);
  return r * 2 * atan2(sqrt(a), sqrt(1 - a));
}

class RideConfirmationScreen extends StatefulWidget {
  final String pickup;
  final String destination;
  final double pickupLat;
  final double pickupLng;
  final double destinationLat;
  final double destinationLng;

  const RideConfirmationScreen({
    super.key,
    required this.pickup,
    required this.destination,
    required this.pickupLat,
    required this.pickupLng,
    required this.destinationLat,
    required this.destinationLng,
  });

  @override
  State<RideConfirmationScreen> createState() => _RideConfirmationScreenState();
}

class _RideConfirmationScreenState extends State<RideConfirmationScreen> {
  double _price = 15.0;
  int _ridersCount = 1;
  final _notesController = TextEditingController();

  late final double _distanceKm;
  late final int _etaMinutes;

  @override
  void initState() {
    super.initState();
    _distanceKm = _haversineKm(
      widget.pickupLat,
      widget.pickupLng,
      widget.destinationLat,
      widget.destinationLng,
    );
    // Assume 30 km/h average city speed
    _etaMinutes = (_distanceKm / 30 * 60).round().clamp(1, 999);
    // Auto-suggest price: ~5 EGP base + 3 EGP/km
    _price = (5 + _distanceKm * 3).clamp(5.0, 100.0);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocProvider(
      create: (_) => RideCubit(RideRepoImpl()),
      child: BlocListener<RideCubit, RideState>(
        listener: (context, state) {
          if (state is RequestRideSuccessState) {
            context.go(RoutePaths.activeRide,
                extra: {'rideId': state.ride.id});
          } else if (state is RequestRideErrorState) {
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
        child: Scaffold(
          body: Column(
            children: [
              // ── Map preview ───────────────────────────────────────────────
              SizedBox(
                height: 200.h,
                child: Stack(
                  children: [
                    Container(
                      color: const Color(0xFFE8EAF0),
                      child: Center(
                        child: Icon(Icons.map_rounded,
                            size: 80.r, color: const Color(0xFFBEC3D0)),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: SafeArea(
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => context.pop(),
                              icon: const Icon(Icons.arrow_back_rounded),
                            ),

                            SizedBox(width: 48.w),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 12,
                      left: 20,
                      right: 20,
                      child: Container(
                        padding: EdgeInsets.all(14.r),
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 12.r,
                              offset: Offset(0, 4.h),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            LocationRow(
                              icon: Icons.my_location_rounded,
                              color: AppColors.primary,
                              text: widget.pickup,
                            ),
                            const Divider(height: 14),
                            LocationRow(
                              icon: Icons.location_on_rounded,
                              color: AppColors.error,
                              text: widget.destination,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Distance + ETA row ────────────────────────────────────────
              Container(
                margin: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 0),
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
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
                child: Row(
                  children: [
                    _InfoChip(
                      icon: Icons.route_rounded,
                      label: l10n.estimatedDistance,
                      value: '${_distanceKm.toStringAsFixed(1)} ${l10n.km}',
                    ),
                    Container(
                        width: 1, height: 36.h, color: AppColors.border),
                    _InfoChip(
                      icon: Icons.access_time_rounded,
                      label: l10n.estimatedTime,
                      value: '$_etaMinutes ${l10n.min}',
                    ),
                  ],
                ),
              ),

              // ── Content ───────────────────────────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Price slider
                      SectionCard(
                        icon: Icons.attach_money_rounded,
                        title: l10n.price,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'EGP',
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  _price.toStringAsFixed(2),
                                  style: TextStyle(
                                    fontSize: 32.sp,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8.h),
                            Slider(
                              value: _price,
                              min: 5,
                              max: 100,
                              divisions: 19,
                              activeColor: AppColors.primary,
                              inactiveColor: AppColors.border,
                              onChanged: (v) => setState(() => _price = v),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 14.h),

                      // Passengers – 3 boxes
                      SectionCard(
                        icon: Icons.people_rounded,
                        title: l10n.passengers,
                        child: Row(
                          children: [1, 2, 3].map((count) {
                            final selected = _ridersCount == count;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 4.w),
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => _ridersCount = count),
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 180),
                                    padding: EdgeInsets.symmetric(
                                        vertical: 14.h),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? AppColors.primary
                                          : AppColors.scaffoldBackground,
                                      borderRadius:
                                          BorderRadius.circular(14.r),
                                      border: Border.all(
                                        color: selected
                                            ? AppColors.primary
                                            : AppColors.border,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.person_rounded,
                                          size: 22.r,
                                          color: selected
                                              ? Colors.white
                                              : AppColors.textSecondary,
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          '$count',
                                          style: TextStyle(
                                            fontSize: 16.sp,
                                            fontWeight: FontWeight.w700,
                                            color: selected
                                                ? Colors.white
                                                : AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      SizedBox(height: 14.h),

                      // Driver notes
                      SectionCard(
                        icon: Icons.note_rounded,
                        title: l10n.driverNotes,
                        child: TextField(
                          controller: _notesController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: l10n.driverNotesHint,
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          style: TextStyle(
                              fontSize: 14.sp,
                              color: AppColors.textPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 24.h),
                child: BlocBuilder<RideCubit, RideState>(
                  builder: (context, state) => CustomButton(
                    text: l10n.confirmRide,
                    icon: Icons.arrow_forward_rounded,
                    isLoading: state is RequestRideLoadingState,
                    onPressed: () {
                      context.read<RideCubit>().requestRide(
                            pickupAddress: widget.pickup,
                            destinationAddress: widget.destination,
                            pickupLat: widget.pickupLat,
                            pickupLng: widget.pickupLng,
                            destinationLat: widget.destinationLat,
                            destinationLng: widget.destinationLng,
                            price: _price,
                            ridersCount: _ridersCount,
                            driverNotes: _notesController.text.isEmpty
                                ? null
                                : _notesController.text,
                          );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primary, size: 20.r),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 11.sp, color: AppColors.textSecondary)),
              Text(value,
                  style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
            ],
          ),
        ],
      ),
    );
  }
}
