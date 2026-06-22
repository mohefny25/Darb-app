import 'package:dartz/dartz.dart';
import 'package:darp_app/core/errors/failures.dart';
import '../model/chat_message_model.dart';

abstract class ChatRepo {
  Future<Either<Failure, List<ChatMessageModel>>> getMessages(String rideId);
  Future<Either<Failure, ChatMessageModel>> sendMessage({
    required String rideId,
    required String receiverId,
    required String message,
  });
  Stream<List<ChatMessageModel>> subscribeToMessages(String rideId);
}
