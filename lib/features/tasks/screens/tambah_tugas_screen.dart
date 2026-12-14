import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/animations/animated_entrance.dart';
import '../../../core/animations/animated_shake.dart';
import '../../../core/animations/animation_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/taskora_header.dart';
import '../../../models/mata_kuliah.dart';
import '../../../models/tugas.dart';
import '../../../viewmodels/mata_kuliah_viewmodel.dart';
import '../../../viewmodels/pengingat_viewmodel.dart';
import '../../../viewmodels/tugas_viewmodel.dart';

/// Halaman form untuk menambah tugas baru atau mengubah tugas yang sudah ada.
class TambahTugasScreen extends StatefulWidget {
  final Tugas? tugasAwal;

  const TambahTugasScreen({
    super.key,
    this.tugasAwal,
  });

  bool get isEdit => tugasAwal != null;

  @override
  State<TambahTugasScreen> createState() => _TambahTugasScreenState();
}

class _TambahTugasScreenState extends State<TambahTugasScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _catatanController;

  int? _selectedMataKuliahId;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late bool _selesai;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  int _validationErrorCount = 0;
  bool _isSavedSuccess = false;

  @override
  void initState() {
    super.initState();
    final awal = widget.tugasAwal;
    _judulController = TextEditingController(text: awal?.judulTugas ?? '');
    _catatanController = TextEditingController(text: awal?.deskripsi ?? '');
    _selectedMataKuliahId = awal?.mataKuliahId;

    final defaultTenggat =
        awal?.tenggat ?? DateTime.now().add(const Duration(days: 1));
    _selectedDate = DateTime(
      defaultTenggat.year,
      defaultTenggat.month,
      defaultTenggat.day,
    );
    _selectedTime = awal != null
        ? TimeOfDay(hour: awal.tenggat.hour, minute: awal.tenggat.minute)
        : const TimeOfDay(hour: 23, minute: 59);
    _selesai = awal?.selesai ?? false;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final mkVM = _maybeRead<MataKuliahViewModel>(context);
      if (mkVM != null && mkVM.mataKuliah.isEmpty && !mkVM.isLoading) {
        mkVM.loadMataKuliah();
      }
    });
  }

  @override
  void dispose() {
    _judulController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  T? _maybeWatch<T>(BuildContext context) {
    try {
      return context.watch<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  T? _maybeRead<T>(BuildContext context) {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  DateTime get _combinedTenggat => DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

  Future<void> _pilihTanggal() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pilihJam() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() => _selectedTime = picked);
    }
  }

  void _triggerValidationFeedback() {
    setState(() {
      _autovalidateMode = AutovalidateMode.onUserInteraction;
      _validationErrorCount++;
    });
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      _triggerValidationFeedback();
      return;
    }

    final mkVM = _maybeRead<MataKuliahViewModel>(context);
    final daftarMk = mkVM?.mataKuliah ?? const <MataKuliah>[];
    final mkId = _selectedMataKuliahId ??
        (daftarMk.isNotEmpty ? daftarMk.first.id : null);

    if (mkId == null || mkId <= 0) {
      _triggerValidationFeedback();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mata kuliah wajib dipilih terlebih dahulu.'),
          backgroundColor: AppColors.overdue,
        ),
      );
      return;
    }

    MataKuliah? mkDipilih;
    for (final mk in daftarMk) {
      if (mk.id == mkId) {
        mkDipilih = mk;
        break;
      }
    }

    final tugasVM = context.read<TugasViewModel>();
    final pengingatVM = _maybeRead<PengingatViewModel>(context);
    final awal = widget.tugasAwal;

    final dataTugas = Tugas(
      id: awal?.id,
      mataKuliahId: mkId,
      judulTugas: _judulController.text.trim(),
      deskripsi: _catatanController.text.trim(),
      tenggat: _combinedTenggat,
      selesai: _selesai,
      selesaiPada: _selesai ? (awal?.selesaiPada ?? DateTime.now()) : null,
      pengingatAktif: awal?.pengingatAktif ?? true,
      notifikasiDibaca: awal?.notifikasiDibaca ?? false,
      namaMataKuliah: mkDipilih?.namaMataKuliah ?? awal?.namaMataKuliah,
      kodeMataKuliah: mkDipilih?.kodeMataKuliah ?? awal?.kodeMataKuliah,
    );

    final berhasil = widget.isEdit
        ? await tugasVM.ubahTugas(dataTugas)
        : await tugasVM.tambahTugas(dataTugas);

    if (!mounted) return;

    if (berhasil) {
      setState(() => _isSavedSuccess = true);
      await mkVM?.loadMataKuliah();
      await pengingatVM?.loadPengingat();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEdit
                ? 'Perubahan tugas berhasil disimpan.'
                : 'Tugas baru berhasil disimpan.',
          ),
          backgroundColor: AppColors.completed,
        ),
      );

      final confirmDelay = TaskoraAnimationConfig.effectiveDuration(
        context,
        TaskoraAnimationConfig.instant,
      );
      if (confirmDelay > Duration.zero) {
        await Future<void>.delayed(confirmDelay);
        if (!mounted) return;
      }

      Navigator.of(context).pop(true);
      return;
    }

    _triggerValidationFeedback();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tugasVM.errorMessage ?? 'Gagal menyimpan data tugas.',
        ),
        backgroundColor: AppColors.overdue,
      ),
    );
  }

  String _formatJam(TimeOfDay time) {
    final jam = time.hour.toString().padLeft(2, '0');
    final menit = time.minute.toString().padLeft(2, '0');
    return '$jam:$menit';
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.inputFill,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mkVM = _maybeWatch<MataKuliahViewModel>(context);
    final tugasVM = context.watch<TugasViewModel>();
    final daftarMk = mkVM?.mataKuliah ?? const <MataKuliah>[];
    final reduceMotion = TaskoraAnimationConfig.shouldReduceMotion(context);

    final effectiveSelectedMkId =
        daftarMk.any((m) => m.id == _selectedMataKuliahId)
            ? _selectedMataKuliahId
            : (daftarMk.isNotEmpty ? daftarMk.first.id : null);

    Widget formCard = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pilih Mata Kuliah',
            style: AppTextStyles.fieldLabel,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            initialValue: effectiveSelectedMkId,
            isExpanded: true,
            decoration: _fieldDecoration('Pilih mata kuliah'),
            items: daftarMk.map((mk) {
              return DropdownMenuItem<int>(
                value: mk.id,
                child: Text(
                  mk.namaMataKuliah,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _selectedMataKuliahId = value);
            },
            validator: (value) {
              final terpilih = value ?? effectiveSelectedMkId;
              if (terpilih == null || terpilih <= 0) {
                return 'Mata kuliah wajib dipilih.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Text('Nama Tugas', style: AppTextStyles.fieldLabel),
          const SizedBox(height: 8),
          TextFormField(
            controller: _judulController,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.sentences,
            decoration: _fieldDecoration(
              'Contoh: Implementasi Repository & SQLite',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Nama tugas tidak boleh kosong.';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Tenggat Waktu',
            style: AppTextStyles.fieldLabel,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _PickerFieldButton(
                  icon: Icons.calendar_today_outlined,
                  label: DateFormatter.formatTanggal(
                    _selectedDate,
                  ),
                  onTap: _pilihTanggal,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PickerFieldButton(
                  icon: Icons.access_time_rounded,
                  label: _formatJam(_selectedTime),
                  onTap: _pilihJam,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Status', style: AppTextStyles.fieldLabel),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _StatusOptionChip(
                  label: 'Belum Selesai',
                  icon: Icons.schedule_rounded,
                  selected: !_selesai,
                  selectedBackground: AppColors.pendingSurface,
                  selectedForeground: AppColors.pendingText,
                  selectedBorder: AppColors.pending,
                  onTap: () => setState(() => _selesai = false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatusOptionChip(
                  label: 'Selesai',
                  icon: Icons.check_circle_outline_rounded,
                  selected: _selesai,
                  selectedBackground: AppColors.completedSurface,
                  selectedForeground: AppColors.completedText,
                  selectedBorder: AppColors.completed,
                  onTap: () => setState(() => _selesai = true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Catatan & Instruksi',
            style: AppTextStyles.fieldLabel,
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _catatanController,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: _fieldDecoration(
              'Tambahkan catatan atau instruksi tugas (opsional)',
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          TaskoraHeader(
            title: widget.isEdit ? 'Edit Tugas' : 'Tambah Tugas Baru',
            leading: _HeaderBackButton(
              onTap: () => Navigator.of(context).pop(false),
            ),
            trailing: const OfflineBanner(
              compact: true,
              message: 'Offline',
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Form(
                key: _formKey,
                autovalidateMode: _autovalidateMode,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TaskoraAnimatedEntrance(
                      index: 0,
                      child: TaskoraShakeWrapper(
                        triggerCount: _validationErrorCount,
                        child: formCard,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TaskoraAnimatedEntrance(
                      index: 1,
                      child: AnimatedScale(
                        scale: (_isSavedSuccess && !reduceMotion) ? 1.015 : 1.0,
                        duration: TaskoraAnimationConfig.effectiveDuration(
                          context,
                          TaskoraAnimationConfig.instant,
                        ),
                        curve: TaskoraAnimationConfig.springCurve,
                        child: AppButton(
                          label: widget.isEdit
                              ? 'Simpan Perubahan'
                              : 'Simpan Tugas',
                          icon: _isSavedSuccess
                              ? Icons.check_circle_rounded
                              : Icons.save_outlined,
                          isLoading: tugasVM.isLoading,
                          onPressed: _simpan,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TaskoraAnimatedEntrance(
                      index: 2,
                      child: AppButton(
                        label: 'Batal',
                        variant: AppButtonVariant.outlined,
                        onPressed: tugasVM.isLoading
                            ? null
                            : () => Navigator.of(context).pop(false),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderBackButton extends StatefulWidget {
  final VoidCallback onTap;

  const _HeaderBackButton({required this.onTap});

  @override
  State<_HeaderBackButton> createState() => _HeaderBackButtonState();
}

class _HeaderBackButtonState extends State<_HeaderBackButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = TaskoraAnimationConfig.shouldReduceMotion(context);

    return Listener(
      onPointerDown: (_) {
        if (mounted) setState(() => _isPressed = true);
      },
      onPointerUp: (_) {
        if (mounted) setState(() => _isPressed = false);
      },
      onPointerCancel: (_) {
        if (mounted) setState(() => _isPressed = false);
      },
      child: AnimatedScale(
        scale: (_isPressed && !reduceMotion)
            ? TaskoraAnimationConfig.defaultPressScale
            : 1.0,
        duration: TaskoraAnimationConfig.effectiveDuration(
          context,
          TaskoraAnimationConfig.instant,
        ),
        curve: TaskoraAnimationConfig.easeOutExpo,
        child: Material(
          color: AppColors.surface,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: widget.onTap,
            customBorder: const CircleBorder(),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.arrow_back_rounded,
                color: AppColors.forest,
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PickerFieldButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickerFieldButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_PickerFieldButton> createState() => _PickerFieldButtonState();
}

class _PickerFieldButtonState extends State<_PickerFieldButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = TaskoraAnimationConfig.shouldReduceMotion(context);
    final switchDuration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.fast,
    );

    return Listener(
      onPointerDown: (_) {
        if (mounted) setState(() => _isPressed = true);
      },
      onPointerUp: (_) {
        if (mounted) setState(() => _isPressed = false);
      },
      onPointerCancel: (_) {
        if (mounted) setState(() => _isPressed = false);
      },
      child: AnimatedScale(
        scale: (_isPressed && !reduceMotion)
            ? TaskoraAnimationConfig.defaultPressScale
            : 1.0,
        duration: TaskoraAnimationConfig.effectiveDuration(
          context,
          TaskoraAnimationConfig.instant,
        ),
        curve: TaskoraAnimationConfig.easeOutExpo,
        child: Material(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(AppTheme.inputRadius),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(AppTheme.inputRadius),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.inputRadius),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(widget.icon, size: 17, color: AppColors.forest),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: switchDuration,
                      layoutBuilder: (currentChild, previousChildren) {
                        return Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            ...previousChildren,
                            ?currentChild,
                          ],
                        );
                      },
                      child: Text(
                        widget.label,
                        key: ValueKey(widget.label),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusOptionChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color selectedBackground;
  final Color selectedForeground;
  final Color selectedBorder;
  final VoidCallback onTap;

  const _StatusOptionChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.selectedBackground,
    required this.selectedForeground,
    required this.selectedBorder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final duration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.fast,
    );
    final reduceMotion = TaskoraAnimationConfig.shouldReduceMotion(context);

    return AnimatedScale(
      scale: (selected || reduceMotion) ? 1.0 : 0.985,
      duration: duration,
      curve: TaskoraAnimationConfig.easeOutExpo,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.pillRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.pillRadius),
          child: AnimatedContainer(
            duration: duration,
            curve: TaskoraAnimationConfig.easeOutExpo,
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: selected ? selectedBackground : AppColors.surface,
              borderRadius: BorderRadius.circular(AppTheme.pillRadius),
              border: Border.all(
                color: selected ? selectedBorder : AppColors.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 16,
                  color:
                      selected ? selectedForeground : AppColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: duration,
                    style: AppTextStyles.statusLabel.copyWith(
                      color: selected
                          ? selectedForeground
                          : AppColors.textSecondary,
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}