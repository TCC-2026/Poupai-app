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

    // Desde o #18 o swipe executa a ação direto ao soltar depois do limite
    // (70px): esquerda = editar, direita = excluir. Durante o gesto aparece
    // só o fundo da ação correspondente.

    testWidgets('arrastando mostra o fundo da ação de cada lado',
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

      final esquerda =
          await tester.startGesture(tester.getCenter(find.text('Mercado')));
      await esquerda.moveBy(const Offset(-20, 0)); // vence o touch slop
      await esquerda.moveBy(const Offset(-40, 0));
      await tester.pump();
      expect(find.text('Editar'), findsOneWidget);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      expect(find.text('Excluir'), findsNothing);
      await esquerda.up();
      await tester.pumpAndSettle();

      final direita =
          await tester.startGesture(tester.getCenter(find.text('Mercado')));
      await direita.moveBy(const Offset(20, 0));
      await direita.moveBy(const Offset(40, 0));
      await tester.pump();
      expect(find.text('Excluir'), findsOneWidget);
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
      expect(find.text('Editar'), findsNothing);
      await direita.up();
      await tester.pumpAndSettle();
    });

    testWidgets('arrastar para a esquerda além do limite chama onEdit',
        (tester) async {
      var editCalled = false;
      var deleteCalled = false;
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 400,
          child: TransactionTile(
            transaction: _tx,
            onEdit: () => editCalled = true,
            onDelete: () => deleteCalled = true,
          ),
        ),
      ));

      await tester.drag(find.text('Mercado'), const Offset(-150, 0));
      await tester.pumpAndSettle();

      expect(editCalled, isTrue);
      expect(deleteCalled, isFalse);
      // O tile volta ao lugar depois da ação.
      expect(find.text('Editar'), findsNothing);
    });

    testWidgets('arrastar para a direita além do limite chama onDelete',
        (tester) async {
      var editCalled = false;
      var deleteCalled = false;
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 400,
          child: TransactionTile(
            transaction: _tx,
            onEdit: () => editCalled = true,
            onDelete: () => deleteCalled = true,
          ),
        ),
      ));

      await tester.drag(find.text('Mercado'), const Offset(150, 0));
      await tester.pumpAndSettle();

      expect(deleteCalled, isTrue);
      expect(editCalled, isFalse);
      expect(find.text('Excluir'), findsNothing);
    });

    testWidgets('soltar antes do limite não executa nenhuma ação',
        (tester) async {
      var editCalled = false;
      var deleteCalled = false;
      await tester.pumpWidget(_wrap(
        SizedBox(
          width: 400,
          child: TransactionTile(
            transaction: _tx,
            onEdit: () => editCalled = true,
            onDelete: () => deleteCalled = true,
          ),
        ),
      ));

      await tester.drag(find.text('Mercado'), const Offset(-50, 0));
      await tester.pumpAndSettle();
      await tester.drag(find.text('Mercado'), const Offset(50, 0));
      await tester.pumpAndSettle();

      expect(editCalled, isFalse);
      expect(deleteCalled, isFalse);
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
