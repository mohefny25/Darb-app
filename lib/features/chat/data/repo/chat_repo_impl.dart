import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:darp_app/core/errors/exceptions.dart';
import 'package:darp_app/core/errors/failures.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../model/chat_message_model.dart';
import 'chat_repo.dart';

class ChatRepoImpl implements ChatRepo {
  final _client = Supabase.instance.client;

  @override
  Future<Either<Failure, List<ChatMessageModel>>> getMessages(
      String rideId) async {
    try {
      final data = await _client
          .from('chat_messages')
          .select()
          .eq('ride_id', rideId)
          .order('created_at', ascending: true);
      final messages =
          (data as List).map((e) => ChatMessageModel.fromJson(e)).toList();
      return right(messages);
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, ChatMessageModel>> sendMessage({
    required String rideId,
    required String receiverId,
    required String message,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return left(const ServerFailure('Not authenticated.'));
      final data = await _client.from('chat_messages').insert({
        'ride_id': rideId,
        'sender_id': userId,
        'receiver_id': receiverId,
        'message': message,
      }).select().single();
      return right(ChatMessageModel.fromJson(data));
    } on PostgrestException catch (e) {
      return left(failureFromPostgrestException(e));
    } on SocketException catch (e) {
      return left(failureFromSocketException(e));
    } catch (_) {
      return left(const UnknownFailure());
    }
  }

  @override
  Stream<List<ChatMessageModel>> subscribeToMessages(String rideId) {
    return _client
        .from('chat_messages')
        .stream(primaryKey: ['id'])
        .eq('ride_id', rideId)
        .order('created_at', ascending: true)
        .map((data) =>
            data.map((e) => ChatMessageModel.fromJson(e)).toList());
  }
}
