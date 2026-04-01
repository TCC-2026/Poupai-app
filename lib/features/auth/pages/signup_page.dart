import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/app_input_field.dart';
import '../controllers/signup_controller.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final SignupController _controller = SignupController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      if (mounted) {
        setState(() {});
        if (_controller.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_controller.errorMessage!)),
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
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTopBar(),
              const SizedBox(height: 32),
              Expanded(
                child: PageView(
                  controller: _controller.pageController,
                  physics: const NeverScrollableScrollPhysics(), // Disable swipe
                  children: [
                    _buildNameStep(),
                    _buildEmailStep(),
                    _buildPhoneStep(),
                    _buildPasswordStep(),
                    _buildLoadingStep(),
                  ],
                ),
              ),
              if (_controller.currentStep <= 4) _buildBottomButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        AppBackButton(
          onTap: () {
            if (_controller.currentStep > 1) {
              _controller.previousStep();
            } else {
              Navigator.pop(context);
            }
          },
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                '${_controller.currentStep} de 5',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 14, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    height: 4,
                    width: 30,
                    decoration: BoxDecoration(
                      color: index < _controller.currentStep ? AppColors.primary : AppColors.cardDark,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }),
              )
            ],
          ),
        ),
        if (_controller.currentStep == 3)
          GestureDetector(
            onTap: _controller.skipPhone,
            child: const Text('Pular', style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
          )
        else
          const SizedBox(width: 48), // Placeholder for alignment
      ],
    );
  }

  Widget _buildStepHeader(String emoji, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 32)),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 16),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildNameStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader('👋', 'Como você quer ser chamado?', 'Vamos personalizar sua experiência'),
        AppInputField(
          controller: _controller.nameController,
          hintText: 'Ex: João, Maria, Carlos...',
          prefixIcon: Icons.person_outline,
          onChanged: _controller.onFieldChanged,
        ),
      ],
    );
  }

  Widget _buildEmailStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader('📧', 'Qual é o seu e-mail?', 'Usaremos para criar seu acesso seguro'),
        AppInputField(
          controller: _controller.emailController,
          hintText: 'seuemail@exemplo.com',
          prefixIcon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
          onChanged: _controller.onFieldChanged,
        ),
      ],
    );
  }

  Widget _buildPhoneStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader('📱', 'Seu número de celular', 'Para recuperar sua conta se precisar'),
        AppInputField(
          controller: _controller.phoneController,
          hintText: '(11) 91234-5678',
          prefixIcon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          onChanged: _controller.onFieldChanged,
        ),
        const SizedBox(height: 16),
        const Center(
          child: Text(
            'Opcional — usado para recuperar seu acesso',
            style: TextStyle(color: AppColors.textTertiary, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordStep() {
    String strengthText = 'Fraca';
    Color strengthColor = AppColors.negative;
    double progress = 0.0;
    int criteriaMet = 0;

    if (_controller.hasMinLength) criteriaMet++;
    if (_controller.hasUppercase) criteriaMet++;
    if (_controller.hasNumber) criteriaMet++;
    if (_controller.hasSymbol) criteriaMet++;

    if (criteriaMet == 4) {
      strengthText = 'Forte 💪';
      strengthColor = AppColors.positive;
      progress = 1.0;
    } else if (criteriaMet >= 2) {
      strengthText = 'Regular';
      strengthColor = Colors.orange;
      progress = 0.5;
    } else if (criteriaMet > 0) {
      strengthText = 'Fraca';
      strengthColor = AppColors.negative;
      progress = 0.25;
    } else {
      strengthText = '';
      progress = 0;
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader('🛡️', 'Crie uma senha forte', 'Sua segurança é nossa prioridade 🔒'),
          AppInputField(
            controller: _controller.passwordController,
            hintText: 'Mínimo 8 caracteres',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            onChanged: _controller.onPasswordChanged,
          ),
          const SizedBox(height: 24),
          if (_controller.passwordController.text.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Força da senha', style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                Text(strengthText, style: TextStyle(color: strengthColor, fontSize: 14, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.cardDark,
                valueColor: AlwaysStoppedAnimation<Color>(strengthColor),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 16),
            _buildCheckItem('8+ caracteres', _controller.hasMinLength),
            _buildCheckItem('Letra maiúscula', _controller.hasUppercase),
            _buildCheckItem('Número', _controller.hasNumber),
            _buildCheckItem('Símbolo (!@#...)', _controller.hasSymbol),
          ]
        ],
      ),
    );
  }

  Widget _buildCheckItem(String text, bool isValid) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isValid ? AppColors.positive.withValues(alpha: 0.2) : AppColors.cardDark,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check,
              size: 12,
              color: isValid ? AppColors.positive : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: isValid ? AppColors.positive : AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (_controller.isLoading)
          const CircularProgressIndicator(color: AppColors.primary)
        else
          Column(
            children: [
              const Icon(Icons.check_circle, color: AppColors.positive, size: 80),
              const SizedBox(height: 24),
              const Text(
                'Conta criada com sucesso!',
                style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              AppButton(
                label: 'Entrar no app',
                onPressed: () {
                  Navigator.pop(context); // Replace with real navigation to Home
                },
              )
            ],
          )
      ],
    );
  }

  Widget _buildBottomButton() {
    bool isActive = _controller.canAdvance;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        children: [
          AppButton(
            label: 'Continuar',
            icon: Icons.arrow_forward,
            onPressed: isActive ? () {
              FocusScope.of(context).unfocus(); // Close keyboard
              _controller.nextStep();
            } : null,
            backgroundColor: isActive ? AppColors.primary : AppColors.cardDark,
            textColor: isActive ? Colors.black : AppColors.textSecondary,
          ),
          if (_controller.currentStep == 1) ...[
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                Navigator.pop(context); // Assuming login is the previous screen
              },
              child: RichText(
                text: const TextSpan(
                  text: 'Já tem conta? ',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                  children: [
                    TextSpan(
                      text: 'Entrar',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }
}
