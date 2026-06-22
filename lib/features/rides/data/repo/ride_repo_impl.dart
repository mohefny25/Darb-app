import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:darp_app/core/errors/exceptions.dart';
import 'package:darp_app/core/errors/failures.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/ride_model.dart';
import 'ride_repo.dart';

class RideRepoImpl implements RideRepo {
  final _client = Supabase.instance.client;

  @override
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
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return left(const ServerFailure('Not authenticated.'));
      final data = await _client.from('rides').insert({
        'rider_id': userId,
        'pickup_address': pickupAddress,
        'destination_address': destinationAddress,
        'pickup_lat': pickupLat,
        'pickup_lng': pickupLng,
        'destination_lat': destinationLat,
        'destination_lng': destinationLng,
        'price': price,
        'riders_count': ridersCount,
        'driver_notes': driverNotes,
        'status': 'searching',
      }).select().single();
      return right(RideModel.fromJson(data));
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, List<RideModel>>> getRideHistory() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return left(const ServerFailure('Not authenticated.'));
      final data = await _client
          .from('rides')
          .select()
          .eq('rider_id', userId)
          .inFilter('status', ['completed', 'cancelled'])
          .order('created_at', ascending: false);
      final rides = (data as List).map((e) => RideModel.fromJson(e)).toList();
      return right(rides);
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, RideModel?>> getActiveRide() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return left(const ServerFailure('Not authenticated.'));
      final data = await _client
          .from('rides')
          .select('*, driver:users!driver_id(name)')
          .eq('rider_id', userId)
          .inFilter('status', ['searching', 'accepted', 'on_the_way', 'in_progress'])
          .order('created_at', ascending: false)
          .limit(1);
      if ((data as List).isEmpty) return right(null);
      return right(RideModel.fromJson(data.first));
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> cancelRide(String rideId) async {
    try {
      await _client
          .from('rides')
          .update({'status': 'cancelled'})
          .eq('id', rideId);
      return right(null);
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> completeRide(String rideId) async {
    try {
      await _client.from('rides').update({
        'status': 'completed',
        'completed_at': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', rideId);
      return right(null);
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }
}
