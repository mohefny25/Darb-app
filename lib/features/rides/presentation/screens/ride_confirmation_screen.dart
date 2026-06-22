import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/constants/images.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/routes/route_paths.dart';
import 'package:darp_app/core/widgets/custom_button.dart';
import 'package:darp_app/features/rides/data/repo/ride_repo_impl.dart';
import 'package:darp_app/features/rides/presentation/cubit/ride_cubit/ride_cubit.dart';
import 'package:darp_app/features/rides/presentation/cubit/ride_cubit/ride_states.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/counter_button.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/location_row.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/section_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class RideConfirmationScreen extends StatefulWidget {
  final String pickup;
  final String destination;

  const RideConfirmationScreen({
    super.key,
    required this.pickup,
    required this.destination,
  });

  @override
  State<RideConfirmationScreen> createState() => _RideConfirmationScreenState();
}

class _RideConfirmationScreenState extends State<RideConfirmationScreen> {
  double _price = 15.0;
  int _ridersCount = 1;
  final _notesController = TextEditingController();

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
              // Map preview
              SizedBox(
                height: 220.h,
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
                            const Spacer(),
                            Image.asset(AppImages.img, height: 22.h),
                            const Spacer(),
                            SizedBox(width: 48.w),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 20,
                      right: 20,
                      child: Container(
                        padding: EdgeInsets.all(16.r),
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
                            const Divider(height: 16),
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

              // Content
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                            SizedBox(height: 12.h),
                            Slider(
                              value: _price,
                              min: 5,
                              max: 100,
                              divisions: 19,
                              activeColor: AppColors.primary,
                              inactiveColor: AppColors.border,
                              onChanged: (v) => setState(() => _price = v),
                            ),
                            Text(
                              '${l10n.price}: EGP ${_price.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 16.h),

                      SectionCard(
                        icon: Icons.people_rounded,
                        title: l10n.rides,
                        child: Row(
                          children: [
                            CounterButton(
                              icon: Icons.remove,
                              onTap: () {
                                if (_ridersCount > 1) {
                                  setState(() => _ridersCount--);
                                }
                              },
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  '$_ridersCount',
                                  style: TextStyle(
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            CounterButton(
                              icon: Icons.add,
                              onTap: () {
                                if (_ridersCount < 6) {
                                  setState(() => _ridersCount++);
                                }
                              },
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 16.h),

                      SectionCard(
                        icon: Icons.note_rounded,
                        title: 'Driver Notes',
                        child: TextField(
                          controller: _notesController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText:
                                "Add a comment for the driver (e.g., 'Wait at the corner')",
                            filled: false,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                          style: TextStyle(
                              fontSize: 14.sp, color: AppColors.textPrimary),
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
                    text: 'Confirm Ride',
                    icon: Icons.arrow_forward_rounded,
                    isLoading: state is RequestRideLoadingState,
                    onPressed: () {
                      context.read<RideCubit>().requestRide(
                            pickupAddress: widget.pickup,
                            destinationAddress: widget.destination,
                            pickupLat: 0,
                            pickupLng: 0,
                            destinationLat: 0,
                            destinationLng: 0,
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
