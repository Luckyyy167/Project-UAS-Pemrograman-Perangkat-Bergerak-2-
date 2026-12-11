import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/mata_kuliah.dart';
import 'models/statistik_tugas.dart';
import 'models/tugas.dart';
import 'repositories/mata_kuliah_repository.dart';
import 'repositories/tugas_repository.dart';
import 'viewmodels/tugas_viewmodel.dart';
import 'views/tugas_dashboard_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  final TugasRepository? tugasRepository;
  final List<MataKuliah>? daftarMataKuliah;

  const MyApp({
    super.key,
    this.tugasRepository,
    this.daftarMataKuliah,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final TugasRepository _repository;
  List<MataKuliah> _daftarMataKuliah = const [];

  @override
  void initState() {
    super.initState();
    _repository = widget.tugasRepository ??
        (kIsWeb ? _WebMemoryTugasRepository() : TugasRepository());
    _muatMataKuliah();
  }

  Future<void> _muatMataKuliah() async {
    if (widget.daftarMataKuliah != null) {
      _daftarMataKuliah = widget.daftarMataKuliah!;
      return;
    }

    if (kIsWeb) {
      _daftarMataKuliah = const [
        MataKuliah(
          id: 1,
          kodeMataKuliah: 'IF101',
          namaMataKuliah: 'Basis Data',
          namaDosen: 'Dosen Basis Data',
        ),
        MataKuliah(
          id: 2,
          kodeMataKuliah: 'IF202',
          namaMataKuliah: 'Pemrograman Bergerak',
          namaDosen: 'Dosen Mobile',
        ),
      ];
      return;
    }

    final hasil = await MataKuliahRepository().getAllMataKuliah();
    if (mounted) {
      setState(() => _daftarMataKuliah = hasil);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<TugasViewModel>(
      create: (_) => TugasViewModel(repository: _repository),
      child: MaterialApp(
        title: 'Pengelola Tugas Kuliah',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0284C7)),
        ),
        home: TugasDashboardPage(daftarMataKuliah: _daftarMataKuliah),
      ),
    );
  }
}

// Penyimpanan sementara di memori agar preview web (Chrome) tetap berjalan tanpa sqflite.
class _WebMemoryTugasRepository extends TugasRepository {
  final List<Tugas> _items = [];
  int _nextId = 1;

  @override
  Future<int> tambahTugas(Tugas tugas) async {
    final baru = tugas.copyWith(id: _nextId++);
    _items.add(baru);
    return baru.id!;
  }

  @override
  Future<int> ubahTugas(Tugas tugas) async {
    final idx = _items.indexWhere((t) => t.id == tugas.id);
    if (idx != -1) {
      _items[idx] = tugas;
      return 1;
    }
    return 0;
  }

  @override
  Future<int> ubahStatusTugas(
    int id,
    bool selesai, {
    DateTime? waktuSelesai,
  }) async {
    final idx = _items.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(selesai: selesai);
      return 1;
    }
    return 0;
  }

  @override
  Future<int> hapusTugas(int id) async {
    _items.removeWhere((t) => t.id == id);
    return 1;
  }

  @override
  Future<List<Tugas>> cariDanFilterTugas({
    String? keyword,
    int? mataKuliahId,
    bool? selesai,
    bool? hanyaTerlambat,
    bool kecualikanTerlambat = false,
    UrutanTugas urutan = UrutanTugas.tenggatTerdekat,
    DateTime? sekarang,
  }) async {
    final q = (keyword ?? '').trim().toLowerCase();
    final hasil = _items.where((t) {
      if (q.isNotEmpty) {
        final cocok = t.judulTugas.toLowerCase().contains(q) ||
            t.deskripsi.toLowerCase().contains(q) ||
            (t.namaMataKuliah?.toLowerCase().contains(q) ?? false);
        if (!cocok) return false;
      }
      if (mataKuliahId != null && t.mataKuliahId != mataKuliahId) return false;
      if (hanyaTerlambat == true && !t.isTerlambat(sekarang)) return false;
      if (selesai != null && t.selesai != selesai) return false;
      return true;
    }).toList();

    hasil.sort((a, b) {
      if (a.selesai != b.selesai) return a.selesai ? 1 : -1;
      return a.tenggat.compareTo(b.tenggat);
    });
    return hasil;
  }

  @override
  Future<TugasRingkasan> getRingkasanTugas({DateTime? sekarang}) async {
    final total = _items.length;
    final selesai = _items.where((t) => t.selesai).length;
    final terlambat = _items.where((t) => t.isTerlambat(sekarang)).length;
    return TugasRingkasan(
      total: total,
      selesai: selesai,
      belumSelesai: total - selesai,
      terlambat: terlambat,
    );
  }

  @override
  Future<List<Tugas>> getTugasMendekatiTenggat({
    int limit = 5,
    Duration? rentang,
    bool sertakanTerlambat = true,
    DateTime? sekarang,
  }) async {
    return _items.where((t) => !t.selesai).take(limit).toList();
  }

  @override
  Future<List<StatistikBulananTugas>> getStatistikBulanan({
    int jumlahBulan = 6,
    DateTime? akhirBulan,
    bool isiBulanKosong = true,
    DateTime? sekarang,
  }) async {
    return const [];
  }

  @override
  Future<List<RingkasanMataKuliah>> getRingkasanPerMataKuliah({
    DateTime? sekarang,
  }) async {
    return const [];
  }
}
