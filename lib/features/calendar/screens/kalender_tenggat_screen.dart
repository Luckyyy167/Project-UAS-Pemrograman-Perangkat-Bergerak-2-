import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/taskora_header.dart';
import '../../../models/tugas.dart';
import '../../../viewmodels/tugas_viewmodel.dart';
import '../../tasks/screens/detail_tugas_screen.dart';

/// Halaman Kalender & Agenda Tenggat yang membaca data langsung dari [TugasViewModel]
/// tanpa mengubah skema database SQLite.
class KalenderTenggatScreen extends StatefulWidget {
  const KalenderTenggatScreen({super.key});

  @override
  State<KalenderTenggatScreen> createState() => _KalenderTenggatScreenState();
}

class _KalenderTenggatScreenState extends State<KalenderTenggatScreen> {
  static const List<String> _namaBulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _namaHari = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  late DateTime _bulanAktif;
  late DateTime _tanggalDipilih;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _bulanAktif = DateTime(now.year, now.month);
    _tanggalDipilih = DateTime(now.year, now.month, now.day);
  }

  DateTime _normalisasi(DateTime d) => DateTime(d.year, d.month, d.day);

  void _gantiBulan(int delta) {
    setState(() {
      _bulanAktif = DateTime(_bulanAktif.year, _bulanAktif.month + delta);
    });
  }

  Color _warnaDot(List<Tugas> daftar) {
    final now = DateTime.now();
    if (daftar.any((t) => t.statusDinamis(now) == StatusTugas.terlewat)) {
      return AppColors.overdue;
    }
    if (daftar.any((t) => t.statusDinamis(now) == StatusTugas.belumSelesai)) {
      return AppColors.pending;
    }
    return AppColors.completed;
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TugasViewModel>();
    final semuaTugas = vm.tugas;

    final tugasPerTanggal = <DateTime, List<Tugas>>{};
    for (final t in semuaTugas) {
      final key = _normalisasi(t.tenggat);
      tugasPerTanggal.putIfAbsent(key, () => []).add(t);
    }

    final tugasTerpilih = tugasPerTanggal[_tanggalDipilih] ?? const [];

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/campus_bg.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
          Column(
            children: [
              TaskoraHeader(
                title: 'Kalender Tenggat',
                subtitle: 'Pantau jadwal pengumpulan per tanggal',
                leading: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.onForest,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    18,
                    20,
                    MediaQuery.of(context).padding.bottom + 28,
                  ),
                  children: [
                    AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                tooltip: 'Bulan sebelumnya',
                                onPressed: () => _gantiBulan(-1),
                                icon: const Icon(Icons.chevron_left_rounded),
                              ),
                              Text(
                                '${_namaBulan[_bulanAktif.month - 1]} ${_bulanAktif.year}',
                                style: AppTextStyles.cardTitle,
                              ),
                              IconButton(
                                tooltip: 'Bulan berikutnya',
                                onPressed: () => _gantiBulan(1),
                                icon: const Icon(Icons.chevron_right_rounded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: _namaHari
                                .map(
                                  (hari) => Expanded(
                                    child: Center(
                                      child: Text(
                                        hari,
                                        style: AppTextStyles.caption.copyWith(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                          const SizedBox(height: 8),
                          _buildGridKalender(tugasPerTanggal),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Tenggat ${DateFormatter.formatTanggal(_tanggalDipilih)}',
                      style: AppTextStyles.sectionHeading,
                    ),
                    const SizedBox(height: 10),
                    if (tugasTerpilih.isEmpty)
                      AppCard(
                        child: Text(
                          'Tidak ada tenggat tugas pada tanggal ini.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySecondary,
                        ),
                      )
                    else
                      for (var i = 0; i < tugasTerpilih.length; i++) ...[
                        _AgendaTaskCard(
                          tugas: tugasTerpilih[i],
                          onTap: () async {
                            final changed =
                                await Navigator.of(context).push<bool>(
                              MaterialPageRoute(
                                builder: (_) => DetailTugasScreen(
                                  tugas: tugasTerpilih[i],
                                ),
                              ),
                            );
                            if (changed == true && context.mounted) {
                              await context.read<TugasViewModel>().loadTugas();
                            }
                          },
                        ),
                        if (i < tugasTerpilih.length - 1)
                          const SizedBox(height: 10),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGridKalender(Map<DateTime, List<Tugas>> tugasPerTanggal) {
    final hariPertama = DateTime(_bulanAktif.year, _bulanAktif.month, 1);
    final jumlahHari = DateTime(_bulanAktif.year, _bulanAktif.month + 1, 0).day;
    final offsetKosong = hariPertama.weekday - 1;
    final totalSel = ((offsetKosong + jumlahHari + 6) ~/ 7) * 7;
    final hariIni = _normalisasi(DateTime.now());

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 4,
        childAspectRatio: 1.0,
      ),
      itemCount: totalSel,
      itemBuilder: (context, index) {
        final nomorHari = index - offsetKosong + 1;
        if (nomorHari < 1 || nomorHari > jumlahHari) {
          return const SizedBox.shrink();
        }

        final tanggal = DateTime(_bulanAktif.year, _bulanAktif.month, nomorHari);
        final dipilih = tanggal == _tanggalDipilih;
        final isHariIni = tanggal == hariIni;
        final daftar = tugasPerTanggal[tanggal];

        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _tanggalDipilih = tanggal),
          child: Container(
            decoration: BoxDecoration(
              color: dipilih
                  ? AppColors.forest
                  : isHariIni
                      ? AppColors.lime.withValues(alpha: 0.45)
                      : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$nomorHari',
                  style: AppTextStyles.caption.copyWith(
                    color: dipilih ? AppColors.onForest : AppColors.forest,
                    fontWeight:
                        dipilih || isHariIni ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                if (daftar != null && daftar.isNotEmpty)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: dipilih ? AppColors.lime : _warnaDot(daftar),
                      shape: BoxShape.circle,
                    ),
                  )
                else
                  const SizedBox(height: 6),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AgendaTaskCard extends StatelessWidget {
  final Tugas tugas;
  final VoidCallback onTap;

  const _AgendaTaskCard({
    required this.tugas,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final status = tugas.statusDinamis();

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tugas.judulTugas,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 3),
                Text(
                  '${tugas.namaMataKuliah ?? 'Mata Kuliah'} • ${DateFormatter.formatTanggalWaktu(tugas.tenggat)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(status: status, size: StatusBadgeSize.compact),
        ],
      ),
    );
  }
}
