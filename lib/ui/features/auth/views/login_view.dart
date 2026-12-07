import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:laundryflow_mobile/domain/models/app_user.dart';
import 'package:laundryflow_mobile/ui/core/syaqil_tokens.dart';
import 'package:laundryflow_mobile/ui/features/auth/view_models/login_view_model.dart';
import 'package:laundryflow_mobile/ui/features/auth/widgets/login_role_switcher.dart';

/// Layar 1: Login Terpadu & Pemilihan Peran (Owner / Kasir).
class LoginView extends StatefulWidget {
  const LoginView({super.key, required this.viewModel});

  final LoginViewModel viewModel;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _usernameController = TextEditingController(text: 'owner.desi');
  final _passwordController = TextEditingController(text: '123456');
  bool _obscurePassword = true;
  bool _usernameEditedManually = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.loadSavedPreferences().then((_) {
      if (!mounted || _usernameEditedManually) return;
      _usernameController.text = widget.viewModel.initialUsername;
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleRoleSwitch(UserRole role) {
    widget.viewModel.selectRole(role);
    _usernameEditedManually = false;
    _usernameController.text = widget.viewModel.defaultDemoUsernameFor(role);
    if (_passwordController.text.isEmpty) {
      _passwordController.text = '123456';
    }
  }

  // Validasi form dan autentikasi akun lokal
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    await widget.viewModel.login(
      username: _usernameController.text,
      password: _passwordController.text,
    );
  }

  void _showForgotPasswordDialog() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bantuan Akses Akun'),
        content: const Text(
          'Untuk mode offline lokal, gunakan akun bawaan:\n\n'
          '• Owner: owner.desi / 123456\n'
          '• Kasir: kasir.outlet1 / 123456\n\n'
          'Hubungi Pemilik (Desi Gusrianita) jika kata sandi diubah.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: SyaqilTokens.colorBg,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: widget.viewModel,
            builder: (context, _) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final isWide =
                      constraints.maxWidth > SyaqilTokens.largeScreenBreakpoint;
                  if (isWide) {
                    return Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 880),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: const _HeroImage(),
                                    ),
                                    const SizedBox(height: 16),
                                    const LoginTrustBadges(),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(child: _buildLoginCard()),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        const _HeroImage(),
                        Transform.translate(
                          offset: const Offset(0, -18),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              children: [
                                _buildLoginCard(),
                                const SizedBox(height: 16),
                                const LoginTrustBadges(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLoginCard() {
    final vm = widget.viewModel;
    final roleSubtitle = vm.selectedRole == UserRole.owner
        ? 'Masuk sebagai Owner pengelola outlet.'
        : 'Masuk sebagai Kasir karyawan outlet.';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Masuk ke Akun',
              style: TextStyle(
                color: SyaqilTokens.colorInk,
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              roleSubtitle,
              style: const TextStyle(
                color: SyaqilTokens.colorSlate,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            LoginRoleSwitcher(
              selectedRole: vm.selectedRole,
              onChanged: _handleRoleSwitch,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('login_username_field'),
              controller: _usernameController,
              textInputAction: TextInputAction.next,
              onChanged: (_) => _usernameEditedManually = true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.person_outline, size: 20),
                hintText: 'Username (mis. owner.desi)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('login_password_field'),
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.lock_outline, size: 20),
                hintText: 'Password',
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      value: vm.rememberMe,
                      onChanged: (v) => vm.setRememberMe(v ?? false),
                      visualDensity: VisualDensity.compact,
                    ),
                    const Text(
                      'Ingat saya',
                      style: TextStyle(
                        fontSize: 13,
                        color: SyaqilTokens.colorInk,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: _showForgotPasswordDialog,
                  child: const Text(
                    'Lupa password?',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
            if (vm.errorMessage != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: SyaqilTokens.colorDangerSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  vm.errorMessage!,
                  style: const TextStyle(
                    color: SyaqilTokens.colorDanger,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            FilledButton(
              key: const Key('login_submit_button'),
              onPressed: vm.isLoading ? null : _submit,
              child: vm.isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: SyaqilTokens.colorWhite,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Masuk Sekarang'),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: SyaqilTokens.colorBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: SyaqilTokens.colorPrimarySoft,
                    child: Icon(
                      Icons.verified_user_outlined,
                      size: 16,
                      color: SyaqilTokens.colorPrimary,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Akses internal outlet Syaqil Laundry (Sandi demo: 123456).',
                      style: TextStyle(
                        color: SyaqilTokens.colorSlate,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  const _HeroImage();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 472 / 310,
      child: Image.asset(
        'assets/images/login_hero.png',
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
      ),
    );
  }
}
