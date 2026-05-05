import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/navigation/app_routes.dart';

class InitialPage extends StatelessWidget {
  const InitialPage({super.key});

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
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              "Seu dinheiro, sob controle. Simples assim.",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                color: textSecondary,
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      _buildFeatureItem(Icons.trending_up, "Controle seus gastos"),
                      const SizedBox(height: 16),
                      _buildFeatureItem(Icons.security_outlined, "Dados 100% seguros"),
                      const SizedBox(height: 16),
                      _buildFeatureItem(Icons.auto_awesome, "IA financeira integrada"),
                      const SizedBox(height: 56),
                      _buildPrimaryButton(context),
                      const SizedBox(height: 16),
                      _buildSecondaryButton(context),
                      const SizedBox(height: 24),
                      _buildFooter(),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            );
          },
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
        onPressed: () => Navigator.pushNamed(context, AppRoutes.signup),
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
        onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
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
