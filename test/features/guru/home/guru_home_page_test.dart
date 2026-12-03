import 'package:intl/date_symbol_data_local.dart';
import 'package:e_pkl/data/models/dashboard_guru_model.dart';
import 'package:e_pkl/data/models/jurnal_model.dart';
import 'package:e_pkl/data/repositories/dashboard_guru_repository.dart';
import 'package:e_pkl/data/repositories/agenda_repository_api.dart';
import 'package:e_pkl/data/repositories/jurnal_guru_repository.dart';
import 'package:e_pkl/data/repositories/guru_presensi_repository_api.dart';
import 'package:e_pkl/data/repositories/instansi_repository.dart';
import 'package:e_pkl/features/guru/home/guru_home_page.dart';
import 'package:e_pkl/features/guru/agenda/agenda_page.dart';
import 'package:e_pkl/features/guru/agenda/agenda_data.dart';
import 'package:e_pkl/features/guru/presensi/buat_presensi.dart';
import 'package:e_pkl/shared/utils/guru_navigasi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_pkl/features/guru/penilaian/daftar_penilaian.dart';

const _data = DashboardGuru(
  jumlahSiswa: 12,
  persenKehadiran: 85,
  jumlahJurnal: 8,
  jumlahPenilaian: 10,
  jurnalMenunggu: 3,
  notifikasiBelumDibaca: 3,
);

class _RepoFake implements DashboardGuruRepository {
  final Future<DashboardGuru> Function() _ambil;
  _RepoFake(this._ambil);

  @override
  Future<DashboardGuru> ambilDashboard() => _ambil();
}

class _JurnalRepositoryFake implements JurnalGuruRepository {
  final List<JurnalModel> jurnal;
  final bool gagal;

  _JurnalRepositoryFake({this.jurnal = const [], this.gagal = false});

  @override
  Future<List<JurnalModel>> ambilDaftar() async {
    if (gagal) throw Exception('network unavailable');
    return jurnal;
  }

  @override
  Future<JurnalModel> ambilDetail(String id) => throw UnimplementedError();

  @override
  Future<Map<String, String>> dokumentasiHeaders() async => const {};
}

JurnalModel _jurnal({
  required String id,
  required String namaSiswa,
  required String judul,
  required String tanggal,
}) {
  return JurnalModel(
    id: id,
    penempatanId: 1,
    namaSiswa: namaSiswa,
    nisn: '12345',
    tanggal: tanggal,
    judul: judul,
    kegiatan: 'Kegiatan',
    hasil: null,
    kendala: null,
    dokumentasi: const [],
  );
}

class _AgendaRepositoryFake implements AgendaRepository {
  final List<AgendaInstansiOption> options;

  _AgendaRepositoryFake({this.options = const []});

  @override
  Future<List<AgendaItem>> ambilAgenda({
    required DateTime dari,
    required DateTime sampai,
  }) async => [];

  @override
  Future<Map<String, List<AgendaItem>>> ambilRentang(
    DateTime dari,
    DateTime sampai,
  ) async => {};

  @override
  Future<List<AgendaInstansiOption>> ambilOpsi([DateTime? tanggal]) async =>
      options;

  @override
  Future<AgendaItem> tambah({
    required int instansiId,
    required List<int> siswaIds,
    required DateTime tanggal,
    required String jamMulai,
    required String jamSelesai,
    String? catatan,
  }) => throw UnimplementedError();

  @override
  Future<AgendaItem> ubahStatus({
    required int id,
    required StatusAgenda status,
    String? alasanPembatalan,
  }) => throw UnimplementedError();

  @override
  Future<void> hapus(int id) => throw UnimplementedError();
}

class _InstansiRepositoryFake implements InstansiRepository {
  @override
  Future<List<InstansiOption>> ambilDaftar() async => const [
    InstansiOption(id: 12, nama: 'Instansi Uji'),
  ];
}

class _GuruPresensiRepositoryFake implements GuruPresensiRepository {
  int? instansiId;
  List<int>? siswaIds;
  DateTime? tanggal;
  String? jamMasukMulai;
  String? jamMasukSelesai;
  String? jamPulangMulai;
  String? jamPulangSelesai;

  @override
  Future<int> bukaSesi({
    required int instansiId,
    required List<int> siswaIds,
    required DateTime tanggal,
    required String jamMasukMulai,
    required String jamMasukSelesai,
    required String jamPulangMulai,
    required String jamPulangSelesai,
  }) async {
    this.instansiId = instansiId;
    this.siswaIds = siswaIds;
    this.tanggal = tanggal;
    this.jamMasukMulai = jamMasukMulai;
    this.jamMasukSelesai = jamMasukSelesai;
    this.jamPulangMulai = jamPulangMulai;
    this.jamPulangSelesai = jamPulangSelesai;
    return 17;
  }
}

