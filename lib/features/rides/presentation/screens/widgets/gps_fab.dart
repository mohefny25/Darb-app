import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/services/location_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';

class GpsFab extends StatefulWidget {
  final MapController mapController;
  final void Function(String address, double? lat, double? lng) onLocationFound;
  final void Function(bool isLocating)? onLocatingChanged;

  const GpsFab({
    super.key,
    required this.mapController,
    required this.onLocationFound,
    this.onLocatingChanged,
  });

  @override
  State<GpsFab> createState() => _GpsFabState();
}

class _GpsFabState extends State<GpsFab> {
  bool _locating = false;

  Future<void> _fetch() async {
    _setLocating(true);
    final position = await LocationService.getCurrentPosition();
    if (!mounted) return;

    if (position != null) {
      final latLng = LatLng(position.latitude, position.longitude);
      widget.mapController.move(latLng, 15);
      final addr = await LocationService.reverseGeocode(
          position.latitude, position.longitude);
      if (!mounted) return;
      _setLocating(false);
      widget.onLocationFound(addr, position.latitude, position.longitude);
    } else {
      final fallback = AppLocalizations.of(context).currentLocation;
      _setLocating(false);
      widget.onLocationFound(fallback, null, null);
    }
  }

  void _setLocating(bool value) {
    setState(() => _locating = value);
    widget.onLocatingChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(26.r),
      elevation: 6,
      shadowColor: AppColors.shadow,
      child: InkWell(
        borderRadius: BorderRadius.circular(26.r),
        onTap: _locating ? null : _fetch,
        child: SizedBox(
          width: 52.r,
          height: 52.r,
          child: _locating
              ? Padding(
                  padding: EdgeInsets.all(14.r),
                  child: const CircularProgressIndicator(
                      strokeWidth: 2, color: AppColors.primary),
                )
              : Icon(Icons.my_location_rounded,
                  color: AppColors.primary, size: 24.r),
        ),
      ),
    );
  }
}
