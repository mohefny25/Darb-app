import 'package:darp_app/core/constants/app_colors.dart';
import 'package:darp_app/core/localization/localization_claude.dart';
import 'package:darp_app/core/routes/route_paths.dart';
import 'package:darp_app/core/services/location_service.dart';
import 'package:darp_app/core/widgets/app_bottom_nav_bar.dart';
import 'package:darp_app/features/auth/presentation/cubit/auth_cubit/auth_cubit.dart';
import 'package:darp_app/features/auth/presentation/cubit/auth_cubit/auth_states.dart';
import 'package:darp_app/features/profile/data/repo/profile_repo_impl.dart';
import 'package:darp_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/gps_fab.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/home_header.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/location_search_card.dart';
import 'package:darp_app/features/rides/presentation/screens/widgets/quick_actions_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _mapController = MapController();

  String _pickupAddress = '';
  String _destinationAddress = '';
  double? _pickupLat, _pickupLng;
  double? _destinationLat, _destinationLng;
  bool _locatingUser = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _swapLocations() {
    setState(() {
      final tempAddr = _pickupAddress;
      final tempLat = _pickupLat;
      final tempLng = _pickupLng;
      _pickupAddress = _destinationAddress;
      _pickupLat = _destinationLat;
      _pickupLng = _destinationLng;
      _destinationAddress = tempAddr;
      _destinationLat = tempLat;
      _destinationLng = tempLng;
    });
  }

  void _navigateToConfirmation() {
    final l10n = AppLocalizations.of(context);
    if (_destinationAddress.trim().isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(l10n.enterDestinationFirst),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 100.h),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14.r)),
        ));
      return;
    }
    context.push(
      RoutePaths.rideConfirmation,
      extra: {
        'pickup': _pickupAddress,
        'destination': _destinationAddress,
        'pickupLat': _pickupLat ?? LocationService.defaultCenter.latitude,
        'pickupLng': _pickupLng ?? LocationService.defaultCenter.longitude,
        'destinationLat': _destinationLat ?? 0.0,
        'destinationLng': _destinationLng ?? 0.0,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(ProfileRepoImpl())..getProfile(),
      child: BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is LogoutSuccessState) context.go(RoutePaths.login);
      },
      child: Scaffold(
        body: Stack(
          children: [
            // ── Live OSM Map ──────────────────────────────────────────────────
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: LocationService.defaultCenter,
                initialZoom: 14.0,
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
              ],
            ),

            // Gradient overlay
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 420,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.06),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── Header ────────────────────────────────────────────────────────
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: HomeHeader(),
            ),

            // ── GPS FAB ───────────────────────────────────────────────────────
            Positioned(
              right: 20,
              bottom: 270,
              child: GpsFab(
                mapController: _mapController,
                onLocatingChanged: (v) => setState(() => _locatingUser = v),
                onLocationFound: (address, lat, lng) => setState(() {
                  _pickupAddress = address;
                  _pickupLat = lat;
                  _pickupLng = lng;
                }),
              ),
            ),

            // ── Search card + quick actions ───────────────────────────────────
            Positioned(
              left: 0,
              right: 0,
              bottom: 80,
              child: Column(
                children: [
                  LocationSearchCard(
                    pickupAddress: _pickupAddress,
                    destinationAddress: _destinationAddress,
                    pickupLat: _pickupLat,
                    pickupLng: _pickupLng,
                    destinationLat: _destinationLat,
                    destinationLng: _destinationLng,
                    isLocating: _locatingUser,
                    mapController: _mapController,
                    onSwap: _swapLocations,
                    onPickupChanged: (address, lat, lng) => setState(() {
                      _pickupAddress = address;
                      _pickupLat = lat;
                      _pickupLng = lng;
                    }),
                    onDestinationChanged: (address, lat, lng) => setState(() {
                      _destinationAddress = address;
                      _destinationLat = lat;
                      _destinationLng = lng;
                    }),
                  ),
                  const SizedBox(height: 14),
                  QuickActionsRow(onRideTap: _navigateToConfirmation),
                ],
              ),
            ),

            // ── Bottom nav ────────────────────────────────────────────────────
            const Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: AppBottomNavBar(current: BottomNavItem.home),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
