import '../../../core/utils/currency_formatter.dart';

/// Regras dos alertas de limite — iguais às da Cloud Function
/// (`functions/src/limit_calc.ts`), para o sino e o push dizerem o mesmo.
///
/// A partir de 50% do limite, cada aumento do gasto da categoria no mês gera
/// um alerta com o % exato usado e o que falta. O último gasto alertado é
/// guardado; se o gasto cair (exclusão), a referência desce junto.

const limitAlertThresholdPercent = 50;

int _toCents(double value) => (value * 100).round();

typedef LimitAlertDecision = ({bool alert, double lastSpent});

LimitAlertDecision decideLimitAlert({
  required double spent,
  required double limit,
  required double lastSpent,
}) {
  final spentCents = _toCents(spent);
  final limitCents = _toCents(limit);
  final lastCents = _toCents(lastSpent);

  final reachedThreshold =
      spentCents * 100 >= limitCents * limitAlertThresholdPercent;
  if (reachedThreshold && spentCents > lastCents) {
    return (alert: true, lastSpent: spent);
  }
  if (spentCents < lastCents) return (alert: false, lastSpent: spent);
  return (alert: false, lastSpent: lastSpent);
}

/// Título e mensagem do alerta. % usado arredondado para baixo, em centavos.
({String title, String body}) buildLimitAlertText({
  required String category,
  required double spent,
  required double limit,
}) {
  final spentCents = _toCents(spent);
  final limitCents = _toCents(limit);
  final usedPercent = (spentCents * 100) ~/ limitCents;

  if (spentCents < limitCents) {
    final remaining = CurrencyFormatter.format((limitCents - spentCents) / 100);
    return (
      title: 'Limite de $category: $usedPercent% usado',
      body:
          'Você já usou $usedPercent% do limite de $category. '
          'Restam $remaining (${100 - usedPercent}%).',
    );
  }
  if (spentCents == limitCents) {
    return (
      title: 'Limite de $category atingido',
      body: 'Você usou 100% do limite de $category.',
    );
  }
  final over = CurrencyFormatter.format((spentCents - limitCents) / 100);
  return (
    title: 'Limite de $category ultrapassado',
    body: 'Você passou $over do limite de $category (usou $usedPercent%).',
  );
}
