import 'package:hive/hive.dart';
import '../../domain/entities/message_entity.dart';

part 'message_hive_model.g.dart';

@HiveType(typeId: 0)
class MessageHiveModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String text;

  @HiveField(2)
  final int typeIndex; // 0 = user, 1 = bot

  @HiveField(3)
  final DateTime timestamp;

  MessageHiveModel({
    required this.id,
    required this.text,
    required this.typeIndex,
    required this.timestamp,
  });

  factory MessageHiveModel.fromEntity(MessageEntity entity) {
    return MessageHiveModel(
      id: entity.id,
      text: entity.text,
      typeIndex: entity.type == MessageType.user ? 0 : 1,
      timestamp: entity.timestamp,
    );
  }

  MessageEntity toEntity() {
    return MessageEntity(
      id: id,
      text: text,
      type: typeIndex == 0 ? MessageType.user : MessageType.bot,
      timestamp: timestamp,
    );
  }
}
