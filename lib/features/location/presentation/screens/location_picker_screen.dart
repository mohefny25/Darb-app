import 'dart:async';
import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/services/location_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class LocationPickerScreen extends StatefulWidget {
  final String title;
  final LatLng? initialPosition;

  const LocationPickerScreen({
    super.key,
    required this.title,
    this.initialPosition,
  });

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  final _mapController = MapController();
  final _searchController = TextEditingController();

  LatLng _center = LocationService.defaultCenter;
  LatLng? _userPosition;
  String _address = '';
  bool _loading = false;
  bool _searchLoading = false;
  List<LocationResult> _suggestions = [];

  Timer? _geocodeTimer;
  Timer? _searchTimer;

  @override
  void initState() {
    super.initState();
    _center = widget.initialPosition ?? LocationService.defaultCenter;
    _reverseGeocode(_center);
  }

  @override
  void dispose() {
    _geocodeTimer?.cancel();
    _searchTimer?.cancel();
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _onMapEvent(MapEvent event) {
    if (event is MapEventMoveEnd ||
        event is MapEventFlingAnimationEnd ||
        event is MapEventRotateEnd) {
      final center = _mapController.camera.center;
      setState(() => _center = center);
      _scheduleGeocode(center);
    }
  }

  void _scheduleGeocode(LatLng latLng) {
    _geocodeTimer?.cancel();
    _geocodeTimer = Timer(const Duration(milliseconds: 600), () {
      _reverseGeocode(latLng);
    });
  }

  Future<void> _reverseGeocode(LatLng latLng) async {
    setState(() {
      _loading = true;
      _address = '';
    });
    final addr = await LocationService.reverseGeocode(latLng.latitude, latLng.longitude);
    if (mounted) setState(() { _address = addr; _loading = false; });
  }

  Future<void> _goToMyLocation() async {
    final l10n = AppLocalizations.of(context);

    final serviceEnabled = await LocationService.isServiceEnabled();
    if (!serviceEnabled) {
      _showLocationDialog(
        title: l10n.locationServiceDisabled,
        message: l10n.enableLocation,
        onConfirm: LocationService.openSettings,
      );
      return;
    }

    final permission = await LocationService.checkPermission();
    if (permission == LocationPermission.deniedForever) {
      _showLocationDialog(
        title: l10n.locationPermissionTitle,
        message: l10n.locationPermissionMsg,
        onConfirm: LocationService.openSettings,
        confirmLabel: l10n.openSettings,
      );
      return;
    }

    setState(() => _loading = true);
    final position = await LocationService.getCurrentPosition();
    if (!mounted) return;

    if (position != null) {
      final latLng = LatLng(position.latitude, position.longitude);
      _mapController.move(latLng, 16);
      setState(() { _center = latLng; _userPosition = latLng; });
      _reverseGeocode(latLng);
    } else {
      setState(() => _loading = false);
    }
  }

  void _showLocationDialog({
    required String title,
    required String message,
    required VoidCallback onConfirm,
    String? confirmLabel,
  }) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text(title,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17.sp)),
        content: Text(message,
            style: TextStyle(
                color: AppColors.textSecondary, fontSize: 14.sp)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () { Navigator.pop(context); onConfirm(); },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r)),
            ),
            child: Text(confirmLabel ?? l10n.enableLocation),
          ),
        ],
      ),
    );
  }

  void _onSearchChanged(String query) {
    _searchTimer?.cancel();
    if (query.trim().isEmpty) {
      setState(() => _suggestions = []);
      return;
    }
    setState(() => _searchLoading = true);
    _searchTimer = Timer(const Duration(milliseconds: 500), () async {
      final results = await LocationService.searchPlaces(
        query,
        near: _userPosition ?? widget.initialPosition,
      );
      if (mounted) setState(() { _suggestions = results; _searchLoading = false; });
    });
  }

  void _selectSuggestion(LocationResult result) {
    final latLng = result.latLng;
    _mapController.move(latLng, 15);
    setState(() {
      _center = latLng;
      _address = result.address;
      _suggestions = [];
      _searchController.text = result.address;
    });
    FocusScope.of(context).unfocus();
  }

  void _confirm() {
    final addr = _address.isEmpty
        ? '${_center.latitude.toStringAsFixed(5)}, ${_center.longitude.toStringAsFixed(5)}'
        : _address;
    Navigator.of(context).pop(
      LocationResult(lat: _center.latitude, lng: _center.longitude, address: addr),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isRTL = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      body: Stack(
        children: [
          // Map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 15.0,
              onMapEvent: _onMapEvent,
              cameraConstraint: CameraConstraint.containCenter(
                bounds: LatLngBounds(
                  const LatLng(22.0, 24.7),
                  const LatLng(31.83, 37.0),
                ),
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.darp_app',
                maxZoom: 19,
              ),
              RichAttributionWidget(
                alignment: AttributionAlignment.bottomLeft,
                attributions: [
                  TextSourceAttribution('© OpenStreetMap contributors'),
                ],
              ),
            ],
          ),

          // Fixed center pin
          IgnorePointer(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12.r,
                    height: 12.r,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 8.r,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.location_pin,
                    color: AppColors.primary,
                    size: 44.r,
                  ),
                  Container(
                    width: 8.r,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Top bar: back + search
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _CircleButton(
                        icon: isRTL ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),

                  // Search bar
                  Container(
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
                    child: TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      style: TextStyle(
                          fontSize: 15.sp, color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: l10n.searchPlacesHint,
                        hintStyle: TextStyle(
                            color: AppColors.textSecondary, fontSize: 14.sp),
                        prefixIcon: _searchLoading
                            ? Padding(
                                padding: EdgeInsets.all(14.r),
                                child: SizedBox(
                                  width: 18.r,
                                  height: 18.r,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.primary,
                                  ),
                                ),
                              )
                            : Icon(Icons.search_rounded,
                                color: AppColors.textSecondary, size: 20.r),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.close_rounded,
                                    color: AppColors.textSecondary, size: 18.r),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _suggestions = []);
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 16.w, vertical: 16.h),
                      ),
                    ),
                  ),

                  if (_suggestions.isNotEmpty)
                    Container(
                      margin: EdgeInsets.only(top: 4.h),
                      constraints: BoxConstraints(maxHeight: 260.h),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16.r),
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 12.r,
                              offset: Offset(0, 4.h)),
                        ],
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: EdgeInsets.symmetric(vertical: 6.h),
                        itemCount: _suggestions.length,
                        separatorBuilder: (_, __) =>
                            const Divider(height: 1, indent: 52),
                        itemBuilder: (_, i) {
                          final s = _suggestions[i];
                          return ListTile(
                            leading: Icon(Icons.location_on_outlined,
                                color: AppColors.primary, size: 20.r),
                            title: Text(
                              s.address,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13.sp,
                                  color: AppColors.textPrimary),
                            ),
                            onTap: () => _selectSuggestion(s),
                            dense: true,
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),

          // GPS FAB
          Positioned(
            right: 16,
            bottom: 200,
            child: _CircleButton(
              icon: Icons.my_location_rounded,
              size: 52.r,
              color: AppColors.card,
              iconColor: AppColors.primary,
              elevation: 6,
              onTap: _goToMyLocation,
            ),
          ),

          // Bottom confirm card
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              top: false,
              child: Container(
                margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(24.r),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 20.r,
                      offset: Offset(0, -4.h),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.moveMapToSelect,
                      style: TextStyle(
                          fontSize: 12.sp, color: AppColors.textSecondary),
                    ),
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Icon(Icons.location_on_rounded,
                            color: AppColors.primary, size: 20.r),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: _loading
                              ? SizedBox(
                                  height: 16.h,
                                  child: const LinearProgressIndicator(
                                    color: AppColors.primary,
                                    minHeight: 2,
                                  ),
                                )
                              : Text(
                                  _address.isEmpty ? '...' : _address,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                        ),
                      ],
                    ),
                    SizedBox(height: 14.h),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _confirm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor:
                              AppColors.primary.withValues(alpha: 0.4),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r)),
                          elevation: 0,
                        ),
                        child: Text(
                          l10n.confirmLocation,
                          style: TextStyle(
                              fontSize: 16.sp, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double? size;
  final Color color;
  final Color iconColor;
  final double elevation;

  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.size,
    this.color = AppColors.card,
    this.iconColor = AppColors.textPrimary,
    this.elevation = 4,
  });

  @override
  Widget build(BuildContext context) {
    final sz = size ?? 44.r;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(sz / 2),
      elevation: elevation,
      shadowColor: AppColors.shadow,
      child: InkWell(
        borderRadius: BorderRadius.circular(sz / 2),
        onTap: onTap,
        child: SizedBox(
          width: sz,
          height: sz,
          child: Icon(icon, color: iconColor, size: sz * 0.44),
        ),
      ),
    );
  }
}
