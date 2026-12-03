import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/core/utils/currency_formatter.dart';
import 'package:poupai/features/dashboard/utils/spending_period_utils.dart';
import 'package:poupai/features/dashboard/widgets/spending_bars_chart.dart';

List<SpendingBar> _bars() => const [
  SpendingBar(
    label: 'Sem 1',
    detailTitle: 'Semana 1 · 01/03–07/03',
    total: 80,
    inPeriod: 80,
  ),
  SpendingBar(
    label: 'Sem 2',
    detailTitle: 'Semana 2 · 08/03–14/03',
    total: 120,
    inPeriod: 120,
  ),
  SpendingBar(
    label: 'Sem 3',
    detailTitle: 'Semana 3 · 15/03–21/03',
    total: 40,
    inPeriod: 40,
  ),
  SpendingBar(
    label: 'Sem 4',
    detailTitle: 'Semana 4 · 29/03–04/04',
    total: 70,
    inPeriod: 30,
    partialNote: 'R\$ 30,00 em março',
  ),
  SpendingBar(
    label: 'Sem 5',
    detailTitle: 'Semana 5 · 05/04–11/04',
    total: 0,
    inPeriod: 0,
    isPlaceholder: true,
  ),
];

Widget _app(List<SpendingBar> bars) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: 350,
        child: SpendingBarsChart(
          bars: bars,
          textStyle: const TextStyle(),
          labelColor: Colors.grey,
          gridColor: Colors.black12,
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('tocar numa barra mostra título e valor', (t) async {
    await t.pumpWidget(_app(_bars()));
    await t.tap(find.text('Sem 2'));
    await t.pump();
    expect(find.text('Semana 2 · 08/03–14/03'), findsOneWidget);
    expect(find.text(CurrencyFormatter.format(120)), findsOneWidget);
  });

  testWidgets('tocar de novo na mesma barra fecha o balão', (t) async {
    await t.pumpWidget(_app(_bars()));
    await t.tap(find.text('Sem 2'));
    await t.pump();
    await t.tap(find.text('Sem 2'));
    await t.pump();
    expect(find.text('Semana 2 · 08/03–14/03'), findsNothing);
  });

  testWidgets('barra com partialNote mostra a terceira linha', (t) async {
    await t.pumpWidget(_app(_bars()));
    await t.tap(find.text('Sem 4'));
    await t.pump();
    expect(find.text('Semana 4 · 29/03–04/04'), findsOneWidget);
    expect(find.text(CurrencyFormatter.format(70)), findsOneWidget);
    expect(find.text('R\$ 30,00 em março'), findsOneWidget);
  });

  testWidgets('placeholder não abre balão', (t) async {
    await t.pumpWidget(_app(_bars()));
    await t.tap(find.text('Sem 5'));
    await t.pump();
    expect(find.textContaining('Semana '), findsNothing);
  });

  testWidgets('tocar fora fecha o balão', (t) async {
    await t.pumpWidget(_app(_bars()));
    await t.tap(find.text('Sem 2'));
    await t.pump();
    await t.tapAt(const Offset(5, 5));
    await t.pump();
    expect(find.text('Semana 2 · 08/03–14/03'), findsNothing);
  });

  testWidgets('segurar e arrastar move o balão para outra barra', (t) async {
    await t.pumpWidget(_app(_bars()));
    final g = await t.startGesture(t.getCenter(find.text('Sem 1')));
    await t.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await g.moveTo(t.getCenter(find.text('Sem 3')));
    await t.pump();
    await g.up();
    await t.pump();
    expect(find.text('Semana 3 · 15/03–21/03'), findsOneWidget);
    expect(find.text('Semana 1 · 01/03–07/03'), findsNothing);
  });

  testWidgets('novas barras fecham o balão', (t) async {
    await t.pumpWidget(_app(_bars()));
    await t.tap(find.text('Sem 2'));
    await t.pump();
    expect(find.text('Semana 2 · 08/03–14/03'), findsOneWidget);
    // Lista nova: a lista const de _bars() é canônica (mesma instância).
    await t.pumpWidget(_app(List.of(_bars())));
    await t.pump();
    expect(find.text('Semana 2 · 08/03–14/03'), findsNothing);
  });

  testWidgets("eixo mostra topo redondo e o valor do meio", (t) async {
    await t.pumpWidget(_app(_bars())); // maior barra: 120
    expect(find.text("R\$ 150"), findsOneWidget);
    expect(find.text("R\$ 75"), findsOneWidget);
  });

  testWidgets("sem gastos o eixo vai até 200", (t) async {
    await t.pumpWidget(
      _app(const [
        SpendingBar(
          label: "Dom",
          detailTitle: "Dom, 29/11",
          total: 0,
          inPeriod: 0,
        ),
      ]),
    );
    expect(find.text("R\$ 200"), findsOneWidget);
    expect(find.text("R\$ 100"), findsOneWidget);
  });
}
