import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/core/widgets/transaction_tile.dart';
import 'package:poupai/features/transactions/models/transaction_model.dart';

final _tx = TransactionModel(
  id: 'tx-1',
  title: 'Mercado',
  value: 180.0,
  date: DateTime(2026, 5, 21),
  category: 'Alimentação',
  type: TransactionType.expense,
);

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(body: child),
    );

void main() {
  group('TransactionTile sem callbacks', () {
    testWidgets('renderiza sem botões de swipe visíveis', (tester) async {
      await tester.pumpWidget(_wrap(
        TransactionTile(transaction: _tx),
      ));
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });
  });

  group('TransactionTile com callbacks', () {
    testWidgets('renderiza o tile com título da transação', (tester) async {
      await tester.pumpWidget(_wrap(
        TransactionTile(
          transaction: _tx,
          onEdit: () {},
          onDelete: () {},
        ),
      ));
      expect(find.text('Mercado'), findsOneWidget);
    });

    testWidgets('swipe para a esquerda revela ícones de editar e excluir',
        (tester) async {
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 400,
          child: TransactionTile(
            transaction: _tx,
            onEdit: () {},
            onDelete: () {},
          ),
        ),
      ));

      // Swipe completo para a esquerda (mais que 72px de threshold)
      await tester.drag(find.text('Mercado'), const Offset(-150, 0));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('toque no botão editar dispara onEdit callback', (tester) async {
      bool editCalled = false;
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 400,
          child: TransactionTile(
            transaction: _tx,
            onEdit: () => editCalled = true,
            onDelete: () {},
          ),
        ),
      ));

      await tester.drag(find.text('Mercado'), const Offset(-150, 0));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pump();

      expect(editCalled, isTrue);
    });

    testWidgets('toque no botão excluir dispara onDelete callback',
        (tester) async {
      bool deleteCalled = false;
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 400,
          child: TransactionTile(
            transaction: _tx,
            onEdit: () {},
            onDelete: () => deleteCalled = true,
          ),
        ),
      ));

      await tester.drag(find.text('Mercado'), const Offset(-150, 0));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();

      expect(deleteCalled, isTrue);
    });

    testWidgets('onTap é chamado ao tocar no tile sem swipe aberto',
        (tester) async {
      bool tapCalled = false;
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 400,
          child: TransactionTile(
            transaction: _tx,
            onEdit: () {},
            onDelete: () {},
            onTap: () => tapCalled = true,
          ),
        ),
      ));

      await tester.tap(find.text('Mercado'));
      await tester.pump();

      expect(tapCalled, isTrue);
    });

    testWidgets('onTap NÃO é chamado quando o swipe está aberto',
        (tester) async {
      bool tapCalled = false;
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 400,
          child: TransactionTile(
            transaction: _tx,
            onEdit: () {},
            onDelete: () {},
            onTap: () => tapCalled = true,
          ),
        ),
      ));

      // Abre o swipe sem ultrapassar o threshold de ação
      await tester.drag(find.text('Mercado'), const Offset(-60, 0));
      await tester.pump();

      await tester.tap(find.text('Mercado'));
      await tester.pump();

      expect(tapCalled, isFalse);
    });
  });
}
