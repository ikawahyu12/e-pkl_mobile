import 'package:e_pkl/data/models/siswa_bimbingan_model.dart';
import 'package:e_pkl/data/repositories/siswa_bimbingan_repository.dart';
import 'package:e_pkl/features/guru/monitoring/monitoring_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _SiswaRepositoryFake implements SiswaBimbinganRepository {
  int jumlah = 8;
  int jumlahPermintaan = 0;

  @override
  Future<List<SiswaBimbingan>> ambilDaftar() async => const [];

  @override
  Future<SiswaBimbingan> ambilDetail(String id) async =>
      throw UnimplementedError();

  @override
  Future<int> ambilJumlahSiswaTerpantau() async {
    jumlahPermintaan++;
    return jumlah;
  }
}

void main() {
  testWidgets('loads real student total and refreshes it periodically', (
    tester,
  ) async {
    final repository = _SiswaRepositoryFake();
    await tester.pumpWidget(
      MaterialApp(home: MonitoringPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('8 siswa terpantau'), findsOneWidget);
    expect(repository.jumlahPermintaan, 1);

    repository.jumlah = 11;
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();

    expect(find.text('11 siswa terpantau'), findsOneWidget);
    expect(repository.jumlahPermintaan, 2);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
