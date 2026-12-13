import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/taskora_logo.dart';
import '../../../models/mahasiswa.dart';
import '../../../viewmodels/mahasiswa_viewmodel.dart';
import '../../../views/widgets/liquid_glass_container.dart';
import '../../profile/validators/profil_mahasiswa_validator.dart';

/// Halaman Login lokal Taskora untuk melengkapi identitas mahasiswa pertama kali.
class LoginScreen extends StatefulWidget {
  /// Callback opsional ketika data profil berhasil disimpan ke SQLite.
  final VoidCallback? onLoginSuccess;

  const LoginScreen({
    super.key,
    this.onLoginSuccess,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nimController = TextEditingController();
  final _kampusController = TextEditingController();

  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _kampusController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
      });
      return;
    }

    final vm = context.read<MahasiswaViewModel>();
    final mahasiswa = Mahasiswa(
      nama: _namaController.text.trim(),
      nim: _nimController.text.trim(),
      namaKampus: _kampusController.text.trim(),
    );

    final berhasil = await vm.simpanProfil(mahasiswa);
    if (!mounted) return;

    if (berhasil) {
      widget.onLoginSuccess?.call();
      return;
    }

    final pesan = vm.error ?? 'Gagal menyimpan data profil mahasiswa.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan),
        backgroundColor: AppColors.overdue,
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    final radius = BorderRadius.circular(14);
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.bodySecondary.copyWith(
        color: AppColors.forest.withValues(alpha: 0.60),
      ),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.62),
      border: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: Colors.white.withValues(alpha: 0.65),
          width: 1,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(
          color: Colors.white.withValues(alpha: 0.65),
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: const BorderSide(
          color: AppColors.forest,
          width: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MahasiswaViewModel>();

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
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 24,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - 48)
                            .clamp(0.0, double.infinity),
                        maxWidth: 440,
                      ),
                      child: Form(
                        key: _formKey,
                        autovalidateMode: _autovalidateMode,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            LiquidGlassContainer(
                              borderRadius: 24,
                              blurSigma: 2.0,
                              fillAlphaTop: 0.50,
                              fillAlphaBottom: 0.28,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 20,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const TaskoraLogo(size: TaskoraLogoSize.large),
                                  const SizedBox(height: 18),
                                  Text.rich(
                                    TextSpan(
                                      text: 'Selamat Datang di ',
                                      style: AppTextStyles.pageTitle.copyWith(
                                        fontSize: 24,
                                        color: AppColors.forest,
                                      ),
                                      children: const [
                                        TextSpan(
                                          text: 'Taskora',
                                          style: TextStyle(
                                            color: AppColors.completedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Lengkapi data dirimu untuk mulai mengelola tugas kuliah secara offline.',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.bodySecondary.copyWith(
                                      color: AppColors.forest,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            LiquidGlassContainer(
                              borderRadius: 28,
                              blurSigma: 2.0,
                              fillAlphaTop: 0.44,
                              fillAlphaBottom: 0.22,
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Nama',
                                    style: AppTextStyles.fieldLabel.copyWith(
                                      color: AppColors.forest,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _namaController,
                                    textInputAction: TextInputAction.next,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    decoration: _fieldDecoration(
                                      'Masukkan nama lengkap atau panggilan',
                                    ),
                                    validator:
                                        ProfilMahasiswaValidator.validateNama,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'NIM',
                                    style: AppTextStyles.fieldLabel.copyWith(
                                      color: AppColors.forest,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _nimController,
                                    keyboardType: TextInputType.number,
                                    textInputAction: TextInputAction.next,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: _fieldDecoration(
                                      'Masukkan NIM kamu',
                                    ),
                                    validator:
                                        ProfilMahasiswaValidator.validateNim,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Nama Kampus',
                                    style: AppTextStyles.fieldLabel.copyWith(
                                      color: AppColors.forest,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextFormField(
                                    controller: _kampusController,
                                    textInputAction: TextInputAction.done,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    onFieldSubmitted: (_) => _submit(),
                                    decoration: _fieldDecoration(
                                      'Masukkan nama kampus',
                                    ),
                                    validator: ProfilMahasiswaValidator
                                        .validateNamaKampus,
                                  ),
                                ],
                              ),
                            ),
                            if (vm.error != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                vm.error!,
                                textAlign: TextAlign.center,
                                style: AppTextStyles.statusLabel.copyWith(
                                  color: AppColors.overdue,
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            LiquidGlassContainer(
                              borderRadius: 18,
                              blurSigma: 2.0,
                              tintColor: AppColors.lime,
                              fillAlphaTop: 0.88,
                              fillAlphaBottom: 0.64,
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: vm.isLoading ? null : _submit,
                                  child: SizedBox(
                                    height: 52,
                                    child: Center(
                                      child: vm.isLoading
                                          ? const SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2.4,
                                                color: AppColors.onLime,
                                              ),
                                            )
                                          : Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  'Ayo mulai',
                                                  style: AppTextStyles.cardTitle
                                                      .copyWith(
                                                    color: AppColors.onLime,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                const Icon(
                                                  Icons.arrow_forward_rounded,
                                                  color: AppColors.onLime,
                                                  size: 20,
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
