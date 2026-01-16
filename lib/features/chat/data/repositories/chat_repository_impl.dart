import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/message_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_local_datasource.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource remoteDataSource;
  final ChatLocalDataSource localDataSource;

  ChatRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, MessageEntity>> sendMessage(String message) async {
    try {
      final result = await remoteDataSource.sendMessage(message);
      return Right(result);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Terjadi kesalahan: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<MessageEntity>>> getChatHistory() async {
    try {
      final messages = await localDataSource.getChatHistory();
      return Right(messages);
    } catch (e) {
      return Left(CacheFailure('Gagal memuat riwayat chat: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> saveMessage(MessageEntity message) async {
    try {
      await localDataSource.saveMessage(message);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Gagal menyimpan pesan: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> saveMessages(
    List<MessageEntity> messages,
  ) async {
    try {
      await localDataSource.saveMessages(messages);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Gagal menyimpan pesan: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> clearChatHistory() async {
    try {
      await localDataSource.clearChatHistory();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure('Gagal menghapus riwayat: ${e.toString()}'));
    }
  }
}
