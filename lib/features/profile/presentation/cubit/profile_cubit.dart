import 'dart:io';
import 'package:darp_app/features/profile/data/repo/profile_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'profile_states.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileRepo _repo;

  ProfileCubit(this._repo) : super(const ProfileInitial());

  Future<void> getProfile() async {
    emit(const ProfileLoadingState());
    final profileResult = await _repo.getProfile();
    profileResult.fold(
      (failure) => emit(ProfileErrorState(failure.message)),
      (user) async {
        final statsResult = await _repo.getStats();
        statsResult.fold(
          (_) => emit(ProfileSuccessState(user)),
          (stats) => emit(ProfileSuccessState(
            user,
            totalRides: stats['total_rides'] ?? 0,
            totalEarning: (stats['total_earning'] ?? 0.0) as double,
          )),
        );
      },
    );
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
  }) async {
    emit(const UpdateProfileLoadingState());
    final result = await _repo.updateProfile(name: name, phone: phone);
    result.fold(
      (failure) => emit(UpdateProfileErrorState(failure.message)),
      (user) => emit(UpdateProfileSuccessState(user)),
    );
  }

  Future<void> uploadAvatar(File image) async {
    emit(const UploadAvatarLoadingState());
    final result = await _repo.uploadAvatar(image);
    result.fold(
      (failure) => emit(UploadAvatarErrorState(failure.message)),
      (url) => emit(UploadAvatarSuccessState(url)),
    );
  }

  Future<void> updateEmail(String email) async {
    emit(const UpdateEmailLoadingState());
    final result = await _repo.updateEmail(email);
    result.fold(
      (failure) => emit(UpdateEmailErrorState(failure.message)),
      (_) => emit(const UpdateEmailSuccessState()),
    );
  }

  Future<void> updatePassword(String password) async {
    emit(const UpdatePasswordLoadingState());
    final result = await _repo.updatePassword(password);
    result.fold(
      (failure) => emit(UpdatePasswordErrorState(failure.message)),
      (_) => emit(const UpdatePasswordSuccessState()),
    );
  }
}
