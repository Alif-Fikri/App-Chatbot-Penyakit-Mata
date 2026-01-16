import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/message_entity.dart';
import '../repositories/chat_repository.dart';

class SaveMessagesUseCase {
  final ChatRepository repository;

  SaveMessagesUseCase(this.repository);

  Future<Either<Failure, void>> call(List<MessageEntity> messages) async {
    return await repository.saveMessages(messages);
  }
}
