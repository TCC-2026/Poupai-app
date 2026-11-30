import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poupai/core/constants/app_config.dart';
import 'package:poupai/features/limits/controllers/limit_notification_controller.dart';
import 'package:poupai/features/limits/models/limite_model.dart';
import 'package:poupai/features/profile/pages/about_privacy_page.dart';
import 'package:poupai/features/profile/pages/help_page.dart';
import 'package:poupai/features/profile/pages/notification_settings_page.dart';
import 'package:poupai/features/transactions/models/transaction_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget page) => MaterialApp(home: page);

void main() {
  group('HelpPage', () {
    testWidgets('lista as perguntas e abre a resposta ao tocar', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const HelpPage()));

      final (question, answer) = HelpPage.faq.first;
      expect(find.text(question), findsOneWidget);
      expect(find.text(answer), findsNothing);

      await tester.tap(find.text(question));
      await tester.pumpAndSettle();
      expect(find.text(answer), findsOneWidget);
    });
  });

  group('AboutPrivacyPage', () {
    testWidgets('mostra direitos LGPD, versão e autores', (tester) async {
      await tester.pumpWidget(_app(const AboutPrivacyPage()));

      await tester.scrollUntilVisible(find.text('SEUS DIREITOS (LGPD)'), 200);
      expect(find.text('SEUS DIREITOS (LGPD)'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('SOBRE'), 200);
      final sobre = find.textContaining('Poupaí v${AppConfig.appVersion}');
      expect(sobre, findsOneWidget);
      final texto = tester.widget<Text>(sobre).data!;
      for (final autor in AboutPrivacyPage.authors) {
        expect(texto, contains(autor));
      }
      expect(texto, contains(AboutPrivacyPage.advisor));
    });
  });

  group('NotificationSettingsPage', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    testWidgets('permissão concedida', (tester) async {
      await tester.pumpWidget(
        _app(NotificationSettingsPage(isPermissionGranted: () async => true)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Notificações ativadas'), findsOneWidget);
      // Sem controller, o card do histórico não aparece.
      expect(find.text('HISTÓRICO DO SINO'), findsNothing);
    });

    testWidgets('permissão bloqueada', (tester) async {
      await tester.pumpWidget(
        _app(NotificationSettingsPage(isPermissionGranted: () async => false)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Notificações bloqueadas'), findsOneWidget);
    });

    testWidgets('apaga o histórico do sino após confirmar', (tester) async {
      final controller = LimitNotificationController();
      await tester.runAsync(
        () => controller.checkLimitsCapacity(
          [
            LimiteModel(
              id: 'l1',
              limitemax: 100,
              tipo: 'Alimentação',
              periodo: '2026-11',
            ),
          ],
          [
            TransactionModel(
              id: 't1',
              title: 'Mercado',
              value: 120,
              date: DateTime(2026, 11, 15),
              category: 'Alimentação',
              type: TransactionType.expense,
            ),
          ],
        ),
      );
      // A partir de 50%, um aviso por aumento de gasto: 120% gera 1 aviso.
      expect(controller.notifications, hasLength(1));

      await tester.pumpWidget(
        _app(
          NotificationSettingsPage(
            notificationController: controller,
            isPermissionGranted: () async => true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Apagar histórico'), 200);
      expect(find.text('1 aviso no histórico'), findsOneWidget);

      await tester.tap(find.text('Apagar histórico'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apagar'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(controller.notifications, isEmpty);
      expect(find.text('Nenhum aviso no histórico'), findsOneWidget);
    });
  });
}
