import 'package:dartz/dartz.dart';
import 'package:darp_app/core/errors/failures.dart';
import '../model/rating_model.dart';

abstract class RatingRepo {
  Future<Either<Failure, RatingModel>> submitRating({
    required String rideId,
    required String toUserId,
    required int rating,
    String? comment,
    List<String>? tags,
  });

  Future<Either<Failure, List<RatingModel>>> getRatingsForUser(String userId);
}
