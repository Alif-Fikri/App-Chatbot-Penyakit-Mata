import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/message_model.dart';

abstract class ChatRemoteDataSource {
  Future<MessageModel> sendMessage(String message);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final http.Client client;

  ChatRemoteDataSourceImpl({required this.client});

  @override
  Future<MessageModel> sendMessage(String message) async {
    try {
      final response = await client
          .post(
            Uri.parse('${ApiConstants.baseUrl}${ApiConstants.chatEndpoint}'),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'message': message}),
          )
          .timeout(ApiConstants.connectionTimeout);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        return MessageModel.fromJson(jsonData);
      } else {
        throw ServerException(
          'Gagal mengirim pesan. Status: ${response.statusCode}',
        );
      }
    } on ServerException {
      rethrow;
    } catch (e) {
      throw NetworkException(
        'Tidak dapat terhubung ke server: ${e.toString()}',
      );
    }
  }
}

class ChatMockDataSourceImpl implements ChatRemoteDataSource {
  @override
  Future<MessageModel> sendMessage(String message) async {
    await Future.delayed(const Duration(seconds: 1));
    String response = _generateMockResponse(message);

    return MessageModel.botMessage(response);
  }

  String _generateMockResponse(String message) {
    final lowerMessage = message.toLowerCase();

    if (lowerMessage.contains('halo') ||
        lowerMessage.contains('hai') ||
        lowerMessage.contains('hi')) {
      return 'Halo! Saya adalah asisten chatbot untuk penyakit mata. Ada yang bisa saya bantu hari ini?';
    } else if (lowerMessage.contains('katarak')) {
      return 'Katarak adalah kondisi di mana lensa mata menjadi keruh, menyebabkan penglihatan kabur. Gejala utama meliputi:\n\n• Penglihatan kabur atau berkabut\n• Sensitif terhadap cahaya\n• Sulit melihat di malam hari\n• Warna terlihat pudar\n\nSebaiknya konsultasikan dengan dokter mata untuk penanganan lebih lanjut.';
    } else if (lowerMessage.contains('glaukoma')) {
      return 'Glaukoma adalah kelompok penyakit mata yang merusak saraf optik, sering dikaitkan dengan tekanan mata tinggi. Tipe-tipe glaukoma:\n\n• Glaukoma sudut terbuka\n• Glaukoma sudut tertutup\n• Glaukoma kongenital\n\nPemeriksaan mata rutin sangat penting untuk deteksi dini.';
    } else if (lowerMessage.contains('mata merah')) {
      return 'Mata merah bisa disebabkan oleh berbagai faktor:\n\n• Konjungtivitis (infeksi/alergi)\n• Mata kering\n• Iritasi\n• Kelelahan mata\n\nJika mata merah disertai nyeri atau gangguan penglihatan, segera periksakan ke dokter.';
    } else if (lowerMessage.contains('rabun') ||
        lowerMessage.contains('miopi')) {
      return 'Rabun jauh (miopi) adalah kondisi di mana objek jauh terlihat kabur. Penanganan meliputi:\n\n• Kacamata\n• Lensa kontak\n• LASIK atau operasi refraktif\n\nPemeriksaan mata rutin disarankan untuk memantau kondisi.';
    } else {
      return 'Terima kasih atas pertanyaan Anda tentang "$message". Untuk informasi lebih akurat mengenai kondisi mata, silakan konsultasikan dengan dokter spesialis mata. Ada pertanyaan lain yang bisa saya bantu?';
    }
  }
}
