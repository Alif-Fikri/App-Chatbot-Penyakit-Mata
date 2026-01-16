import 'package:hive/hive.dart';
import '../models/message_hive_model.dart';
import '../../domain/entities/message_entity.dart';

abstract class ChatLocalDataSource {
  Future<List<MessageEntity>> getChatHistory();
  Future<void> saveMessage(MessageEntity message);
  Future<void> saveMessages(List<MessageEntity> messages);
  Future<void> clearChatHistory();
}

class ChatLocalDataSourceImpl implements ChatLocalDataSource {
  static const String _boxName = 'chat_history';

  Box<MessageHiveModel>? _box;

  Future<Box<MessageHiveModel>> get box async {
    if (_box != null && _box!.isOpen) {
      return _box!;
    }
    _box = await Hive.openBox<MessageHiveModel>(_boxName);
    return _box!;
  }

  @override
  Future<List<MessageEntity>> getChatHistory() async {
    final chatBox = await box;
    final messages = chatBox.values.toList();

    messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));

    return messages.map((m) => m.toEntity()).toList();
  }

  @override
  Future<void> saveMessage(MessageEntity message) async {
    final chatBox = await box;
    final hiveModel = MessageHiveModel.fromEntity(message);
    await chatBox.put(message.id, hiveModel);
  }

  @override
  Future<void> saveMessages(List<MessageEntity> messages) async {
    final chatBox = await box;
    final hiveModels = <String, MessageHiveModel>{};

    for (final message in messages) {
      if (!message.isLoading) {
        hiveModels[message.id] = MessageHiveModel.fromEntity(message);
      }
    }

    await chatBox.putAll(hiveModels);
  }

  @override
  Future<void> clearChatHistory() async {
    final chatBox = await box;
    await chatBox.clear();
  }
}
