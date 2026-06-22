import 'package:darp_app/features/rides/data/repo/ride_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'ride_states.dart';

class RideCubit extends Cubit<RideState> {
  final RideRepo _repo;

  RideCubit(this._repo) : super(const RideInitial());

  Future<void> requestRide({
    required String pickupAddress,
    required String destinationAddress,
    required double pickupLat,
    required double pickupLng,
    required double destinationLat,
    required double destinationLng,
    required double price,
    required int ridersCount,
    String? driverNotes,
  }) async {
    emit(const RequestRideLoadingState());
    final result = await _repo.requestRide(
      pickupAddress: pickupAddress,
      destinationAddress: destinationAddress,
      pickupLat: pickupLat,
      pickupLng: pickupLng,
      destinationLat: destinationLat,
      destinationLng: destinationLng,
      price: price,
      ridersCount: ridersCount,
      driverNotes: driverNotes,
    );
    result.fold(
      (failure) => emit(RequestRideErrorState(failure.message)),
      (ride) => emit(RequestRideSuccessState(ride)),
    );
  }

  Future<void> getRideHistory() async {
    emit(const RideHistoryLoadingState());
    final result = await _repo.getRideHistory();
    result.fold(
      (failure) => emit(RideHistoryErrorState(failure.message)),
      (rides) => emit(RideHistorySuccessState(rides)),
    );
  }

  Future<void> getActiveRide() async {
    emit(const ActiveRideLoadingState());
    final result = await _repo.getActiveRide();
    result.fold(
      (failure) => emit(ActiveRideErrorState(failure.message)),
      (ride) => emit(ActiveRideSuccessState(ride)),
    );
  }

  Future<void> cancelRide(String rideId) async {
    emit(const CancelRideLoadingState());
    final result = await _repo.cancelRide(rideId);
    result.fold(
      (failure) => emit(CancelRideErrorState(failure.message)),
      (_) => emit(const CancelRideSuccessState()),
    );
  }

  Future<void> completeRide(String rideId) async {
    emit(const CompleteRideLoadingState());
    final result = await _repo.completeRide(rideId);
    result.fold(
      (failure) => emit(CompleteRideErrorState(failure.message)),
      (_) => emit(const CompleteRideSuccessState()),
    );
  }
}
