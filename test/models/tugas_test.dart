import 'package:flutter_test/flutter_test.dart';
import 'package:project_uas_kelompok_2/models/tugas.dart';

void main() {
  test('toMap tidak menyertakan kolom hasil join mata kuliah', () {
    final tugas = Tugas(
      id: 1,
      mataKuliahId: 2,
      judulTugas: 'Laporan Praktikum',
      deskripsi: 'Buat ERD dan normalisasi',
      tenggat: DateTime(2026, 12, 20, 23, 59),
      selesai: false,
      namaMataKuliah: 'Basis Data',
      kodeMataKuliah: 'IF101',
    );

    final map = tugas.toMap();

    expect(map['id'], 1);
    expect(map['mata_kuliah_id'], 2);
    expect(map['judul_tugas'], 'Laporan Praktikum');
    expect(map['status'], 0);
    expect(map.containsKey('nama_mata_kuliah'), false);
    expect(map.containsKey('kode_mata_kuliah'), false);
  });

  test('fromMap membaca data tugas beserta kolom opsional mata kuliah', () {
    final tugas = Tugas.fromMap({
      'id': 3,
      'mata_kuliah_id': 5,
      'judul_tugas': 'UTS Mobile',
      'deskripsi': 'Kumpulkan via LMS',
      'tenggat': '2026-12-15T10:00:00.000',
      'status': 1,
      'nama_mata_kuliah': 'Pemrograman Bergerak',
      'kode_mata_kuliah': 'IF302',
    });

    expect(tugas.id, 3);
    expect(tugas.selesai, true);
    expect(tugas.namaMataKuliah, 'Pemrograman Bergerak');
    expect(tugas.kodeMataKuliah, 'IF302');
  });

  test(
    'isTerlambat hanya bernilai true jika belum selesai dan lewat tenggat',
    () {
      final sekarang = DateTime(2026, 12, 7, 12, 0);

      final belumSelesaiLewat = Tugas(
        mataKuliahId: 1,
        judulTugas: 'Makalah',
        deskripsi: 'Bab 1-3',
        tenggat: DateTime(2026, 12, 7, 11, 59),
        selesai: false,
      );

      final sudahSelesaiLewat = belumSelesaiLewat.copyWith(selesai: true);
      final belumLewat = belumSelesaiLewat.copyWith(
        tenggat: DateTime(2026, 12, 8, 12, 0),
      );

      expect(belumSelesaiLewat.isTerlambat(sekarang), true);
      expect(sudahSelesaiLewat.isTerlambat(sekarang), false);
      expect(belumLewat.isTerlambat(sekarang), false);
    },
  );

  test('copyWith mempertahankan field lain saat hanya status yang diubah', () {
    final awal = Tugas(
      id: 7,
      mataKuliahId: 2,
      judulTugas: 'Quiz 1',
      deskripsi: 'Materi minggu 3',
      tenggat: DateTime(2026, 12, 10),
      selesai: false,
      namaMataKuliah: 'Jaringan Komputer',
    );

    final hasil = awal.copyWith(selesai: true);

    expect(hasil.id, 7);
    expect(hasil.judulTugas, 'Quiz 1');
    expect(hasil.namaMataKuliah, 'Jaringan Komputer');
    expect(hasil.selesai, true);
  });

  test('toMap dan fromMap menyimpan kolom selesai_pada, pengingat_aktif, dan notifikasi_dibaca', () {
    final selesaiPada = DateTime(2026, 12, 9, 18, 0);
    final tugas = Tugas(
      id: 10,
      mataKuliahId: 2,
      judulTugas: 'Simulasi VLAN',
      deskripsi: 'Packet Tracer',
      tenggat: DateTime(2026, 12, 10, 23, 59),
      selesai: true,
      selesaiPada: selesaiPada,
      pengingatAktif: false,
      notifikasiDibaca: true,
    );

    final map = tugas.toMap();
    expect(map['selesai_pada'], selesaiPada.toIso8601String());
    expect(map['pengingat_aktif'], 0);
    expect(map['notifikasi_dibaca'], 1);

    final hasil = Tugas.fromMap(map);
    expect(hasil.selesaiPada, selesaiPada);
    expect(hasil.pengingatAktif, isFalse);
    expect(hasil.notifikasiDibaca, isTrue);

    final resetSelesai = hasil.copyWith(selesai: false, clearSelesaiPada: true);
    expect(resetSelesai.selesai, isFalse);
    expect(resetSelesai.selesaiPada, isNull);
  });

  test('statusDinamis dan kategoriPengingat mengelompokkan tugas sesuai tenggat', () {
    final sekarang = DateTime(2026, 12, 10, 12, 0);

    final terlambat = Tugas(
      mataKuliahId: 1,
      judulTugas: 'Telat',
      deskripsi: '',
      tenggat: DateTime(2026, 12, 9, 12, 0),
    );
    final h1 = Tugas(
      mataKuliahId: 1,
      judulTugas: 'Besok',
      deskripsi: '',
      tenggat: DateTime(2026, 12, 11, 10, 0),
    );
    final terjadwal = Tugas(
      mataKuliahId: 1,
      judulTugas: 'Minggu depan',
      deskripsi: '',
      tenggat: DateTime(2026, 12, 15, 23, 59),
    );
    final selesai = terlambat.copyWith(selesai: true);

    expect(terlambat.statusDinamis(sekarang), StatusTugas.terlewat);
    expect(h1.statusDinamis(sekarang), StatusTugas.belumSelesai);
    expect(selesai.statusDinamis(sekarang), StatusTugas.selesai);

    expect(
      terlambat.kategoriPengingat(sekarang: sekarang),
      KategoriPengingatTugas.terlewatiTenggat,
    );
    expect(
      h1.kategoriPengingat(sekarang: sekarang),
      KategoriPengingatTugas.pengingatH1,
    );
    expect(
      terjadwal.kategoriPengingat(sekarang: sekarang),
      KategoriPengingatTugas.terjadwal,
    );
    expect(
      selesai.kategoriPengingat(sekarang: sekarang),
      KategoriPengingatTugas.selesai,
    );
    expect(h1.isMendekatiTenggat(sekarang: sekarang), isTrue);
    expect(terjadwal.isMendekatiTenggat(sekarang: sekarang), isFalse);
    expect(h1.sisaWaktu(sekarang), const Duration(hours: 22));
  });
}
