import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:darp_app/core/errors/exceptions.dart';
import 'package:darp_app/core/errors/failures.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/user_model.dart';
import 'profile_repo.dart';

class ProfileRepoImpl implements ProfileRepo {
  final _client = Supabase.instance.client;

  @override
  Future<Either<Failure, UserModel>> getProfile() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return left(const ServerFailure('Not authenticated.'));
      final data =
          await _client.from('users').select().eq('id', userId).single();
      return right(UserModel.fromJson(data));
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, UserModel>> updateProfile({
    required String name,
    required String phone,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return left(const ServerFailure('Not authenticated.'));
      final data = await _client
          .from('users')
          .update({'name': name, 'phone': phone})
          .eq('id', userId)
          .select()
          .single();
      return right(UserModel.fromJson(data));
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, String>> uploadAvatar(File image) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return left(const ServerFailure('Not authenticated.'));
      final path = 'avatars/$userId.jpg';
      await _client.storage.from('avatars').upload(
            path,
            image,
            fileOptions: const FileOptions(upsert: true),
          );
      final url = _client.storage.from('avatars').getPublicUrl(path);
      await _client
          .from('users')
          .update({'avatar_url': url})
          .eq('id', userId);
      return right(url);
    } on StorageException catch (e) {
      return left(ServerFailure(e.message));
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> updateEmail(String email) async {
    try {
      await _client.auth.updateUser(UserAttributes(email: email));
      return right(null);
    } on AuthException catch (e) {
      return left(ServerFailure(e.message));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, void>> updatePassword(String password) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: password));
      return right(null);
    } on AuthException catch (e) {
      return left(ServerFailure(e.message));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getStats() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return left(const ServerFailure('Not authenticated.'));
      final ridesData = await _client
          .from('rides')
          .select('id, price')
          .eq('rider_id', userId)
          .eq('status', 'completed');
      final rides = ridesData as List;
      final totalRides = rides.length;
      final totalEarning =
          rides.fold<double>(0, (sum, r) => sum + ((r['price'] ?? 0) as num).toDouble());
      return right({'total_rides': totalRides, 'total_earning': totalEarning});
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }
}
