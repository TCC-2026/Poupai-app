import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/app_input_field.dart';
import '../../../core/navigation/app_routes.dart';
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
        if (_controller.shouldNavigateToDashboard) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            AppRoutes.dashboard,
            (route) => false,
          );
          return;
        }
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
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        
        // Se estiver carregando ou no passo de sucesso, não deixa voltar de jeito nenhum
        if (_controller.isLoading || _controller.currentStep == 7) return;

        // Se estiver nos passos iniciais, o botão de voltar do sistema faz o mesmo que a seta
        if (_controller.currentStep > 1) {
          _controller.previousStep();
        } else {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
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
                  child: PageView(
                    controller: _controller.pageController,
                    physics: const NeverScrollableScrollPhysics(), // Disable swipe
                    children: [
                      _buildNameStep(context),
                      _buildEmailStep(context),
                      _buildPhoneStep(context),
                      _buildPasswordStep(context),
                      _buildConfirmPasswordStep(context),
                      _buildBalanceStep(context),
                      _buildLoadingStep(context),
                    ],
                  ),
                ),
                if (_controller.currentStep <= 6) _buildBottomButton(context),
              ],
            ),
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
        if (!_controller.isLoading && _controller.currentStep < 7)
          AppBackButton(
            onTap: () {
              if (_controller.currentStep > 1) {
                _controller.previousStep();
              } else {
                Navigator.pop(context);
              }
            },
          )
        else
          const SizedBox(width: 48),
        Expanded(
          child: Column(
            children: [
              Text(
                '${_controller.displayStep} de ${_controller.displayTotalSteps}',
                style: TextStyle(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  fontSize: 14,
                  fontWeight: FontWeight.bold
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_controller.displayTotalSteps, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    height: 4,
                    width: _controller.isSocialLogin ? 40 : 20,
                    decoration: BoxDecoration(
                      color: index < _controller.displayStep
                        ? AppColors.primary
                        : (isDark ? AppColors.cardDark : AppColors.surfaceLight),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }),
              )
            ],
          ),
        ),
        const SizedBox(width: 48), // Removed skip button logic
      ],
    );
  }

  Widget _buildStepHeader(BuildContext context, String emoji, String title, String subtitle) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 32)),
        const SizedBox(height: 16),
        Text(
          title,
          style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: TextStyle(
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
            fontSize: 16
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildNameStep(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(context, '👋', 'Como você quer ser chamado?', 'Vamos personalizar sua experiência'),
          AppInputField(
            controller: _controller.nameController,
            hintText: 'Ex: João, Maria, Carlos...',
            prefixIcon: Icons.person_outline,
            onChanged: _controller.onFieldChanged,
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Expanded(child: Divider(color: isDark ? AppColors.cardDark : AppColors.surfaceLight)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'ou', 
                  style: TextStyle(color: isDark ? AppColors.textTertiaryDark : AppColors.textSecondaryLight)
                ),
              ),
              Expanded(child: Divider(color: isDark ? AppColors.cardDark : AppColors.surfaceLight)),
            ],
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _controller.isLoading ? null : _controller.signUpWithGoogle,
            icon: Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              child: const Text(
                'G',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF4285F4),
                ),
              ),
            ),
            label: const Text('Cadastrar com Google'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              side: BorderSide(color: isDark ? AppColors.cardDark : AppColors.surfaceLight),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmailStep(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(context, '📧', 'Qual é o seu e-mail?', 'Usaremos para criar seu acesso seguro'),
          AppInputField(
            controller: _controller.emailController,
            hintText: 'seuemail@exemplo.com',
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            onChanged: _controller.onFieldChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneStep(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(context, '📱', 'Seu número de celular', 'Para recuperar sua conta se precisar'),
          AppInputField(
            controller: _controller.phoneController,
            hintText: '(11) 91234-5678',
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            onChanged: _controller.onFieldChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordStep(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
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
          _buildStepHeader(context, '🛡️', 'Crie uma senha forte', 'Sua segurança é nossa prioridade 🔒'),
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
                Text(
                  'Força da senha', 
                  style: TextStyle(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
                    fontSize: 14
                  )
                ),
                Text(strengthText, style: TextStyle(color: strengthColor, fontSize: 14, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: isDark ? AppColors.cardDark : AppColors.surfaceLight,
                valueColor: AlwaysStoppedAnimation<Color>(strengthColor),
                minHeight: 6,
              ),
            ),
            const SizedBox(height: 16),
            _buildCheckItem(context, '8+ caracteres', _controller.hasMinLength),
            _buildCheckItem(context, 'Letra maiúscula', _controller.hasUppercase),
            _buildCheckItem(context, 'Número', _controller.hasNumber),
            _buildCheckItem(context, 'Símbolo (!@#...)', _controller.hasSymbol),
          ]
        ],
      ),
    );
  }

  Widget _buildCheckItem(BuildContext context, String text, bool isValid) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isValid ? AppColors.positive.withValues(alpha: 0.2) : (isDark ? AppColors.cardDark : AppColors.surfaceLight),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check,
              size: 12,
              color: isValid ? AppColors.positive : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: isValid ? AppColors.positive : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingStep(BuildContext context) {
    final theme = Theme.of(context);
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
              Text(
                'Conta criada com sucesso!',
                style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              AppButton(
                label: 'Entrar no app',
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.dashboard,
                    (route) => false,
                  );
                },
              )
            ],
          )
      ],
    );
  }

  Widget _buildConfirmPasswordStep(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(context, '🔑', 'Confirme sua senha', 'Repita a senha para garantir que está correta'),
          AppInputField(
            controller: _controller.confirmPasswordController,
            hintText: 'Digite a senha novamente',
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            onChanged: _controller.onFieldChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceStep(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStepHeader(context, '💰', 'Saldo inicial', 'Quanto você tem disponível hoje para começar?'),
          AppInputField(
            controller: _controller.balanceController,
            hintText: '0,00',
            prefixIcon: Icons.account_balance_wallet_outlined,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: _controller.onFieldChanged,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
              TextInputFormatter.withFunction((oldValue, newValue) {
                // Garante apenas um ponto ou vírgula
                final count = newValue.text.split(RegExp(r'[,.]')).length - 1;
                if (count > 1) return oldValue;
                return newValue;
              }),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Confira o valor com atenção! Este saldo será usado para inicializar sua conta e aparecerá no seu extrato como "Saldo Inicial".',
                    style: TextStyle(
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPhoneConfirmation() {
    final phone = _controller.phoneController.text;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seu número está correto?'),
        content: Text(
          'O número $phone está certo?\n\n'
          'Ele é super importante para que nosso assistente financeiro possa te enviar dicas personalizadas e te ajudar a poupar de verdade!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ajustar número'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _controller.nextStep();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.black,
            ),
            child: const Text('Tudo certo!'),
          ),
        ],
      ),
    );
  }

  void _showBalanceConfirmation() {
    final balance = _controller.balanceController.text;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Saldo'),
        content: Text(
          'Você confirmou que seu saldo atual é de R\$ $balance?\n\n'
          'Este valor será usado como ponto de partida para suas finanças.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Corrigir'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _controller.nextStep();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.black,
            ),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    bool isActive = _controller.canAdvance;
    
    String label = _controller.currentStep == 6 ? 'Finalizar Cadastro' : 'Continuar';
    IconData icon = _controller.currentStep == 6 ? Icons.check : Icons.arrow_forward;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        children: [
          AppButton(
            label: label,
            icon: icon,
            onPressed: isActive ? () {
              FocusScope.of(context).unfocus(); // Close keyboard
              
              if (_controller.currentStep == 3) {
                _showPhoneConfirmation();
              } else if (_controller.currentStep == 6) {
                _showBalanceConfirmation();
              } else {
                _controller.nextStep();
              }
            } : null,
            backgroundColor: isActive ? AppColors.primary : (isDark ? AppColors.cardDark : AppColors.surfaceLight),
            textColor: isActive ? Colors.black : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
          ),
          if (_controller.currentStep == 1) ...[
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                Navigator.pop(context); // Assuming login is the previous screen
              },
              child: RichText(
                text: TextSpan(
                  text: 'Já tem conta? ',
                  style: TextStyle(
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
                    fontSize: 14
                  ),
                  children: [
                    const TextSpan(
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
