import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/animations/animated_entrance.dart';
import '../../../core/animations/animated_shake.dart';
import '../../../core/animations/animation_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/offline_banner.dart';
import '../../../core/widgets/taskora_bottom_navigation.dart';
import '../../../core/widgets/taskora_header.dart';
import '../../../models/mahasiswa.dart';
import '../../../viewmodels/mahasiswa_viewmodel.dart';
import '../validators/profil_mahasiswa_validator.dart';

/// Halaman Pengaturan Profil Mahasiswa Taskora.
class PengaturanProfilScreen extends StatefulWidget {
  final VoidCallback? onNotificationTap;
  final int unreadNotificationCount;
  final bool showBottomNavigation;
  final int bottomNavIndex;
  final ValueChanged<int>? onBottomNavTap;

  const PengaturanProfilScreen({
    super.key,
    this.onNotificationTap,
    this.unreadNotificationCount = 0,
    this.showBottomNavigation = false,
    this.bottomNavIndex = 4,
    this.onBottomNavTap,
  });

  @override
  State<PengaturanProfilScreen> createState() => _PengaturanProfilScreenState();
}

class _PengaturanProfilScreenState extends State<PengaturanProfilScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();
  final _kampusController = TextEditingController();

  bool _isEditing = false;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  int _validationErrorCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final vm = context.read<MahasiswaViewModel>();
      if (vm.profil == null && !vm.isLoading) {
        vm.loadProfil();
      } else {
        _syncControllersFromProfil(vm.profil);
      }
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _kampusController.dispose();
    super.dispose();
  }

  void _syncControllersFromProfil(Mahasiswa? profil) {
    _namaController.text = profil?.nama ?? '';
    _nimController.text = profil?.nim ?? '';
    _kampusController.text = profil?.namaKampus ?? '';
  }

  void _mulaiEdit(Mahasiswa? profil) {
    _syncControllersFromProfil(profil);
    setState(() {
      _isEditing = true;
      _autovalidateMode = AutovalidateMode.disabled;
    });
  }

  void _batalEdit(Mahasiswa? profil) {
    FocusScope.of(context).unfocus();
    _syncControllersFromProfil(profil);
    setState(() {
      _isEditing = false;
      _autovalidateMode = AutovalidateMode.disabled;
    });
  }

  void _triggerValidationFeedback() {
    setState(() {
      _autovalidateMode = AutovalidateMode.onUserInteraction;
      _validationErrorCount++;
    });
  }

  Future<void> _simpanPerubahan() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      _triggerValidationFeedback();
      return;
    }

    final vm = context.read<MahasiswaViewModel>();
    final profilLama = vm.profil;
    final dataBaru = Mahasiswa(
      id: profilLama?.id,
      nama: _namaController.text.trim(),
      nim: _nimController.text.trim(),
      namaKampus: _kampusController.text.trim(),
      dibuatPada: profilLama?.dibuatPada,
    );

    final berhasil = profilLama == null
        ? await vm.simpanProfil(dataBaru)
        : await vm.ubahProfil(dataBaru);

    if (!mounted) return;

    if (berhasil) {
      setState(() {
        _isEditing = false;
        _autovalidateMode = AutovalidateMode.disabled;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perubahan profil berhasil disimpan.'),
          backgroundColor: AppColors.completed,
        ),
      );
      return;
    }

    _triggerValidationFeedback();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(vm.error ?? 'Gagal memperbarui profil.'),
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
    final vm = context.watch<MahasiswaViewModel>();
    final profil = vm.profil;
    final switchDuration = TaskoraAnimationConfig.effectiveDuration(
      context,
      TaskoraAnimationConfig.normal,
    );

    final namaTampil = (profil != null && profil.nama.trim().isNotEmpty)
        ? profil.nama.trim()
        : 'Mahasiswa';
    final nimTampil = (profil != null && profil.nim.trim().isNotEmpty)
        ? profil.nim.trim()
        : 'Belum diisi';
    final kampusTampil =
        (profil != null && profil.namaKampus.trim().isNotEmpty)
            ? profil.namaKampus.trim()
            : 'Belum diisi';
    final inisial = profil?.inisial ?? 'M';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          TaskoraHeader(
            title: 'Pengaturan Profil',
            subtitle: 'Ubah nama, NIM, dan nama kampus',
            leading: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                color: AppColors.lime,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline_rounded,
                color: AppColors.onLime,
                size: 22,
              ),
            ),
            onNotificationTap: widget.onNotificationTap,
            unreadNotificationCount: widget.unreadNotificationCount,
            bottom: const OfflineBanner(),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).padding.bottom + 116,
              ),
              children: [
                if (vm.isLoading && profil == null)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.forest,
                      ),
                    ),
                  )
                else ...[
                  TaskoraAnimatedEntrance(
                    index: 0,
                    child: AppCard(
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: const BoxDecoration(
                              color: AppColors.lime,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: AnimatedSwitcher(
                              duration: switchDuration,
                              child: Text(
                                inisial,
                                key: ValueKey('avatar_$inisial'),
                                style: AppTextStyles.sectionHeading.copyWith(
                                  color: AppColors.onLime,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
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
                              child: Column(
                                key: ValueKey(
                                  'hero_${namaTampil}_${nimTampil}_$kampusTampil',
                                ),
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Halo, $namaTampil!',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.cardTitle.copyWith(
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'NIM: $nimTampil',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    kampusTampil,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TaskoraAnimatedEntrance(
                    index: 1,
                    child: AnimatedSwitcher(
                      duration: switchDuration,
                      switchInCurve: TaskoraAnimationConfig.easeOutExpo,
                      switchOutCurve: TaskoraAnimationConfig.easeOutExpo,
                      child: !_isEditing
                          ? Column(
                              key: const ValueKey('profile_view_mode'),
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AppCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Informasi Mahasiswa',
                                        style: AppTextStyles.cardTitle,
                                      ),
                                      const SizedBox(height: 14),
                                      _ProfileDetailRow(
                                        label: 'Nama Mahasiswa',
                                        value: namaTampil,
                                      ),
                                      const Divider(height: 20),
                                      _ProfileDetailRow(
                                        label: 'NIM',
                                        value: nimTampil,
                                      ),
                                      const Divider(height: 20),
                                      _ProfileDetailRow(
                                        label: 'Nama Kampus',
                                        value: kampusTampil,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                                AppButton(
                                  label: 'Edit Profil',
                                  icon: Icons.edit_outlined,
                                  onPressed: () => _mulaiEdit(profil),
                                ),
                              ],
                            )
                          : Column(
                              key: const ValueKey('profile_edit_mode'),
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TaskoraShakeWrapper(
                                  triggerCount: _validationErrorCount,
                                  child: AppCard(
                                    child: Form(
                                      key: _formKey,
                                      autovalidateMode: _autovalidateMode,
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Nama Mahasiswa',
                                            style: AppTextStyles.fieldLabel,
                                          ),
                                          const SizedBox(height: 8),
                                          TextFormField(
                                            controller: _namaController,
                                            textInputAction:
                                                TextInputAction.next,
                                            textCapitalization:
                                                TextCapitalization.words,
                                            decoration: _fieldDecoration(
                                              'Masukkan nama mahasiswa',
                                            ),
                                            validator: ProfilMahasiswaValidator
                                                .validateNama,
                                          ),
                                          const SizedBox(height: 16),
                                          Text(
                                            'NIM',
                                            style: AppTextStyles.fieldLabel,
                                          ),
                                          const SizedBox(height: 8),
                                          TextFormField(
                                            controller: _nimController,
                                            keyboardType: TextInputType.number,
                                            textInputAction:
                                                TextInputAction.next,
                                            inputFormatters: [
                                              FilteringTextInputFormatter
                                                  .digitsOnly,
                                            ],
                                            decoration: _fieldDecoration(
                                              'Masukkan NIM',
                                            ),
                                            validator: ProfilMahasiswaValidator
                                                .validateNim,
                                          ),
                                          const SizedBox(height: 16),
                                          Text(
                                            'Nama Kampus',
                                            style: AppTextStyles.fieldLabel,
                                          ),
                                          const SizedBox(height: 8),
                                          TextFormField(
                                            controller: _kampusController,
                                            textInputAction:
                                                TextInputAction.done,
                                            textCapitalization:
                                                TextCapitalization.words,
                                            onFieldSubmitted: (_) =>
                                                _simpanPerubahan(),
                                            decoration: _fieldDecoration(
                                              'Masukkan nama kampus',
                                            ),
                                            validator: ProfilMahasiswaValidator
                                                .validateNamaKampus,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                if (vm.error != null) ...[
                                  const SizedBox(height: 12),
                                  Text(
                                    vm.error!,
                                    style: AppTextStyles.statusLabel.copyWith(
                                      color: AppColors.overdue,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 18),
                                AppButton(
                                  label: 'Simpan Perubahan',
                                  icon: Icons.save_outlined,
                                  isLoading: vm.isLoading,
                                  onPressed: _simpanPerubahan,
                                ),
                                const SizedBox(height: 10),
                                AppButton(
                                  label: 'Batal',
                                  variant: AppButtonVariant.outlined,
                                  onPressed: vm.isLoading
                                      ? null
                                      : () => _batalEdit(profil),
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: widget.showBottomNavigation
          ? TaskoraBottomNavigation(
              selectedIndex: widget.bottomNavIndex,
              onTap: widget.onBottomNavTap ?? (_) {},
            )
          : null,
    );
  }
}

class _ProfileDetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileDetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}