import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utils/date_formatter.dart';
import '../models/mata_kuliah.dart';
import '../models/tugas.dart';
import '../viewmodels/tugas_viewmodel.dart';
import 'widgets/liquid_glass_container.dart';

class TugasDashboardPage extends StatefulWidget {
  final List<MataKuliah> daftarMataKuliah;
  final String backgroundAssetPath;

  const TugasDashboardPage({
    super.key,
    required this.daftarMataKuliah,
    this.backgroundAssetPath = 'assets/images/campus_bg.jpg',
  });

  @override
  State<TugasDashboardPage> createState() => _TugasDashboardPageState();
}

class _TugasDashboardPageState extends State<TugasDashboardPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  Timer? _deadlineWatcher;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<TugasViewModel>().loadTugas();
      }
    });
    _deadlineWatcher = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        context.read<TugasViewModel>().refreshSilently();
      }
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _deadlineWatcher?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(TugasViewModel vm, String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) {
        vm.setSearchKeyword(value);
      }
    });
  }

  Future<void> _imporTemplateSemester(TugasViewModel vm) async {
    if (widget.daftarMataKuliah.isEmpty) return;
    final sekarang = DateTime.now();
    final mkPertama = widget.daftarMataKuliah.first;
    final mkKedua = widget.daftarMataKuliah.length > 1
        ? widget.daftarMataKuliah[1]
        : mkPertama;

    await vm.tambahTugas(
      Tugas(
        mataKuliahId: mkPertama.id!,
        judulTugas: 'Laporan Praktikum Minggu 1',
        deskripsi: 'Ringkasan hasil percobaan dan analisis',
        tenggat: sekarang.add(const Duration(hours: 18)),
        namaMataKuliah: mkPertama.namaMataKuliah,
        kodeMataKuliah: mkPertama.kodeMataKuliah,
      ),
    );
    await vm.tambahTugas(
      Tugas(
        mataKuliahId: mkKedua.id!,
        judulTugas: 'Proyek Kelompok Awal Semester',
        deskripsi: 'Pembagian modul dan rancangan arsitektur',
        tenggat: sekarang.add(const Duration(days: 2)),
        namaMataKuliah: mkKedua.namaMataKuliah,
        kodeMataKuliah: mkKedua.kodeMataKuliah,
      ),
    );
  }

  BoxDecoration _glassSurfaceDecoration({
    double radius = 16,
    double alphaTop = 0.56,
    double alphaBottom = 0.36,
  }) {
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: alphaTop),
          Colors.white.withValues(alpha: alphaBottom),
        ],
      ),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.45),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  Future<void> _bukaDialogTambahTugas() async {
    final vm = context.read<TugasViewModel>();
    final judulController = TextEditingController();
    final deskripsiController = TextEditingController();
    int? selectedMatkulId = widget.daftarMataKuliah.isNotEmpty
        ? widget.daftarMataKuliah.first.id
        : null;
    DateTime tenggatDipilih = DateTime.now().add(const Duration(days: 2));
    String? validasiError;

    final hasil = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.35),
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: LiquidGlassContainer(
                  borderRadius: 26,
                  blurSigma: 8,
                  fillAlphaTop: 0.88,
                  fillAlphaBottom: 0.78,
                  padding: const EdgeInsets.all(24),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tambah Tugas Kuliah',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: judulController,
                          decoration: _inputDecoration('Judul Tugas'),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: deskripsiController,
                          maxLines: 2,
                          decoration: _inputDecoration('Deskripsi (opsional)'),
                        ),
                        const SizedBox(height: 12),
                        if (widget.daftarMataKuliah.isNotEmpty)
                          DropdownButtonFormField<int>(
                            initialValue: selectedMatkulId,
                            decoration: _inputDecoration('Mata Kuliah'),
                            items: widget.daftarMataKuliah
                                .map(
                                  (mk) => DropdownMenuItem<int>(
                                    value: mk.id,
                                    child: Text(
                                      '${mk.kodeMataKuliah} - ${mk.namaMataKuliah}',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              setDialogState(() => selectedMatkulId = value);
                            },
                          ),
                        const SizedBox(height: 12),
                        InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: tenggatDipilih,
                              firstDate: DateTime(2024),
                              lastDate: DateTime(2030),
                            );
                            if (picked != null) {
                              setDialogState(() {
                                tenggatDipilih = DateTime(
                                  picked.year,
                                  picked.month,
                                  picked.day,
                                  23,
                                  59,
                                );
                              });
                            }
                          },
                          child: InputDecorator(
                            decoration: _inputDecoration('Tenggat'),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DateFormatter.formatTanggalWaktu(
                                    tenggatDipilih,
                                  ),
                                  style: const TextStyle(
                                    color: Color(0xFF0F172A),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                  color: Color(0xFF334155),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (validasiError != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            validasiError!,
                            style: const TextStyle(
                              color: Color(0xFFB91C1C),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.of(dialogContext).pop(false),
                              child: const Text('Batal'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF0F172A),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () async {
                                if (judulController.text.trim().isEmpty) {
                                  setDialogState(() {
                                    validasiError =
                                        'Judul tugas wajib diisi.';
                                  });
                                  return;
                                }
                                if (selectedMatkulId == null) {
                                  setDialogState(() {
                                    validasiError =
                                        'Mata kuliah belum tersedia.';
                                  });
                                  return;
                                }

                                final matkul = widget.daftarMataKuliah
                                    .firstWhere((m) => m.id == selectedMatkulId);
                                final sukses = await vm.tambahTugas(
                                  Tugas(
                                    mataKuliahId: selectedMatkulId!,
                                    judulTugas: judulController.text.trim(),
                                    deskripsi: deskripsiController.text.trim(),
                                    tenggat: tenggatDipilih,
                                    namaMataKuliah: matkul.namaMataKuliah,
                                    kodeMataKuliah: matkul.kodeMataKuliah,
                                  ),
                                );
                                if (dialogContext.mounted && sukses) {
                                  Navigator.of(dialogContext).pop(true);
                                }
                              },
                              child: const Text('Simpan Tugas'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    judulController.dispose();
    deskripsiController.dispose();
    if (hasil == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tugas berhasil ditambahkan')),
      );
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.72),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.12)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TugasViewModel>();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            widget.backgroundAssetPath,
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 920,
                    maxHeight: 740,
                  ),
                  child: LiquidGlassContainer(
                    borderRadius: 30,
                    blurSigma: 2.5,
                    fillAlphaTop: 0.24,
                    fillAlphaBottom: 0.10,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(vm),
                        const SizedBox(height: 16),
                        _buildFilterBar(vm),
                        const SizedBox(height: 14),
                        _buildRingkasanRow(vm),
                        const SizedBox(height: 16),
                        Expanded(child: _buildKontenDaftar(vm)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 28,
            bottom: 28,
            child: Tooltip(
              message: 'Tambah Tugas',
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _bukaDialogTambahTugas,
                  child: const LiquidGlassContainer(
                    width: 64,
                    height: 64,
                    borderRadius: 32,
                    blurSigma: 2.5,
                    fillAlphaTop: 0.30,
                    fillAlphaBottom: 0.14,
                    child: Center(
                      child: Icon(
                        Icons.add,
                        size: 30,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(TugasViewModel vm) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: _glassSurfaceDecoration(radius: 18),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pengelola Tugas Kuliah',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Pantau tenggat dan progres mata kuliah',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              width: 220,
              decoration: _glassSurfaceDecoration(radius: 14),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => _onSearchChanged(vm, value),
                style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
                decoration: InputDecoration(
                  hintText: 'Cari tugas atau matkul...',
                  hintStyle: const TextStyle(color: Color(0xFF334155)),
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 18,
                    color: Color(0xFF1E293B),
                  ),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close, size: 16),
                          onPressed: () {
                            _searchController.clear();
                            _searchDebounce?.cancel();
                            vm.setSearchKeyword('');
                          },
                        ),
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            if (widget.daftarMataKuliah.isNotEmpty)
              Container(
                width: 200,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: _glassSurfaceDecoration(radius: 14),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int?>(
                    value: vm.selectedMataKuliahId,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.filter_list,
                      size: 18,
                      color: Color(0xFF0F172A),
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F172A),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('Semua Matkul'),
                      ),
                      ...widget.daftarMataKuliah.map(
                        (mk) => DropdownMenuItem<int?>(
                          value: mk.id,
                          child: Text(
                            '${mk.kodeMataKuliah} - ${mk.namaMataKuliah}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                    onChanged: (value) => vm.setFilter(
                      ubahMataKuliah: true,
                      mataKuliahId: value,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterBar(TugasViewModel vm) {
    const opsi = [
      (FilterStatusTugas.semua, 'Semua'),
      (FilterStatusTugas.belumSelesai, 'Aktif'),
      (FilterStatusTugas.selesai, 'Selesai'),
      (FilterStatusTugas.terlambat, 'Terlambat'),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: opsi.map((item) {
        final aktif = vm.filterStatus == item.$1;
        return ChoiceChip(
          label: Text(item.$2),
          selected: aktif,
          showCheckmark: false,
          selectedColor: const Color(0xFF0F172A),
          backgroundColor: Colors.white.withValues(alpha: 0.68),
          labelStyle: TextStyle(
            color: aktif ? Colors.white : const Color(0xFF0F172A),
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
          side: BorderSide(
            color: Colors.white.withValues(alpha: 0.7),
          ),
          onSelected: (_) => vm.setFilter(status: item.$1),
        );
      }).toList(),
    );
  }

  Widget _buildRingkasanRow(TugasViewModel vm) {
    final r = vm.ringkasan;
    return LayoutBuilder(
      builder: (context, constraints) {
        final items = [
          ('Total', '${r.total}', const Color(0xFF0F172A)),
          ('Aktif', '${r.belumSelesai}', const Color(0xFF0369A1)),
          ('Selesai', '${r.selesai}', const Color(0xFF15803D)),
          ('Terlambat', '${r.terlambat}', const Color(0xFFB91C1C)),
        ];

        Widget buildCard((String, String, Color) item) {
          return Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: _glassSurfaceDecoration(radius: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.$2,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: item.$3,
                  ),
                ),
                Text(
                  item.$1,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          );
        }

        if (constraints.maxWidth < 560) {
          return Column(
            children: [
              Row(
                children: [
                  Expanded(child: buildCard(items[0])),
                  Expanded(child: buildCard(items[1])),
                ],
              ),
              Row(
                children: [
                  Expanded(child: buildCard(items[2])),
                  Expanded(child: buildCard(items[3])),
                ],
              ),
            ],
          );
        }

        return Row(
          children: items
              .map((item) => Expanded(child: buildCard(item)))
              .toList(),
        );
      },
    );
  }

  Widget _buildKontenDaftar(TugasViewModel vm) {
    if (vm.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (vm.errorMessage != null) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                vm.errorMessage!,
                style: const TextStyle(
                  color: Color(0xFFB91C1C),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: vm.loadTugas,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (vm.daftarTugas.isEmpty) {
      final adaFilter = vm.keyword.isNotEmpty ||
          vm.filterStatus != FilterStatusTugas.semua ||
          vm.selectedMataKuliahId != null;

      return Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          decoration: _glassSurfaceDecoration(radius: 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                adaFilter
                    ? 'Tidak ada tugas yang cocok dengan filter.'
                    : 'Belum ada tugas kuliah yang tercatat.',
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                    ),
                    onPressed: adaFilter
                        ? () {
                            _searchController.clear();
                            _searchDebounce?.cancel();
                            vm.resetFilter();
                          }
                        : _bukaDialogTambahTugas,
                    child: Text(
                      adaFilter ? 'Reset Filter' : 'Tambah Tugas Pertama',
                    ),
                  ),
                  if (!adaFilter && widget.daftarMataKuliah.isNotEmpty)
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0F172A),
                        side: const BorderSide(color: Color(0xFF0F172A)),
                      ),
                      onPressed: () => _imporTemplateSemester(vm),
                      child: const Text('Impor Jadwal / Template Semester'),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: vm.daftarTugas.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final tugas = vm.daftarTugas[index];
        final sekarang = DateTime.now();
        final sisaJam = tugas.tenggat.difference(sekarang).inHours;
        final labelTenggat = DateFormatter.formatLabelTenggat(
          tugas.tenggat,
          selesai: tugas.selesai,
          sekarang: sekarang,
        );
        final warnaLabel = tugas.selesai
            ? const Color(0xFF15803D)
            : tugas.isTerlambat(sekarang)
                ? const Color(0xFFB91C1C)
                : sisaJam < 24
                    ? const Color(0xFFDC2626)
                    : sisaJam < 72
                        ? const Color(0xFFB45309)
                        : const Color(0xFF0369A1);

        return RepaintBoundary(
          child: Container(
            decoration: _glassSurfaceDecoration(radius: 16),
            child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            leading: Checkbox(
              value: tugas.selesai,
              activeColor: const Color(0xFF0F172A),
              onChanged: (_) => vm.toggleStatusTugas(tugas),
            ),
            title: Text(
              tugas.judulTugas,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F172A),
                decoration:
                    tugas.selesai ? TextDecoration.lineThrough : TextDecoration.none,
              ),
            ),
            subtitle: Text(
              '${tugas.namaMataKuliah ?? 'Mata Kuliah'} • ${DateFormatter.formatTanggalWaktu(tugas.tenggat)}',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF334155),
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: warnaLabel.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    labelTenggat,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: warnaLabel,
                    ),
                  ),
                ),
                if (tugas.id != null)
                  IconButton(
                    tooltip: 'Hapus tugas',
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: Color(0xFF475569),
                    ),
                    onPressed: () => vm.hapusTugas(tugas.id!),
                  ),
              ],
            ),
          ),
        ),
      );
      },
    );
  }
}
