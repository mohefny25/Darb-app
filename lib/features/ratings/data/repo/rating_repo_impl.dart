import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:darp_app/core/errors/exceptions.dart';
import 'package:darp_app/core/errors/failures.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/rating_model.dart';
import 'rating_repo.dart';

class RatingRepoImpl implements RatingRepo {
  final _client = Supabase.instance.client;

  @override
  Future<Either<Failure, RatingModel>> submitRating({
    required String rideId,
    required String toUserId,
    required int rating,
    String? comment,
    List<String>? tags,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return left(const ServerFailure('Not authenticated.'));
      final data = await _client.from('ratings').insert({
        'ride_id': rideId,
        'from_user': userId,
        'to_user': toUserId,
        'rating': rating,
        'comment': comment,
        'tags': tags,
      }).select().single();
      return right(RatingModel.fromJson(data));
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, List<RatingModel>>> getRatingsForUser(
      String userId) async {
    try {
      final data = await _client
          .from('ratings')
          .select()
          .eq('to_user', userId)
          .order('created_at', ascending: false);
      final ratings =
          (data as List).map((e) => RatingModel.fromJson(e)).toList();
      return right(ratings);
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }
}
