import 'package:equatable/equatable.dart';

enum MessageType { user, bot }

class MessageEntity extends Equatable {
  final String id;
  final String text;
  final MessageType type;
  final DateTime timestamp;
  final bool isLoading;

  const MessageEntity({
    required this.id,
    required this.text,
    required this.type,
    required this.timestamp,
    this.isLoading = false,
  });

  @override
  List<Object?> get props => [id, text, type, timestamp, isLoading];
}
