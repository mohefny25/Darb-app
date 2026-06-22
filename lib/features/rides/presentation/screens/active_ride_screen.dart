import 'dart:async';
import 'dart:math';
import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/constants/images.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/routes/route_paths.dart';
import 'package:darp_app/features/rides/data/models/ride_model.dart';
import 'package:darp_app/features/rides/data/repo/ride_repo_impl.dart';
import 'package:darp_app/features/rides/presentation/cubit/ride_cubit/ride_cubit.dart';
import 'package:darp_app/features/rides/presentation/cubit/ride_cubit/ride_states.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/map_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

double _distKm(double lat1, double lng1, double lat2, double lng2) {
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

class ActiveRideScreen extends StatefulWidget {
  final String rideId;

  const ActiveRideScreen({super.key, required this.rideId});

  @override
  State<ActiveRideScreen> createState() => _ActiveRideScreenState();
}

class _ActiveRideScreenState extends State<ActiveRideScreen> {
  final _mapController = MapController();
  final _client = Supabase.instance.client;

  RideModel? _ride;
  LatLng? _driverPosition;
  int _etaMinutes = 5;

  RealtimeChannel? _rideChannel;
  Timer? _etaTimer;

  @override
  void initState() {
    super.initState();
    _subscribeToRide();
    _startEtaCountdown();
  }

  @override
  void dispose() {
    _etaTimer?.cancel();
    if (_rideChannel != null) {
      _client.removeChannel(_rideChannel!);
    }
    _mapController.dispose();
    super.dispose();
  }

  void _subscribeToRide() {
    _rideChannel = _client
        .channel('ride_tracking_${widget.rideId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'rides',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'id',
            value: widget.rideId,
          ),
          callback: (payload) {
            if (!mounted) return;
            final record = payload.newRecord;
            final driverLat = record['driver_lat'];
            final driverLng = record['driver_lng'];
            if (driverLat != null && driverLng != null) {
              final pos = LatLng(
                (driverLat as num).toDouble(),
                (driverLng as num).toDouble(),
              );
              setState(() {
                _driverPosition = pos;
                if (_ride != null) {
                  final km = _distKm(pos.latitude, pos.longitude,
                      _ride!.pickupLat, _ride!.pickupLng);
                  _etaMinutes = max(1, (km / 30 * 60).round());
                }
              });
              _mapController.move(pos, _mapController.camera.zoom);
            }
          },
        )
        .subscribe();
  }

  void _startEtaCountdown() {
    _etaTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted && _etaMinutes > 1) {
        setState(() => _etaMinutes--);
      }
    });
  }

  Future<void> _sendQuickMessage(String message) async {
    try {
      final userId = _client.auth.currentUser?.id;
      final driverId = _ride?.driverId;
      if (userId == null || driverId == null) return;
      await _client.from('chat_messages').insert({
        'ride_id': widget.rideId,
        'sender_id': userId,
        'receiver_id': driverId,
        'message': message,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(AppLocalizations.of(context).messageSentToDriver),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r)),
      ));
    } catch (_) {}
  }

  void _showQuickMessages() {
    final l10n = AppLocalizations.of(context);
    final messages = [
      (Icons.location_on_rounded, l10n.quickMsgWhereAreYou),
      (Icons.access_time_rounded, l10n.quickMsgHowLong),
      (Icons.hourglass_bottom_rounded, l10n.quickMsgImWaiting),
      (Icons.warning_amber_rounded, l10n.quickMsgYouAreLate),
      (Icons.near_me_rounded, l10n.quickMsgAreYouNear),
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 24.h),
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2.r)),
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              l10n.message,
              style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary),
            ),
            SizedBox(height: 12.h),
            ...messages.map((item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 40.r,
                    height: 40.r,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(item.$1,
                        color: AppColors.primary, size: 20.r),
                  ),
                  title: Text(item.$2,
                      style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.textPrimary)),
                  onTap: () {
                    Navigator.pop(context);
                    _sendQuickMessage(item.$2);
                  },
                )),
          ],
        ),
      ),
    );
  }

  LatLng get _pickupLatLng => _ride != null
      ? LatLng(_ride!.pickupLat, _ride!.pickupLng)
      : const LatLng(30.0444, 31.2357);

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
          } else if (state is CompleteRideErrorState ||
              state is CancelRideErrorState) {
            final msg = state is CompleteRideErrorState
                ? state.message
                : (state as CancelRideErrorState).message;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text(msg),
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
          final isLoading = state is CompleteRideLoadingState ||
              state is CancelRideLoadingState;

          return Scaffold(
            body: Stack(
              children: [
                // ── Live map ───────────────────────────────────────────────
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _pickupLatLng,
                    initialZoom: 15.0,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.darp_app',
                      maxZoom: 19,
                    ),
                    MarkerLayer(
                      markers: [
                        // Pickup / user marker
                        Marker(
                          point: _pickupLatLng,
                          width: 40.r,
                          height: 40.r,
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white, width: 3),
                              boxShadow: [
                                BoxShadow(
                                    color:
                                        AppColors.primary.withValues(alpha: 0.4),
                                    blurRadius: 8.r),
                              ],
                            ),
                            child: Icon(Icons.person_pin_rounded,
                                color: Colors.white, size: 20.r),
                          ),
                        ),
                        // Driver marker (live)
                        if (_driverPosition != null)
                          Marker(
                            point: _driverPosition!,
                            width: 44.r,
                            height: 44.r,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.success,
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                      color: AppColors.success
                                          .withValues(alpha: 0.4),
                                      blurRadius: 8.r),
                                ],
                              ),
                              child: Icon(Icons.directions_car_rounded,
                                  color: Colors.white, size: 22.r),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),

                // ── Top bar ────────────────────────────────────────────────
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
                          _CircleBtn(
                            icon: Icons.arrow_back_rounded,
                            onTap: () => context.pop(),
                          ),
                          SizedBox(width: 12.w),
                          Image.asset(AppImages.img, height: 22.h),
                          const Spacer(),
                          // Quick messages button
                          _CircleBtn(
                            icon: Icons.chat_bubble_outline_rounded,
                            onTap: _showQuickMessages,
                            iconColor: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // ── Zoom controls ──────────────────────────────────────────
                Positioned(
                  right: 16,
                  bottom: 430.h,
                  child: Column(
                    children: [
                      MapButton(
                          icon: Icons.add,
                          onTap: () => _mapController.move(
                              _mapController.camera.center,
                              _mapController.camera.zoom + 1)),
                      SizedBox(height: 8.h),
                      MapButton(
                          icon: Icons.remove,
                          onTap: () => _mapController.move(
                              _mapController.camera.center,
                              _mapController.camera.zoom - 1)),
                    ],
                  ),
                ),

                // ── Bottom tray ────────────────────────────────────────────
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.vertical(
                          top: Radius.circular(24.r)),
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
                        // Handle bar
                        Container(
                          width: 40.w,
                          height: 4.h,
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                        SizedBox(height: 16.h),

                        // Status + ETA
                        Row(
                          children: [
                            Container(
                              width: 10.r,
                              height: 10.r,
                              decoration: const BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle),
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              l10n.driverIsOnTheWay,
                              style: TextStyle(
                                  fontSize: 13.sp,
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w600),
                            ),
                            const Spacer(),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10.w, vertical: 5.h),
                              decoration: BoxDecoration(
                                color: AppColors.error
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Text(l10n.liveTracking,
                                  style: TextStyle(
                                      color: AppColors.error,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12.sp)),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            '${l10n.arrivingIn} $_etaMinutes ${l10n.min}',
                            style:
                                Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),

                        SizedBox(height: 16.h),
                        const Divider(),
                        SizedBox(height: 12.h),

                        // Driver info row
                        Row(
                          children: [
                            Container(
                              width: 52.r,
                              height: 52.r,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.border,
                                border: Border.all(
                                    color: AppColors.primary, width: 2),
                              ),
                              child: Icon(Icons.person_rounded,
                                  color: AppColors.textSecondary,
                                  size: 26.r),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(driverName,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15.sp,
                                          color: AppColors.textPrimary)),
                                  Text('Toyota Camry',
                                      style: TextStyle(
                                          fontSize: 12.sp,
                                          color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                Icon(Icons.star_rounded,
                                    color: AppColors.primary, size: 14.r),
                                Text('4.9',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.sp,
                                        color: AppColors.textPrimary)),
                              ],
                            ),
                          ],
                        ),

                        SizedBox(height: 14.h),

                        // Action buttons row
                        Row(
                          children: [
                            Expanded(
                              child: _ActionTile(
                                icon: Icons.chat_bubble_rounded,
                                label: l10n.message,
                                onTap: _showQuickMessages,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _ActionTile(
                                icon: Icons.phone_rounded,
                                label: l10n.call,
                                onTap: () {},
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: _ActionTile(
                                icon: Icons.chat_outlined,
                                label: l10n.chat,
                                onTap: () => context.push(
                                  RoutePaths.chat,
                                  extra: {
                                    'rideId': widget.rideId,
                                    'driverName': driverName,
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 14.h),

                        // Fare + cancel + end
                        Row(
                          children: [
                            Container(
                              width: 34.r,
                              height: 34.r,
                              decoration: BoxDecoration(
                                color: AppColors.primary
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Icon(Icons.payment_rounded,
                                  color: AppColors.primary, size: 18.r),
                            ),
                            SizedBox(width: 8.w),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.payment,
                                    style: TextStyle(
                                        fontSize: 11.sp,
                                        color: AppColors.textSecondary)),
                                Text(
                                  'EGP ${fare.toStringAsFixed(2)}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15.sp,
                                      color: AppColors.textPrimary),
                                ),
                              ],
                            ),
                            const Spacer(),
                            if (isLoading)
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
                                  TextButton(
                                    onPressed: () => context
                                        .read<RideCubit>()
                                        .cancelRide(widget.rideId),
                                    style: TextButton.styleFrom(
                                        foregroundColor: AppColors.error,
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 8.w)),
                                    child: Text(l10n.cancelRide,
                                        style:
                                            TextStyle(fontSize: 13.sp)),
                                  ),
                                  SizedBox(width: 4.w),
                                  ElevatedButton.icon(
                                    onPressed: () => context
                                        .read<RideCubit>()
                                        .completeRide(widget.rideId),
                                    icon: Icon(
                                        Icons.check_circle_rounded,
                                        size: 16.r),
                                    label: Text(l10n.endTrip,
                                        style:
                                            TextStyle(fontSize: 13.sp)),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.success,
                                      foregroundColor: Colors.white,
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 10.h),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12.r)),
                                    ),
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

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  const _CircleBtn({
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      shape: const CircleBorder(),
      elevation: 4,
      shadowColor: AppColors.shadow,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44.r,
          height: 44.r,
          child: Icon(icon,
              color: iconColor ?? AppColors.textPrimary, size: 20.r),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.scaffoldBackground,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 22.r),
            SizedBox(height: 4.h),
            Text(
              label,
              style: TextStyle(
                  fontSize: 11.sp, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
