import '../../domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.text,
    required super.type,
    required super.timestamp,
    super.isLoading,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      text: json['response'] ?? json['message'] ?? '',
      type: MessageType.bot,
      timestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'message': text,
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory MessageModel.userMessage(String text) {
    return MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      type: MessageType.user,
      timestamp: DateTime.now(),
    );
  }

  factory MessageModel.botMessage(String text) {
    return MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      type: MessageType.bot,
      timestamp: DateTime.now(),
    );
  }

  factory MessageModel.loadingMessage() {
    return MessageModel(
      id: 'loading_${DateTime.now().millisecondsSinceEpoch}',
      text: '',
      type: MessageType.bot,
      timestamp: DateTime.now(),
      isLoading: true,
    );
  }
}
