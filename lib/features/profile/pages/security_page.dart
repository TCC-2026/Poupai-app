import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/interfaces/i_auth_repository.dart';
import '../../../core/utils/password_rules.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_input_field.dart';
import '../../auth/repositories/auth_repository.dart';
import '../widgets/profile_subpage_scaffold.dart';

/// Botão "Segurança" do Perfil: forma de login e troca de senha.
class SecurityPage extends StatefulWidget {
  final IAuthRepository? authRepository;

  const SecurityPage({super.key, this.authRepository});

  @override
  State<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends State<SecurityPage> {
  late final IAuthRepository _auth = widget.authRepository ?? AuthRepository();

  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool get _isGoogleAccount {
    final user = _auth.currentUser;
    return user != null &&
        user.providerData.any((p) => p.providerId == 'google.com') &&
        !user.providerData.any((p) => p.providerId == 'password');
  }

  Future<void> _changePassword() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _errorText = null;
    });
    try {
      await _auth.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      if (!mounted) return;
      _currentController.clear();
      _newController.clear();
      _confirmController.clear();
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Senha alterada com sucesso.')),
      );
    } catch (e) {
      if (mounted) setState(() => _errorText = e.toString());
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final user = _auth.currentUser;
    final isGoogle = _isGoogleAccount;

    return ProfileSubpageScaffold(
      title: 'Segurança',
      children: [
        ProfileSectionCard(
          title: 'FORMA DE LOGIN',
          children: [
            ListTile(
              leading: Icon(
                isGoogle ? Icons.g_mobiledata : Icons.email_outlined,
                color: colorScheme.primary,
                size: isGoogle ? 32 : 24,
              ),
              title: Text(
                isGoogle ? 'Conta Google' : 'E-mail e senha',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              subtitle: Text(user?.email ?? ''),
            ),
          ],
        ),
        if (isGoogle)
          const ProfileSectionCard(
            title: 'SENHA',
            children: [
              ProfileParagraph(
                'Você entra com a sua conta Google, então a senha é gerenciada '
                'pelo Google. Para trocá-la, use as configurações da sua '
                'Conta Google.',
              ),
            ],
          )
        else
          ProfileSectionCard(
            title: 'ALTERAR SENHA',
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppInputField(
                        controller: _currentController,
                        hintText: 'Sua senha atual',
                        label: 'SENHA ATUAL',
                        isPassword: true,
                        prefixIcon: Icons.lock_outline,
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Informe a senha atual'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      AppInputField(
                        controller: _newController,
                        hintText: 'Nova senha',
                        label: 'NOVA SENHA',
                        isPassword: true,
                        prefixIcon: Icons.lock_reset,
                        validator: (v) {
                          final rule = PasswordRules.validate(v);
                          if (rule != null) return rule;
                          if (v == _currentController.text) {
                            return 'A nova senha precisa ser diferente da atual';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Mínimo de 8 caracteres, com letra maiúscula, número e símbolo.',
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      AppInputField(
                        controller: _confirmController,
                        hintText: 'Repita a nova senha',
                        label: 'CONFIRMAR NOVA SENHA',
                        isPassword: true,
                        prefixIcon: Icons.lock_reset,
                        validator: (v) => v != _newController.text
                            ? 'As senhas não coincidem'
                            : null,
                      ),
                      if (_errorText != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _errorText!,
                          style: const TextStyle(
                            color: AppColors.negative,
                            fontSize: 13,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      AppButton(
                        label: 'Alterar senha',
                        isLoading: _isSaving,
                        onPressed: _isSaving ? null : _changePassword,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
