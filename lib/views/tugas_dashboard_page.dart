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
      border: Border.all(color: Colors.white.withValues(alpha: 0.45), width: 1),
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
                horizontal: 12,
                vertical: 12,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: LiquidGlassContainer(
                  borderRadius: 26,
                  blurSigma: 8,
                  fillAlphaTop: 0.88,
                  fillAlphaBottom: 0.78,
                  padding: const EdgeInsets.all(20),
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
                            isExpanded: true,
                            decoration: _inputDecoration('Mata Kuliah'),
                            items: widget.daftarMataKuliah.map((mk) {
                              return DropdownMenuItem<int>(
                                value: mk.id,
                                child: Text(
                                  '${mk.kodeMataKuliah} - ${mk.namaMataKuliah}',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setDialogState(() {
                                selectedMatkulId = value;
                              });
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
                              children: [
                                Expanded(
                                  child: Text(
                                    DateFormatter.formatTanggalWaktu(
                                      tenggatDipilih,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF0F172A),
                                      fontWeight: FontWeight.w500,
                                    ),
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
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(dialogContext).pop(false);
                              },
                              child: const Text('Batal'),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF0F172A),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () async {
                                if (judulController.text.trim().isEmpty) {
                                  setDialogState(() {
                                    validasiError = 'Judul tugas wajib diisi.';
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
                                    .firstWhere(
                                      (m) => m.id == selectedMatkulId,
                                    );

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
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 700;

          return Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  widget.backgroundAssetPath,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1400),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 8 : 24,
                        vertical: isCompact ? 8 : 20,
                      ),
                      child: LiquidGlassContainer(
                        width: double.infinity,
                        borderRadius: isCompact ? 20 : 30,
                        blurSigma: 2.5,
                        fillAlphaTop: 0.24,
                        fillAlphaBottom: 0.10,
                        padding: EdgeInsets.all(isCompact ? 12 : 24),
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildHeader(vm),
                              SizedBox(height: isCompact ? 12 : 16),
                              _buildFilterBar(vm),
                              SizedBox(height: isCompact ? 10 : 14),
                              _buildRingkasanRow(vm),
                              SizedBox(height: isCompact ? 12 : 16),
                              _buildKontenDaftar(vm),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: isCompact ? 16 : 28,
                bottom: isCompact ? 16 : 28,
                child: Tooltip(
                  message: 'Tambah Tugas',
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _bukaDialogTambahTugas,
                      child: LiquidGlassContainer(
                        width: isCompact ? 54 : 64,
                        height: isCompact ? 54 : 64,
                        borderRadius: isCompact ? 27 : 32,
                        blurSigma: 2.5,
                        fillAlphaTop: 0.30,
                        fillAlphaBottom: 0.14,
                        child: const Center(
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
          );
        },
      ),
    );
  }

  Widget _buildHeader(TugasViewModel vm) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 650;

        final fieldWidth = constraints.maxWidth < 300
            ? constraints.maxWidth
            : compact
            ? 280.0
            : 220.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: _glassSurfaceDecoration(radius: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pengelola Tugas Kuliah',
                    style: TextStyle(
                      fontSize: compact ? 18 : 22,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F172A),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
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
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                SizedBox(
                  width: fieldWidth,
                  child: Container(
                    decoration: _glassSurfaceDecoration(radius: 14),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        _onSearchChanged(vm, value);
                        setState(() {});
                      },
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF0F172A),
                      ),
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
                                  setState(() {});
                                },
                              ),
                        isDense: true,
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.daftarMataKuliah.isNotEmpty)
                  SizedBox(
                    width: fieldWidth,
                    child: Container(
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
                          onChanged: (value) {
                            vm.setFilter(
                              ubahMataKuliah: true,
                              mataKuliahId: value,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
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
          side: BorderSide(color: Colors.white.withValues(alpha: 0.7)),
          onSelected: (_) {
            vm.setFilter(status: item.$1);
          },
        );
      }).toList(),
    );
  }

  Widget _buildRingkasanRow(TugasViewModel vm) {
    final r = vm.ringkasan;

    final items = [
      ('Total', '${r.total}', const Color(0xFF0F172A)),
      ('Aktif', '${r.belumSelesai}', const Color(0xFF0369A1)),
      ('Selesai', '${r.selesai}', const Color(0xFF15803D)),
      ('Terlambat', '${r.terlambat}', const Color(0xFFB91C1C)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;

        final cardWidth = constraints.maxWidth < 450
            ? (constraints.maxWidth - spacing) / 2
            : (constraints.maxWidth - spacing * 3) / 4;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items.map((item) {
            return SizedBox(
              width: cardWidth,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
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
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildDeadlineChip(String label, Color warna) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: warna,
        ),
      ),
    );
  }

  Widget _buildKontenDaftar(TugasViewModel vm) {
    if (vm.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(30),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (vm.errorMessage != null) {
      return Container(
        width: double.infinity,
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
              textAlign: TextAlign.center,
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
      );
    }

    if (vm.daftarTugas.isEmpty) {
      final adaFilter =
          vm.keyword.isNotEmpty ||
          vm.filterStatus != FilterStatusTugas.semua ||
          vm.selectedMataKuliahId != null;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: _glassSurfaceDecoration(radius: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              adaFilter
                  ? 'Tidak ada tugas yang cocok dengan filter.'
                  : 'Belum ada tugas kuliah yang tercatat.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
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
                          setState(() {});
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
                    onPressed: () {
                      _imporTemplateSemester(vm);
                    },
                    child: const Text('Impor Template Semester'),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 550;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: vm.daftarTugas.map((tugas) {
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

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: RepaintBoundary(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: _glassSurfaceDecoration(radius: 16),
                  child: compact
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Checkbox(
                                  value: tugas.selesai,
                                  activeColor: const Color(0xFF0F172A),
                                  onChanged: (_) {
                                    vm.toggleStatusTugas(tugas);
                                  },
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tugas.judulTugas,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF0F172A),
                                            decoration: tugas.selesai
                                                ? TextDecoration.lineThrough
                                                : TextDecoration.none,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${tugas.namaMataKuliah ?? 'Mata Kuliah'} • ${DateFormatter.formatTanggalWaktu(tugas.tenggat)}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF334155),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  tooltip: 'Aksi tugas',
                                  onSelected: (value) {
                                    if (value == 'hapus' && tugas.id != null) {
                                      vm.hapusTugas(tugas.id!);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'hapus',
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete_outline),
                                          SizedBox(width: 8),
                                          Text('Hapus'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 48, top: 4),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: _buildDeadlineChip(
                                  labelTenggat,
                                  warnaLabel,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Checkbox(
                              value: tugas.selesai,
                              activeColor: const Color(0xFF0F172A),
                              onChanged: (_) {
                                vm.toggleStatusTugas(tugas);
                              },
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tugas.judulTugas,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF0F172A),
                                      decoration: tugas.selesai
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${tugas.namaMataKuliah ?? 'Mata Kuliah'} • ${DateFormatter.formatTanggalWaktu(tugas.tenggat)}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF334155),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildDeadlineChip(labelTenggat, warnaLabel),
                            if (tugas.id != null)
                              IconButton(
                                tooltip: 'Hapus tugas',
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: Color(0xFF475569),
                                ),
                                onPressed: () {
                                  vm.hapusTugas(tugas.id!);
                                },
                              ),
                          ],
                        ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
