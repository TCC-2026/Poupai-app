/// Pacotes necessários:
/// dependencies:
///   google_fonts: ^6.2.1
///   font_awesome_flutter: ^10.7.0 (opcional, utilizado Icons padrão para compatibilidade imediata)

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PaginaInicial extends StatelessWidget {
  const PaginaInicial({super.key});

  // Cores baseadas na imagem
  static const Color bgColor = Color(0xFF0B0D14);
  static const Color cardBg = Color(0xFF0D1214);
  static const Color accentGreen = Color(0xFF00FF85);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color buttonBg = Color(0xFF151821);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              const SizedBox(height: 40),
              // Logo
              Center(
                child: Image.asset(
                  'layout/logo.png',
                  height: 100,
                  width: 100,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => 
                    const Icon(Icons.favorite, color: accentGreen, size: 60),
                ),
              ),
              const SizedBox(height: 24),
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
                    "Seu dinheiro, sob controle. Simples assim. ",
                    style: GoogleFonts.poppins(
                      color: textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Text("🚀"),
                ],
              ),
              const SizedBox(height: 48),
              // Card de Saldo
              _buildBalanceCard(),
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
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Saldo disponível",
            style: GoogleFonts.poppins(
              color: textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "R\$ 12.847,50",
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          // Gráfico de Barras Simples
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _buildBar("Set", 20),
              _buildBar("Out", 40),
              _buildBar("Nov", 25),
              _buildBar("Dez", 55),
              _buildBar("Jan", 35),
              _buildBar("Fev", 65, isHighlighted: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBar(String label, double height, {bool isHighlighted = false}) {
    return Column(
      children: [
        Container(
          height: height,
          width: 32,
          decoration: BoxDecoration(
            color: isHighlighted ? accentGreen : accentGreen.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: isHighlighted ? accentGreen : textSecondary,
            fontSize: 10,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Row(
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
