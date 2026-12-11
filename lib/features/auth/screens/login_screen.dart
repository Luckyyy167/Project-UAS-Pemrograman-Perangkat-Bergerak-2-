import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/taskora_logo.dart';
import '../../../models/mahasiswa.dart';
import '../../../viewmodels/mahasiswa_viewmodel.dart';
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
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.inputFill,
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MahasiswaViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 48).clamp(0.0, double.infinity),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Form(
                      key: _formKey,
                      autovalidateMode: _autovalidateMode,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Center(
                            child: TaskoraLogo(size: TaskoraLogoSize.large),
                          ),
                          const SizedBox(height: 24),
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
                                  style: TextStyle(color: AppColors.completedText),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Lengkapi data dirimu untuk mulai mengelola tugas kuliah secara offline.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodySecondary,
                          ),
                          const SizedBox(height: 24),
                          AppCard(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Nama',
                                  style: AppTextStyles.fieldLabel,
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _namaController,
                                  textInputAction: TextInputAction.next,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: _fieldDecoration(
                                    'Masukkan nama lengkap atau panggilan',
                                  ),
                                  validator: ProfilMahasiswaValidator.validateNama,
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
                                  textInputAction: TextInputAction.next,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  decoration: _fieldDecoration(
                                    'Masukkan NIM kamu',
                                  ),
                                  validator: ProfilMahasiswaValidator.validateNim,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Nama Kampus',
                                  style: AppTextStyles.fieldLabel,
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: _kampusController,
                                  textInputAction: TextInputAction.done,
                                  textCapitalization: TextCapitalization.words,
                                  onFieldSubmitted: (_) => _submit(),
                                  decoration: _fieldDecoration(
                                    'Masukkan nama kampus',
                                  ),
                                  validator:
                                      ProfilMahasiswaValidator.validateNamaKampus,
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
                          AppButton(
                            label: 'Ayo mulai',
                            trailingIcon: Icons.arrow_forward_rounded,
                            isLoading: vm.isLoading,
                            onPressed: _submit,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
