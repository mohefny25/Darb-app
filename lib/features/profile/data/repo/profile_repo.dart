import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:darp_app/core/errors/failures.dart';
import '../model/user_model.dart';

abstract class ProfileRepo {
  Future<Either<Failure, UserModel>> getProfile();

  Future<Either<Failure, UserModel>> updateProfile({
    required String name,
    required String phone,
  });

  Future<Either<Failure, String>> uploadAvatar(File image);

  Future<Either<Failure, Map<String, dynamic>>> getStats();

  Future<Either<Failure, void>> updateEmail(String email);

  Future<Either<Failure, void>> updatePassword(String password);
}
