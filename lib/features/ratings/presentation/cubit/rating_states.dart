import 'package:darp_app/features/ratings/data/model/rating_model.dart';

sealed class RatingState {
  const RatingState();
}

final class RatingInitial extends RatingState {
  const RatingInitial();
}

final class SubmitRatingLoadingState extends RatingState {
  const SubmitRatingLoadingState();
}

final class SubmitRatingSuccessState extends RatingState {
  final RatingModel rating;
  const SubmitRatingSuccessState(this.rating);
}

final class SubmitRatingErrorState extends RatingState {
  final String message;
  const SubmitRatingErrorState(this.message);
}
