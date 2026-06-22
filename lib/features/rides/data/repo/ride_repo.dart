import 'package:dartz/dartz.dart';
import 'package:darp_app/core/errors/failures.dart';
import '../models/ride_model.dart';

abstract class RideRepo {
  Future<Either<Failure, RideModel>> requestRide({
    required String pickupAddress,
    required String destinationAddress,
    required double pickupLat,
    required double pickupLng,
    required double destinationLat,
    required double destinationLng,
    required double price,
    required int ridersCount,
    String? driverNotes,
  });

  Future<Either<Failure, List<RideModel>>> getRideHistory();

  Future<Either<Failure, RideModel?>> getActiveRide();

  Future<Either<Failure, void>> cancelRide(String rideId);

  Future<Either<Failure, void>> completeRide(String rideId);
}
