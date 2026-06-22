import 'package:darp_app/features/rides/data/models/ride_model.dart';

sealed class RideState {
  const RideState();
}

final class RideInitial extends RideState {
  const RideInitial();
}

// ── Request Ride ──────────────────────────────────────────────────────────────
final class RequestRideLoadingState extends RideState {
  const RequestRideLoadingState();
}

final class RequestRideSuccessState extends RideState {
  final RideModel ride;
  const RequestRideSuccessState(this.ride);
}

final class RequestRideErrorState extends RideState {
  final String message;
  const RequestRideErrorState(this.message);
}

// ── Ride History ──────────────────────────────────────────────────────────────
final class RideHistoryLoadingState extends RideState {
  const RideHistoryLoadingState();
}

final class RideHistorySuccessState extends RideState {
  final List<RideModel> rides;
  const RideHistorySuccessState(this.rides);
}

final class RideHistoryErrorState extends RideState {
  final String message;
  const RideHistoryErrorState(this.message);
}

// ── Active Ride ───────────────────────────────────────────────────────────────
final class ActiveRideLoadingState extends RideState {
  const ActiveRideLoadingState();
}

final class ActiveRideSuccessState extends RideState {
  final RideModel? ride;
  const ActiveRideSuccessState(this.ride);
}

final class ActiveRideErrorState extends RideState {
  final String message;
  const ActiveRideErrorState(this.message);
}

// ── Cancel Ride ───────────────────────────────────────────────────────────────
final class CancelRideLoadingState extends RideState {
  const CancelRideLoadingState();
}

final class CancelRideSuccessState extends RideState {
  const CancelRideSuccessState();
}

final class CancelRideErrorState extends RideState {
  final String message;
  const CancelRideErrorState(this.message);
}

// ── Complete Ride ─────────────────────────────────────────────────────────────
final class CompleteRideLoadingState extends RideState {
  const CompleteRideLoadingState();
}

final class CompleteRideSuccessState extends RideState {
  const CompleteRideSuccessState();
}

final class CompleteRideErrorState extends RideState {
  final String message;
  const CompleteRideErrorState(this.message);
}
