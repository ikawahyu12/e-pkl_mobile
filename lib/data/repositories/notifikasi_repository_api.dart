import '../models/notifikasi_model.dart';
import 'guru_api_client.dart';
import 'guru_auth_repository_api.dart';
import 'notifikasi_repository.dart';

class NotifikasiRepositoryApi implements NotifikasiRepository {
  final GuruApiClient _apiClient;

  NotifikasiRepositoryApi({GuruApiClient? apiClient})
    : _apiClient =
          apiClient ?? GuruApiClient(authRepository: GuruAuthRepositoryApi());

  @override
  Future<List<Notifikasi>> ambilNotifikasi() async {
    final response = await _apiClient.send(method: 'GET', path: 'notifikasi');

    final data = response['data'];

    if (data is! List) {
      throw Exception('Format data notifikasi tidak valid.');
    }

    return data.map((item) {
      if (item is! Map) {
        throw Exception('Format item notifikasi tidak valid.');
      }

      return Notifikasi.fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  @override
  Future<void> tandaiDibaca(String id) async {
    await _apiClient.send(method: 'PATCH', path: 'notifikasi/$id/dibaca');
  }

  @override
  Future<void> tandaiSemuaDibaca() async {
    await _apiClient.send(method: 'PATCH', path: 'notifikasi/dibaca-semua');
  }

  @override
  Future<int> jumlahBelumDibaca() async {
    final response = await _apiClient.send(
      method: 'GET',
      path: 'notifikasi/jumlah-belum-dibaca',
    );

    final data = response['data'];

    if (data is! Map || data['jumlah'] is! num) {
      throw Exception('Format jumlah notifikasi tidak valid.');
    }

    return (data['jumlah'] as num).toInt();
  }
}
