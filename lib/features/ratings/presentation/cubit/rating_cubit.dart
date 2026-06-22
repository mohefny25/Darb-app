import 'package:darp_app/features/ratings/data/repo/rating_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'rating_states.dart';

class RatingCubit extends Cubit<RatingState> {
  final RatingRepo _repo;

  RatingCubit(this._repo) : super(const RatingInitial());

  Future<void> submitRating({
    required String rideId,
    required String toUserId,
    required int rating,
    String? comment,
    List<String>? tags,
  }) async {
    emit(const SubmitRatingLoadingState());
    final result = await _repo.submitRating(
      rideId: rideId,
      toUserId: toUserId,
      rating: rating,
      comment: comment,
      tags: tags,
    );
    result.fold(
      (failure) => emit(SubmitRatingErrorState(failure.message)),
      (r) => emit(SubmitRatingSuccessState(r)),
    );
  }
}
