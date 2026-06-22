import 'package:darp_app/features/chat/data/model/chat_message_model.dart';

sealed class ChatState {
  const ChatState();
}

final class ChatInitial extends ChatState {
  const ChatInitial();
}

final class ChatLoadingState extends ChatState {
  const ChatLoadingState();
}

final class ChatSuccessState extends ChatState {
  final List<ChatMessageModel> messages;
  const ChatSuccessState(this.messages);
}

final class ChatErrorState extends ChatState {
  final String message;
  const ChatErrorState(this.message);
}

final class SendMessageLoadingState extends ChatState {
  const SendMessageLoadingState();
}

final class SendMessageSuccessState extends ChatState {
  const SendMessageSuccessState();
}

final class SendMessageErrorState extends ChatState {
  final String message;
  const SendMessageErrorState(this.message);
}
