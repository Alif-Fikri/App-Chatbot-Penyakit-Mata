import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/message_entity.dart';

abstract class ChatRepository {
  Future<Either<Failure, MessageEntity>> sendMessage(String message);
  Future<Either<Failure, List<MessageEntity>>> getChatHistory();
  Future<Either<Failure, void>> saveMessage(MessageEntity message);
  Future<Either<Failure, void>> saveMessages(List<MessageEntity> messages);
  Future<Either<Failure, void>> clearChatHistory();
}
