part of 'chat_bloc.dart';

abstract class ChatState extends Equatable {
  final List<MessageEntity> messages;

  const ChatState({this.messages = const []});

  @override
  List<Object> get props => [messages];
}

class ChatInitial extends ChatState {
  const ChatInitial() : super(messages: const []);
}

class ChatLoading extends ChatState {
  const ChatLoading({required super.messages});
}

class ChatLoaded extends ChatState {
  const ChatLoaded({required super.messages});
}

class ChatError extends ChatState {
  final String errorMessage;

  const ChatError({required super.messages, required this.errorMessage});

  @override
  List<Object> get props => [messages, errorMessage];
}
