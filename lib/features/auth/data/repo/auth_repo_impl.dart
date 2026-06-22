import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:darp_app/core/errors/exceptions.dart';
import 'package:darp_app/core/errors/failures.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/auth_model.dart';
import 'auth_repo.dart';

class AuthRepoImpl implements AuthRepo {
  final _client = Supabase.instance.client;

  @override
  Future<Either<Failure, AuthModel>> login({
    required String emailOrPhone,
    required String password,
  }) async {
    try {
      final isEmail = emailOrPhone.contains('@');

      final AuthResponse response;
      if (isEmail) {
        response = await _client.auth.signInWithPassword(
          email: emailOrPhone,
          password: password,
        );
      } else {
        response = await _client.auth.signInWithPassword(
          phone: emailOrPhone,
          password: password,
        );
      }

      final userId = response.user?.id;
      if (userId == null) {
        return left(const ServerFailure('Login failed. Please try again.'));
      }

      final data =
          await _client.from('users').select().eq('id', userId).single();
      return right(AuthModel.fromJson(data));
    } on AuthException catch (e) {
      return left(failureFromAuthException(e));
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, AuthModel>> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );

      final userId = response.user?.id;
      if (userId == null) {
        return left(
            const ServerFailure('Registration failed. Please try again.'));
      }

      final userData = {
        'id': userId,
        'name': name,
        'phone': phone,
        'email': email,
        'role': 'rider',
      };

      await _client.from('users').insert(userData);
      return right(AuthModel.fromJson(userData));
    } on AuthException catch (e) {
      return left(failureFromAuthException(e));
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _client.auth.signOut();
      return right(null);
    } on AuthException catch (e) {
      return left(failureFromAuthException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> forgotPassword({required String email}) async {
    try {
      await _client.auth.resetPasswordForEmail(email);
      return right(null);
    } on AuthException catch (e) {
      return left(failureFromAuthException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> verifyOtp({
    required String email,
    required String token,
  }) async {
    try {
      await _client.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.recovery,
      );
      return right(null);
    } on AuthException catch (e) {
      return left(failureFromAuthException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword(
      {required String newPassword}) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: newPassword));
      return right(null);
    } on AuthException catch (e) {
      return left(failureFromAuthException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }
}
