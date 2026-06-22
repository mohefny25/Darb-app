import 'package:darp_app/features/profile/data/model/user_model.dart';

sealed class ProfileState {
  const ProfileState();
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

// ── Get Profile ───────────────────────────────────────────────────────────────
final class ProfileLoadingState extends ProfileState {
  const ProfileLoadingState();
}

final class ProfileSuccessState extends ProfileState {
  final UserModel user;
  final int totalRides;
  final double totalEarning;
  const ProfileSuccessState(this.user,
      {this.totalRides = 0, this.totalEarning = 0});
}

final class ProfileErrorState extends ProfileState {
  final String message;
  const ProfileErrorState(this.message);
}

// ── Update Profile ────────────────────────────────────────────────────────────
final class UpdateProfileLoadingState extends ProfileState {
  const UpdateProfileLoadingState();
}

final class UpdateProfileSuccessState extends ProfileState {
  final UserModel user;
  const UpdateProfileSuccessState(this.user);
}

final class UpdateProfileErrorState extends ProfileState {
  final String message;
  const UpdateProfileErrorState(this.message);
}

// ── Upload Avatar ─────────────────────────────────────────────────────────────
final class UploadAvatarLoadingState extends ProfileState {
  const UploadAvatarLoadingState();
}

final class UploadAvatarSuccessState extends ProfileState {
  final String avatarUrl;
  const UploadAvatarSuccessState(this.avatarUrl);
}

final class UploadAvatarErrorState extends ProfileState {
  final String message;
  const UploadAvatarErrorState(this.message);
}

// ── Update Email ──────────────────────────────────────────────────────────────
final class UpdateEmailLoadingState extends ProfileState {
  const UpdateEmailLoadingState();
}

final class UpdateEmailSuccessState extends ProfileState {
  const UpdateEmailSuccessState();
}

final class UpdateEmailErrorState extends ProfileState {
  final String message;
  const UpdateEmailErrorState(this.message);
}

// ── Update Password ───────────────────────────────────────────────────────────
final class UpdatePasswordLoadingState extends ProfileState {
  const UpdatePasswordLoadingState();
}

final class UpdatePasswordSuccessState extends ProfileState {
  const UpdatePasswordSuccessState();
}

final class UpdatePasswordErrorState extends ProfileState {
  final String message;
  const UpdatePasswordErrorState(this.message);
}
