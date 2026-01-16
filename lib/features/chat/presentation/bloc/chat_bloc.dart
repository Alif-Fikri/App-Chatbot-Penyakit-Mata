import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/models/message_model.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/usecases/send_message_usecase.dart';
import '../../domain/usecases/get_chat_history_usecase.dart';
import '../../domain/usecases/save_messages_usecase.dart';
import '../../domain/usecases/clear_chat_history_usecase.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final SendMessageUseCase sendMessageUseCase;
  final GetChatHistoryUseCase getChatHistoryUseCase;
  final SaveMessagesUseCase saveMessagesUseCase;
  final ClearChatHistoryUseCase clearChatHistoryUseCase;

  ChatBloc({
    required this.sendMessageUseCase,
    required this.getChatHistoryUseCase,
    required this.saveMessagesUseCase,
    required this.clearChatHistoryUseCase,
  }) : super(const ChatInitial()) {
    on<LoadChatHistoryEvent>(_onLoadChatHistory);
    on<SendMessageEvent>(_onSendMessage);
    on<ClearChatEvent>(_onClearChat);
  }

  Future<void> _onLoadChatHistory(
    LoadChatHistoryEvent event,
    Emitter<ChatState> emit,
  ) async {
    emit(ChatLoading(messages: state.messages));

    final result = await getChatHistoryUseCase();

    result.fold(
      (failure) => emit(ChatLoaded(messages: const [])),
      (messages) => emit(ChatLoaded(messages: messages)),
    );
  }

  Future<void> _onSendMessage(
    SendMessageEvent event,
    Emitter<ChatState> emit,
  ) async {
    final userMessage = MessageModel.userMessage(event.message);
    final loadingMessage = MessageModel.loadingMessage();

    final messagesWithUser = [...state.messages, userMessage, loadingMessage];
    emit(ChatLoading(messages: messagesWithUser));

    final result = await sendMessageUseCase(event.message);

    result.fold(
      (failure) {
        final messagesWithoutLoading = state.messages
            .where((m) => !m.isLoading)
            .toList();
        final errorBotMessage = MessageModel.botMessage(
          'Maaf, terjadi kesalahan: ${failure.message}',
        );
        final finalMessages = [...messagesWithoutLoading, errorBotMessage];

        saveMessagesUseCase(finalMessages);

        emit(ChatError(messages: finalMessages, errorMessage: failure.message));
      },
      (botMessage) {
        final messagesWithoutLoading = state.messages
            .where((m) => !m.isLoading)
            .toList();
        final finalMessages = [...messagesWithoutLoading, botMessage];

        saveMessagesUseCase(finalMessages);

        emit(ChatLoaded(messages: finalMessages));
      },
    );
  }

  Future<void> _onClearChat(
    ClearChatEvent event,
    Emitter<ChatState> emit,
  ) async {
    await clearChatHistoryUseCase();
    emit(const ChatInitial());
  }
}
