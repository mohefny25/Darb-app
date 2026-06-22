import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/routes/route_paths.dart';
import 'package:darp_app/core/services/location_service.dart';
import 'package:darp_app/features/location/presentation/screens/location_picker_screen.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/location_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

class LocationSearchCard extends StatelessWidget {
  final String pickupAddress;
  final String destinationAddress;
  final double? pickupLat;
  final double? pickupLng;
  final double? destinationLat;
  final double? destinationLng;
  final bool isLocating;
  final MapController mapController;
  final VoidCallback onSwap;
  final void Function(String address, double lat, double lng) onPickupChanged;
  final void Function(String address, double lat, double lng) onDestinationChanged;

  const LocationSearchCard({
    super.key,
    required this.pickupAddress,
    required this.destinationAddress,
    this.pickupLat,
    this.pickupLng,
    this.destinationLat,
    this.destinationLng,
    required this.isLocating,
    required this.mapController,
    required this.onSwap,
    required this.onPickupChanged,
    required this.onDestinationChanged,
  });

  Future<void> _openLocationPicker(BuildContext context,
      {required bool isPickup}) async {
    final l10n = AppLocalizations.of(context);
    final result = await Navigator.of(context).push<LocationResult>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          title: isPickup ? l10n.selectPickup : l10n.selectDestination,
          initialPosition: isPickup
              ? (pickupLat != null ? LatLng(pickupLat!, pickupLng!) : null)
              : (destinationLat != null
                  ? LatLng(destinationLat!, destinationLng!)
                  : null),
        ),
      ),
    );
    if (result != null && context.mounted) {
      if (isPickup) {
        mapController.move(result.latLng, 15);
        onPickupChanged(result.address, result.lat, result.lng);
      } else {
        onDestinationChanged(result.address, result.lat, result.lng);
      }
    }
  }

  void _navigateToConfirmation(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (destinationAddress.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.enterDestinationFirst),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.r)),
        ),
      );
      return;
    }
    context.push(
      RoutePaths.rideConfirmation,
      extra: {
        'pickup': pickupAddress,
        'destination': destinationAddress,
        'pickupLat': pickupLat ?? LocationService.defaultCenter.latitude,
        'pickupLng': pickupLng ?? LocationService.defaultCenter.longitude,
        'destinationLat': destinationLat ?? 0.0,
        'destinationLng': destinationLng ?? 0.0,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(24.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 24.r,
              offset: Offset(0, 8.h),
            ),
          ],
        ),
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
        child: Column(
          children: [
            LocationTile(
              icon: Icons.my_location_rounded,
              iconColor: AppColors.primary,
              label: isLocating
                  ? l10n.gettingLocation
                  : pickupAddress.isEmpty
                      ? l10n.pickupHint
                      : pickupAddress,
              isPlaceholder: pickupAddress.isEmpty,
              isLoading: isLocating,
              onTap: () => _openLocationPicker(context, isPickup: true),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Row(
                children: [
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Container(height: 1, color: AppColors.border),
                  ),
                  SizedBox(width: 8.w),
                  GestureDetector(
                    onTap: onSwap,
                    child: Container(
                      width: 30.r,
                      height: 30.r,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.swap_vert_rounded,
                          color: AppColors.primary, size: 18.r),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Container(height: 1, color: AppColors.border),
                  ),
                ],
              ),
            ),
            LocationTile(
              icon: Icons.location_on_rounded,
              iconColor: AppColors.error,
              label: destinationAddress.isEmpty
                  ? l10n.whereToGo
                  : destinationAddress,
              isPlaceholder: destinationAddress.isEmpty,
              onTap: () => _openLocationPicker(context, isPickup: false),
              onConfirm: destinationAddress.isNotEmpty
                  ? () => _navigateToConfirmation(context)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
