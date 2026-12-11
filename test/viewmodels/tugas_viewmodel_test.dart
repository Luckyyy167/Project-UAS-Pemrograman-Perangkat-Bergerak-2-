import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/models/statistik_tugas.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';
import 'package:project_uas_kelompok_2/repositories/tugas_repository.dart';
import 'package:project_uas_kelompok_2/viewmodels/tugas_viewmodel.dart';

class _FakeTugasRepository extends TugasRepository {
  final List<Tugas> _items = [];
  int _nextId = 1;
  bool lemparError = false;

  @override
  Future<int> tambahTugas(Tugas tugas) async {
    if (lemparError) throw Exception('gagal simpan');
    final baru = tugas.copyWith(id: _nextId++);
    _items.add(baru);
    return baru.id!;
  }

  @override
  Future<int> ubahStatusTugas(
    int id,
    bool selesai, {
    DateTime? waktuSelesai,
  }) async {
    if (lemparError) throw Exception('gagal ubah status');
    final idx = _items.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(selesai: selesai);
    }
    return idx == -1 ? 0 : 1;
  }

  @override
  Future<int> hapusTugas(int id) async {
    if (lemparError) throw Exception('gagal hapus');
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
    if (lemparError) throw Exception('gagal baca data');
    final q = (keyword ?? '').trim().toLowerCase();
    return _items.where((t) {
      if (q.isNotEmpty && !t.judulTugas.toLowerCase().contains(q)) {
        return false;
      }
      if (mataKuliahId != null && t.mataKuliahId != mataKuliahId) {
        return false;
      }
      if (hanyaTerlambat == true && !t.isTerlambat(sekarang)) {
        return false;
      }
      if (selesai != null && t.selesai != selesai) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<TugasRingkasan> getRingkasanTugas({DateTime? sekarang}) async {
    if (lemparError) throw Exception('gagal ringkasan');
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
    if (lemparError) throw Exception('gagal urgent');
    return _items.where((t) => !t.selesai).take(limit).toList();
  }

  @override
  Future<List<StatistikBulananTugas>> getStatistikBulanan({
    int jumlahBulan = 6,
    DateTime? akhirBulan,
    bool isiBulanKosong = true,
    DateTime? sekarang,
  }) async {
    if (lemparError) throw Exception('gagal statistik');
    return const [];
  }

  @override
  Future<List<RingkasanMataKuliah>> getRingkasanPerMataKuliah({
    DateTime? sekarang,
  }) async {
    if (lemparError) throw Exception('gagal ringkasan matkul');
    return const [];
  }
}

void main() {
  test('tambahTugas memvalidasi judul kosong tanpa memanggil repository', () async {
    final repo = _FakeTugasRepository();
    final vm = TugasViewModel(repository: repo);

    final hasil = await vm.tambahTugas(
      Tugas(
        mataKuliahId: 1,
        judulTugas: '   ',
        deskripsi: 'Kosong',
        tenggat: DateTime(2026, 12, 20),
      ),
    );

    expect(hasil, false);
    expect(vm.errorMessage, 'Judul tugas tidak boleh kosong.');
    expect(vm.daftarTugas, isEmpty);
  });

  test('tambahTugas, toggleStatusTugas, dan hapusTugas memperbarui state dan ringkasan', () async {
    final repo = _FakeTugasRepository();
    final vm = TugasViewModel(repository: repo);

    await vm.tambahTugas(
      Tugas(
        mataKuliahId: 1,
        judulTugas: 'Makalah RPL',
        deskripsi: 'Bab 1',
        tenggat: DateTime(2026, 12, 20),
      ),
    );

    expect(vm.daftarTugas.length, 1);
    expect(vm.ringkasan.total, 1);
    expect(vm.ringkasan.selesai, 0);

    await vm.toggleStatusTugas(vm.daftarTugas.first);
    expect(vm.daftarTugas.first.selesai, true);
    expect(vm.ringkasan.selesai, 1);

    await vm.hapusTugas(vm.daftarTugas.first.id!);
    expect(vm.daftarTugas, isEmpty);
    expect(vm.ringkasan.total, 0);
  });

  test('filter, pencarian, dan resetFilter bekerja sesuai state', () async {
    final repo = _FakeTugasRepository();
    final vm = TugasViewModel(repository: repo);

    await vm.tambahTugas(
      Tugas(
        mataKuliahId: 1,
        judulTugas: 'Basis Data',
        deskripsi: 'ERD',
        tenggat: DateTime(2026, 12, 20),
      ),
    );
    await vm.tambahTugas(
      Tugas(
        mataKuliahId: 2,
        judulTugas: 'Mobile App',
        deskripsi: 'UI',
        tenggat: DateTime(2026, 12, 21),
        selesai: true,
      ),
    );

    await vm.setSearchKeyword('mobile');
    expect(vm.daftarTugas.length, 1);
    expect(vm.daftarTugas.first.judulTugas, 'Mobile App');

    await vm.setFilter(ubahMataKuliah: true, mataKuliahId: 1, status: FilterStatusTugas.belumSelesai);
    expect(vm.daftarTugas, isEmpty);

    await vm.resetFilter();
    expect(vm.keyword, '');
    expect(vm.selectedMataKuliahId, isNull);
    expect(vm.filterStatus, FilterStatusTugas.semua);
    expect(vm.daftarTugas.length, 2);
  });

  test('error dari repository mengisi errorMessage dan mematikan isLoading', () async {
    final repo = _FakeTugasRepository()..lemparError = true;
    final vm = TugasViewModel(repository: repo);

    await vm.loadTugas();

    expect(vm.isLoading, false);
    expect(vm.errorMessage, isNotNull);
  });
}
