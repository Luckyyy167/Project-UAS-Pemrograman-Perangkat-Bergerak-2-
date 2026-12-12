import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/taskora_header.dart';
import '../../../models/mata_kuliah.dart';
import '../../../viewmodels/mata_kuliah_viewmodel.dart';
import '../../../viewmodels/tugas_viewmodel.dart';

/// Halaman form untuk menambah atau memperbarui data mata kuliah.
class TambahMataKuliahScreen extends StatefulWidget {
  final MataKuliah? mataKuliahAwal;

  const TambahMataKuliahScreen({
    super.key,
    this.mataKuliahAwal,
  });

  bool get isEdit => mataKuliahAwal != null;

  @override
  State<TambahMataKuliahScreen> createState() => _TambahMataKuliahScreenState();
}

class _TambahMataKuliahScreenState extends State<TambahMataKuliahScreen> {
  static const List<int> _pilihanSks = [1, 2, 3, 4, 5, 6];
  static const List<String> _pilihanSemester = [
    'Semester 1 - Ganjil 2026',
    'Semester 2 - Genap 2027',
    'Semester 3 - Ganjil 2026',
    'Semester 4 - Genap 2027',
    'Semester 5 - Ganjil 2026',
    'Semester 6 - Genap 2027',
    'Semester 7 - Ganjil 2026',
    'Semester 8 - Genap 2027',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _kodeController;
  late final TextEditingController _dosenController;

  late int _selectedSks;
  late String _selectedSemester;
  late List<String> _opsiSemester;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final awal = widget.mataKuliahAwal;
    _namaController = TextEditingController(text: awal?.namaMataKuliah ?? '');
    _kodeController = TextEditingController(text: awal?.kodeMataKuliah ?? '');
    _dosenController = TextEditingController(text: awal?.namaDosen ?? '');

    _selectedSks = (awal != null && _pilihanSks.contains(awal.sks))
        ? awal.sks
        : 3;

    final semesterAwal = awal?.semester.trim() ?? '';
    _opsiSemester = List.of(_pilihanSemester);
    if (semesterAwal.isNotEmpty && !_opsiSemester.contains(semesterAwal)) {
      _opsiSemester.insert(0, semesterAwal);
    }
    _selectedSemester = semesterAwal.isNotEmpty
        ? semesterAwal
        : _opsiSemester[4]; // Default Semester 5 - Ganjil 2026.
  }

  @override
  void dispose() {
    _namaController.dispose();
    _kodeController.dispose();
    _dosenController.dispose();
    super.dispose();
  }

  T? _maybeRead<T>(BuildContext context) {
    try {
      return context.read<T>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _simpan() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      setState(() => _autovalidateMode = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() => _isSaving = true);

    final mkVM = context.read<MataKuliahViewModel>();
    final tugasVM = _maybeRead<TugasViewModel>(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final data = MataKuliah(
      id: widget.mataKuliahAwal?.id,
      kodeMataKuliah: _kodeController.text.trim().toUpperCase(),
      namaMataKuliah: _namaController.text.trim(),
      namaDosen: _dosenController.text.trim(),
      sks: _selectedSks,
      semester: _selectedSemester,
    );

    final berhasil = widget.isEdit
        ? await mkVM.ubahMataKuliah(data)
        : await mkVM.tambahMataKuliah(data);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (berhasil) {
      await tugasVM?.loadTugas();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.isEdit
                ? 'Mata kuliah berhasil diperbarui.'
                : 'Mata kuliah berhasil disimpan.',
          ),
          backgroundColor: AppColors.completed,
        ),
      );
      navigator.pop(true);
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(mkVM.error ?? 'Gagal menyimpan data mata kuliah.'),
        backgroundColor: AppColors.overdue,
      ),
    );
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          TaskoraHeader(
            title: widget.isEdit ? 'Edit Mata Kuliah' : 'Tambah Mata Kuliah',
            subtitle: 'Simpan ke daftar semester lokal',
            leading: Material(
              color: AppColors.surface,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: () => Navigator.of(context).pop(false),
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
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nama Mata Kuliah',
                            style: AppTextStyles.fieldLabel,
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _namaController,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            decoration: _fieldDecoration(
                              'Contoh: Pemrograman Web Lanjut',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nama mata kuliah wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final kodeField = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Kode', style: AppTextStyles.fieldLabel),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _kodeController,
                                    textInputAction: TextInputAction.next,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    decoration: _fieldDecoration('TIF312'),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Kode wajib diisi.';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              );

                              final sksField = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Jumlah SKS',
                                    style: AppTextStyles.fieldLabel,
                                  ),
                                  const SizedBox(height: 8),
                                  DropdownButtonFormField<int>(
                                    initialValue: _selectedSks,
                                    isExpanded: true,
                                    decoration: _fieldDecoration('Pilih SKS'),
                                    items: _pilihanSks.map((sks) {
                                      return DropdownMenuItem<int>(
                                        value: sks,
                                        child: Text('$sks SKS'),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      if (value != null) {
                                        setState(() => _selectedSks = value);
                                      }
                                    },
                                    validator: (value) {
                                      if (value == null || value <= 0) {
                                        return 'Jumlah SKS harus lebih dari 0.';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              );

                              if (constraints.maxWidth < 290) {
                                return Column(
                                  children: [
                                    kodeField,
                                    const SizedBox(height: 16),
                                    sksField,
                                  ],
                                );
                              }

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: kodeField),
                                  const SizedBox(width: 12),
                                  Expanded(child: sksField),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Dosen Pengampu',
                            style: AppTextStyles.fieldLabel,
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _dosenController,
                            textInputAction: TextInputAction.done,
                            textCapitalization: TextCapitalization.words,
                            decoration: _fieldDecoration(
                              'Contoh: Budi Santoso, S.Kom., M.T.',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nama dosen pengampu wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          Text('Semester', style: AppTextStyles.fieldLabel),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedSemester,
                            isExpanded: true,
                            decoration: _fieldDecoration('Pilih semester'),
                            items: _opsiSemester.map((sem) {
                              return DropdownMenuItem<String>(
                                value: sem,
                                child: Text(
                                  sem,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedSemester = value);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    AppButton(
                      label: widget.isEdit
                          ? 'Simpan Perubahan'
                          : 'Simpan Mata Kuliah',
                      icon: Icons.bookmark_add_outlined,
                      isLoading: _isSaving,
                      onPressed: _simpan,
                    ),
                    const SizedBox(height: 10),
                    AppButton(
                      label: 'Batal',
                      variant: AppButtonVariant.outlined,
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(false),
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
