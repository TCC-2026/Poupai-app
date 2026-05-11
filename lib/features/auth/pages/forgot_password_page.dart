import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/app_input_field.dart';
import '../controllers/forgot_password_controller.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final ForgotPasswordController _controller = ForgotPasswordController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (mounted) {
        setState(() {});
        if (_controller.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_controller.errorMessage!),
              backgroundColor: AppColors.negative,
            ),
          );
          _controller.errorMessage = null;
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTopBar(context),
              const SizedBox(height: 32),
              Expanded(
                child: _controller.emailSent
                    ? _buildSuccessStep(context)
                    : _buildEmailStep(context),
              ),
              if (!_controller.emailSent) _buildBottomButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (!_controller.isLoading)
          AppBackButton(
            onTap: () => Navigator.pop(context),
          )
        else
          const SizedBox(width: 48),
        Text(
          !_controller.emailSent 
            ? 'Recuperar Senha' 
            : 'E-mail Enviado',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }

  Widget _buildStepHeader(BuildContext context, String title, String subtitle) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildEmailStep(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(
            context,
            'Qual o seu e-mail?',
            'Enviaremos um link para você redefinir sua senha com segurança.',
          ),
          AppInputField(
            controller: _controller.emailController,
            hintText: 'seuemail@exemplo.com',
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessStep(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.mark_email_read_outlined, color: AppColors.primary, size: 80),
        const SizedBox(height: 24),
        Text(
          'Verifique seu e-mail',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: const TextStyle(color: AppColors.textSecondaryDark, fontSize: 16, height: 1.5),
            children: [
              const TextSpan(text: 'Foi enviado um e-mail a esse endereço: '),
              TextSpan(
                text: _controller.emailController.text,
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        AppButton(
          label: 'Voltar para o Login',
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    bool isActive = _controller.canAdvance;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: AppButton(
        label: 'Enviar link de recuperação',
        isLoading: _controller.isLoading,
        onPressed: isActive
            ? () {
                FocusScope.of(context).unfocus();
                _controller.sendResetEmail();
              }
            : null,
        backgroundColor: isActive ? AppColors.primary : (isDark ? AppColors.cardDark : AppColors.surfaceLight),
        textColor: isActive ? Colors.black : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
      ),
    );
  }
}
