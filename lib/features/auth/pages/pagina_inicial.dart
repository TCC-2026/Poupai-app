/// Pacotes necessários:
/// dependencies:
///   google_fonts: ^6.2.1
///   font_awesome_flutter: ^10.7.0 (opcional, utilizado Icons padrão para compatibilidade imediata)

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

class PaginaInicial extends StatelessWidget {
  const PaginaInicial({super.key});

  // Cores baseadas na imagem
  static const Color bgColor = AppColors.bgDark;
  static const Color cardBg = AppColors.cardDark;
  static const Color accentGreen = AppColors.primary;
  static const Color textSecondary = AppColors.textSecondaryDark;
  static const Color buttonBg = AppColors.fieldBg;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    // Logo
                    Center(
                      child: Image.asset(
                        'assets/images/logo.png',
                        height: 125,
                        width: 125,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) => 
                          const Icon(Icons.favorite, color: accentGreen, size: 60),
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Nome do App
                    Text(
                      "Poupaí",
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Tagline
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Seu dinheiro, sob controle. Simples assim.",
                          style: GoogleFonts.poppins(
                            color: textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    // Lista de Funcionalidades
                    _buildFeatureItem(Icons.trending_up, "Controle seus gastos"),
                    const SizedBox(height: 16),
                    _buildFeatureItem(Icons.security_outlined, "Dados 100% seguros"),
                    const SizedBox(height: 16),
                    _buildFeatureItem(Icons.auto_awesome, "IA financeira integrada"),
                    const SizedBox(height: 56),
                    // Botões de Ação
                    _buildPrimaryButton(context),
                    const SizedBox(height: 16),
                    _buildSecondaryButton(context),
                    const SizedBox(height: 24),
                    // Footer
                    _buildFooter(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: accentGreen.withValues(alpha: 0.8), size: 20),
        ),
        const SizedBox(width: 16),
        Text(
          text,
          style: GoogleFonts.poppins(
            color: Colors.white.withValues(alpha: 0.9),
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentGreen,
          foregroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
        ),
        onPressed: () {
          Navigator.pushNamed(context, '/signup');
        },
        child: Text(
          "Criar conta grátis",
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: buttonBg,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: () {
          Navigator.pushNamed(context, '/login');
        },
        child: Text(
          "Já tenho uma conta",
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: GoogleFonts.poppins(
          color: textSecondary,
          fontSize: 11,
        ),
        children: const [
          TextSpan(text: "Ao continuar, você concorda com os nossos "),
          TextSpan(
            text: "Termos de Uso",
            style: TextStyle(
              color: accentGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
