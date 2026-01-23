import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import 'features/chat/data/datasources/chat_local_datasource.dart';
import 'features/chat/data/datasources/chat_remote_datasource.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/domain/repositories/chat_repository.dart';
import 'features/chat/domain/usecases/send_message_usecase.dart';
import 'features/chat/domain/usecases/get_chat_history_usecase.dart';
import 'features/chat/domain/usecases/save_messages_usecase.dart';
import 'features/chat/domain/usecases/clear_chat_history_usecase.dart';
import 'features/chat/presentation/bloc/chat_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  sl.registerFactory(
    () => ChatBloc(
      sendMessageUseCase: sl(),
      getChatHistoryUseCase: sl(),
      saveMessagesUseCase: sl(),
      clearChatHistoryUseCase: sl(),
    ),
  );

  sl.registerLazySingleton(() => SendMessageUseCase(sl()));
  sl.registerLazySingleton(() => GetChatHistoryUseCase(sl()));
  sl.registerLazySingleton(() => SaveMessagesUseCase(sl()));
  sl.registerLazySingleton(() => ClearChatHistoryUseCase(sl()));

  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(remoteDataSource: sl(), localDataSource: sl()),
  );

  // PRODUCTION: ChatRemoteDataSourceImpl untuk koneksi ke backend
  // DEVELOPMENT: ChatMockDataSourceImpl untuk testing tanpa backend
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(client: sl()), // Real API (Production)
    // () => ChatMockDataSourceImpl(), // Mock (Development)
  );

  sl.registerLazySingleton<ChatLocalDataSource>(
    () => ChatLocalDataSourceImpl(),
  );

  sl.registerLazySingleton(() => http.Client());
}