/// Pasang beranda di dalam MaterialApp. Halaman tujuan diganti halaman
/// polos yang menampilkan nama rutenya.
Future<List<int>> _pasang(
  WidgetTester tester, {
  DashboardGuruRepository? repo,
  AgendaRepository? agendaRepository,
  JurnalGuruRepository? jurnalRepository,
}) async {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final tabDipilih = <int>[];
  await tester.pumpWidget(
    MaterialApp(
      key: UniqueKey(),
      onGenerateRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (_) => settings.name == '/'
            ? GuruHomePage(
                repository: repo ?? _RepoFake(() async => _data),
                agendaRepository: agendaRepository,
                jurnalRepository:
                    jurnalRepository ??
                    _JurnalRepositoryFake(
                      jurnal: [
                        _jurnal(
                          id: '42',
                          namaSiswa: 'Siswa Jurnal',
                          judul: 'Jurnal Terbaru dari API',
                          tanggal: '2026-12-01',
                        ),
                      ],
                    ),
                onPindahTab: tabDipilih.add,
              )
            : settings.name == '/guru/presensi'
            ? const BuatPresensiPage()
            : Scaffold(body: Text('Halaman ${settings.name}')),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tabDipilih;
}

void main() {
  setUpAll(() => initializeDateFormatting('id_ID', null));
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  group('GuruHomePage', () {
    testWidgets('menampilkan sapaan, statistik, menu cepat, dan info', (
      tester,
    ) async {
      await _pasang(tester);

      expect(find.text('Halo,\nGuru Pembimbing'), findsOneWidget);
      expect(find.text('Siswa Bimbingan'), findsOneWidget);
      expect(find.text('Kehadiran'), findsOneWidget);
      expect(find.text('Menu Cepat'), findsOneWidget);
      expect(find.text('Presensi'), findsOneWidget);
      expect(find.text('Informasi Jurnal'), findsOneWidget);
      expect(find.text('Agenda'), findsOneWidget);
      expect(find.text('Informasi Terbaru'), findsOneWidget);
      expect(
        find.text('Siswa Jurnal • Jurnal Terbaru dari API • 2026-12-01'),
        findsOneWidget,
      );
    });

    testWidgets('titik notifikasi hanya muncul jika ada yang belum dibaca', (
      tester,
    ) async {
      await _pasang(tester);
      expect(find.byKey(const ValueKey('titik-notifikasi')), findsOneWidget);

      await _pasang(
        tester,
        repo: _RepoFake(
          () async => const DashboardGuru(
            jumlahSiswa: 1,
            persenKehadiran: 100,
            jumlahJurnal: 0,
            jumlahPenilaian: 0,
            jurnalMenunggu: 0,
            notifikasiBelumDibaca: 0,
          ),
        ),
      );
      expect(find.byKey(const ValueKey('titik-notifikasi')), findsNothing);
      expect(
        find.text('Siswa Jurnal • Jurnal Terbaru dari API • 2026-12-01'),
        findsOneWidget,
      );
    });

    testWidgets('informasi terbaru menunjukkan kondisi jurnal kosong', (
      tester,
    ) async {
      await _pasang(tester, jurnalRepository: _JurnalRepositoryFake());

      expect(find.text('Belum ada jurnal siswa.'), findsOneWidget);
    });

    testWidgets('informasi terbaru menunjukkan jika API jurnal gagal', (
      tester,
    ) async {
      await _pasang(
        tester,
        jurnalRepository: _JurnalRepositoryFake(gagal: true),
      );

      expect(
        find.text('Informasi jurnal gagal dimuat. Tarik untuk mencoba lagi.'),
        findsOneWidget,
      );
    });

    testWidgets('pintasan tab berpindah tab dan Penilaian membuka halaman', (
      tester,
    ) async {
      final tab = await _pasang(tester);

      await tester.tap(find.text('Siswa Bimbingan'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kehadiran'));
      await tester.pumpAndSettle();

      expect(tab, [1, 2]);

      await tester.tap(find.text('Penilaian').first);
      await tester.pumpAndSettle();

      expect(find.byType(DaftarPenilaianPage), findsOneWidget);
    });

    testWidgets('pintasan halaman membuka tujuan yang benar', (tester) async {
      // Notifikasi menggunakan named route.
      await _pasang(tester);
      await tester.tap(find.byTooltip('Notifikasi'));
      await tester.pumpAndSettle();
      expect(find.text('Halaman /guru/notifikasi'), findsOneWidget);

      // Presensi membuka halaman buatan presensi.
      await _pasang(tester);
      await tester.tap(find.text('Presensi'));
      await tester.pumpAndSettle();
      expect(find.byType(BuatPresensiPage), findsOneWidget);
      expect(find.text('WAKTU CHECK-IN'), findsOneWidget);
      await _pasang(tester);
      await tester.tap(find.text('Informasi Jurnal').first);
      await tester.pumpAndSettle();
      expect(find.text('Informasi Jurnal'), findsOneWidget);

      await _pasang(tester);
      await tester.tap(find.text('Jurnal').first);
      await tester.pumpAndSettle();
      expect(find.text('Informasi Jurnal'), findsOneWidget);

      // Informasi Terbaru tetap menggunakan named route.
      await _pasang(tester);
      await tester.tap(find.text('Informasi Terbaru'));
      await tester.pumpAndSettle();
      expect(find.text('Halaman /guru/jurnal'), findsOneWidget);
    });

    testWidgets('avatar membuka tab Profil', (tester) async {
      final tab = await _pasang(tester);
      await tester.tap(find.byTooltip('Profil'));
      await tester.pumpAndSettle();
      expect(tab, [3]);
    });

    testWidgets('permintaan navigasi berulang tidak membuat halaman dobel', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: (settings) => MaterialPageRoute<void>(
            settings: settings,
            builder: (context) => settings.name == '/'
                ? Scaffold(
                    body: Builder(
                      builder: (context) => TextButton(
                        onPressed: () {
                          GuruNavigasi.buka(context, GuruTujuan.notifikasi);
                          GuruNavigasi.buka(context, GuruTujuan.notifikasi);
                        },
                        child: const Text('Buka notifikasi'),
                      ),
                    ),
                  )
                : Scaffold(body: Text('Halaman ${settings.name}')),
          ),
        ),
      );
      await tester.tap(find.text('Buka notifikasi'));
      await tester.pumpAndSettle();
      expect(find.text('Halaman /guru/notifikasi'), findsOneWidget);

      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      expect(find.text('Buka notifikasi'), findsOneWidget);
    });

    testWidgets('Agenda membuka halaman AgendaPage', (tester) async {
      await _pasang(tester, agendaRepository: _AgendaRepositoryFake());
      await tester.tap(find.text('Agenda'));
      await tester.pumpAndSettle();

      expect(find.byType(AgendaPage), findsOneWidget);
      expect(find.text('Agenda'), findsOneWidget);
    });

    testWidgets('gagal memuat -> tombol Coba lagi memuat ulang', (
      tester,
    ) async {
      var panggilan = 0;
      await _pasang(
        tester,
        repo: _RepoFake(() async {
          panggilan++;
          if (panggilan == 1) throw Exception('offline');
          return _data;
        }),
      );

      expect(
        find.text('Gagal memuat beranda. Periksa koneksi Anda.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Coba lagi'));
      await tester.pumpAndSettle();
      expect(find.text('Halo,\nGuru Pembimbing'), findsOneWidget);
      expect(panggilan, 2);
    });

    testWidgets('layar sempit 320dp tidak overflow', (tester) async {
      await _pasang(tester);
      tester.view.physicalSize = const Size(320 * 3, 640 * 3);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('DashboardGuru', () {
    test('fromJson membaca angka & default 0', () {
      final d = DashboardGuru.fromJson({
        'jumlah_siswa': 12,
        'persen_kehadiran': 85.0,
        'jurnal_menunggu': 2,
      });
      expect(d.jumlahSiswa, 12);
      expect(d.persenKehadiran, 85);
      expect(d.jumlahJurnal, 0);
      expect(d.infoTerbaru, 'Terdapat 2 jurnal yang menunggu validasi.');
      expect(d.adaNotifikasiBaru, isFalse);
    });
  });

  testWidgets('Buat Presensi mengirim sesi dan siswa terpilih ke repository', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final presensiRepository = _GuruPresensiRepositoryFake();
    final date = DateTime.now();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => BuatPresensiPage(
                    agendaRepository: _AgendaRepositoryFake(
                      options: const [
                        AgendaInstansiOption(
                          id: 12,
                          nama: 'Instansi Uji',
                          alamat: 'Jalan Uji',
                          siswa: [AgendaSiswaOption(id: 4, nama: 'Siswa Uji')],
                        ),
                      ],
                    ),
                    instansiRepository: _InstansiRepositoryFake(),
                    presensiRepository: presensiRepository,
                  ),
                ),
              ),
              child: const Text('Buka form presensi'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka form presensi'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Simpan Presensi'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Simpan Presensi'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(presensiRepository.instansiId, 12);
    expect(presensiRepository.siswaIds, [4]);
    expect(presensiRepository.tanggal?.year, date.year);
    expect(presensiRepository.jamMasukMulai, '07:00');
    expect(presensiRepository.jamMasukSelesai, '09:00');
    expect(presensiRepository.jamPulangMulai, '12:00');
    expect(presensiRepository.jamPulangSelesai, '16:00');
  });
}
