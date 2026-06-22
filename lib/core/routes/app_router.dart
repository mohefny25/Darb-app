import 'package:darp_app/features/auth/data/repo/auth_repo_impl.dart';
import 'package:darp_app/features/auth/presentation/cubit/auth_cubit/auth_cubit.dart';
import 'package:darp_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:darp_app/features/auth/presentation/screens/login_screen.dart';
import 'package:darp_app/features/auth/presentation/screens/new_password_screen.dart';
import 'package:darp_app/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:darp_app/features/auth/presentation/screens/register_screen.dart';
import 'package:darp_app/features/chat/presentation/screens/chat_screen.dart';
import 'package:darp_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:darp_app/features/profile/data/repo/profile_repo_impl.dart';
import 'package:darp_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:darp_app/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:darp_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:darp_app/features/ratings/presentation/screens/trip_completed_screen.dart';
import 'package:darp_app/features/rides/presentation/screens/active_ride_screen.dart';
import 'package:darp_app/features/rides/presentation/screens/home_screen.dart';
import 'package:darp_app/features/rides/presentation/screens/ride_confirmation_screen.dart';
import 'package:darp_app/features/rides/presentation/screens/ride_history_screen.dart';
import 'package:darp_app/features/splash/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../test.dart';
import 'route_names.dart';
import 'route_paths.dart';

CustomTransitionPage<T> _fadePage<T>({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
      child: child,
    ),
  );
}

CustomTransitionPage<T> _slidePage<T>({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, _, child) {
      final isRTL = Directionality.of(context) == TextDirection.rtl;
      final begin = Offset(isRTL ? -1.0 : 1.0, 0);
      return SlideTransition(
        position: Tween(begin: begin, end: Offset.zero).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: child,
      );
    },
  );
}

final router = GoRouter(
  initialLocation: RoutePaths.splash,
  routes: [

    // ── Splash ───────────────────────────────────────────────────────────────
    GoRoute(
      name: RouteNames.splash,
      path: RoutePaths.splash,
      pageBuilder: (context, state) =>
          _fadePage(state: state, child: const SplashScreen()),
    ),

    // ── Auth ─────────────────────────────────────────────────────────────────
    GoRoute(
      name: RouteNames.login,
      path: RoutePaths.login,
      pageBuilder: (context, state) => _fadePage(
        state: state,
        child: BlocProvider(
          create: (_) => AuthCubit(AuthRepoImpl()),
          child: const LoginScreen(),
        ),
      ),
    ),
    GoRoute(
      name: RouteNames.register,
      path: RoutePaths.register,
      pageBuilder: (context, state) => _slidePage(
        state: state,
        child: BlocProvider(
          create: (_) => AuthCubit(AuthRepoImpl()),
          child: const RegisterScreen(),
        ),
      ),
    ),
    GoRoute(
      name: RouteNames.forgotPassword,
      path: RoutePaths.forgotPassword,
      pageBuilder: (context, state) => _slidePage(
        state: state,
        child: BlocProvider(
          create: (_) => AuthCubit(AuthRepoImpl()),
          child: const ForgotPasswordScreen(),
        ),
      ),
    ),
    GoRoute(
      name: RouteNames.otpVerification,
      path: RoutePaths.otpVerification,
      pageBuilder: (context, state) => _slidePage(
        state: state,
        child: BlocProvider(
          create: (_) => AuthCubit(AuthRepoImpl()),
          child: OtpVerificationScreen(email: state.extra as String? ?? ''),
        ),
      ),
    ),
    GoRoute(
      name: RouteNames.newPassword,
      path: RoutePaths.newPassword,
      pageBuilder: (context, state) => _slidePage(
        state: state,
        child: BlocProvider(
          create: (_) => AuthCubit(AuthRepoImpl()),
          child: const NewPasswordScreen(),
        ),
      ),
    ),

    // ── Main ─────────────────────────────────────────────────────────────────
    GoRoute(
      name: RouteNames.home,
      path: RoutePaths.home,
      pageBuilder: (context, state) => _fadePage(
        state: state,
        child: BlocProvider(
          create: (_) => AuthCubit(AuthRepoImpl()),
          child: const HomeScreen(),
        ),
      ),
    ),
    GoRoute(
      name: RouteNames.rideHistory,
      path: RoutePaths.rideHistory,
      pageBuilder: (context, state) =>
          _slidePage(state: state, child: const RideHistoryScreen()),
    ),
    GoRoute(
      name: RouteNames.notifications,
      path: RoutePaths.notifications,
      pageBuilder: (context, state) =>
          _slidePage(state: state, child: const NotificationsScreen()),
    ),
    GoRoute(
      name: RouteNames.profile,
      path: RoutePaths.profile,
      pageBuilder: (context, state) =>
          _slidePage(state: state, child: const ProfileScreen()),
    ),

    // ── Rides ─────────────────────────────────────────────────────────────────
    GoRoute(
      name: RouteNames.rideConfirmation,
      path: RoutePaths.rideConfirmation,
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _slidePage(
          state: state,
          child: RideConfirmationScreen(
            pickup: extra['pickup'] as String? ?? '',
            destination: extra['destination'] as String? ?? '',
            pickupLat: (extra['pickupLat'] as num?)?.toDouble() ?? 30.0444,
            pickupLng: (extra['pickupLng'] as num?)?.toDouble() ?? 31.2357,
            destinationLat:
                (extra['destinationLat'] as num?)?.toDouble() ?? 30.0444,
            destinationLng:
                (extra['destinationLng'] as num?)?.toDouble() ?? 31.2357,
          ),
        );
      },
    ),
    GoRoute(
      name: RouteNames.activeRide,
      path: RoutePaths.activeRide,
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _slidePage(
          state: state,
          child: ActiveRideScreen(rideId: extra['rideId'] as String? ?? ''),
        );
      },
    ),

    // ── Profile ───────────────────────────────────────────────────────────────
    GoRoute(
      name: RouteNames.editProfile,
      path: RoutePaths.editProfile,
      pageBuilder: (context, state) => _slidePage(
        state: state,
        child: BlocProvider(
          create: (_) => ProfileCubit(ProfileRepoImpl())..getProfile(),
          child: const EditProfileScreen(),
        ),
      ),
    ),

    // ── Trip Completed ────────────────────────────────────────────────────────
    GoRoute(
      name: RouteNames.tripCompleted,
      path: RoutePaths.tripCompleted,
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _fadePage(
          state: state,
          child: TripCompletedScreen(
            rideId: extra['rideId'] as String? ?? '',
            driverId: extra['driverId'] as String? ?? '',
            driverName: extra['driverName'] as String? ?? 'Driver',
            fare: (extra['fare'] as num?)?.toDouble() ?? 0.0,
          ),
        );
      },
    ),

    // ── Chat ──────────────────────────────────────────────────────────────────
    GoRoute(
      name: RouteNames.chat,
      path: RoutePaths.chat,
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return _slidePage(
          state: state,
          child: ChatScreen(
            rideId: extra['rideId'] as String? ?? '',
            driverName: extra['driverName'] as String? ?? 'Driver',
          ),
        );
      },
    ),

    GoRoute(
      name: 'test',
      path: RoutePaths.test,
      builder: (context, state) => const Test(),
    ),
  ],
);
