import 'dart:async';
import 'package:darp_app/features/chat/data/repo/chat_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'chat_states.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepo _repo;
  StreamSubscription? _subscription;

  ChatCubit(this._repo) : super(const ChatInitial());

  void subscribeToMessages(String rideId) {
    emit(const ChatLoadingState());
    _subscription = _repo.subscribeToMessages(rideId).listen(
      (messages) => emit(ChatSuccessState(messages)),
      onError: (_) => emit(const ChatErrorState('Failed to load messages.')),
    );
  }

  Future<void> sendMessage({
    required String rideId,
    required String receiverId,
    required String message,
  }) async {
    final result = await _repo.sendMessage(
      rideId: rideId,
      receiverId: receiverId,
      message: message,
    );
    result.fold(
      (failure) => emit(SendMessageErrorState(failure.message)),
      (_) => emit(const SendMessageSuccessState()),
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
