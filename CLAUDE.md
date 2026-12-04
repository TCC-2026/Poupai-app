# Poupai — CLAUDE.md

Aplicativo mobile de gestão financeira pessoal com IA, desenvolvido como TCC no Centro Universitário Hermínio Ometto (FHO). Stack: Flutter + Firebase + Node.js (backend planejado) + Gemini API.

> **Instrução para Claude:** Após qualquer implementação ou alteração relevante no projeto, atualizar este arquivo refletindo: status de RFs/RNs implementados, novos arquivos criados, débitos técnicos resolvidos ou adicionados, e mudanças de arquitetura ou convenções. Manter o arquivo sempre sincronizado com o estado real do código.

---

## Estrutura de Pastas

```
lib/
├── main.dart
├── firebase_options.dart
├── core/
│   ├── constants/
│   │   ├── app_colors.dart             # Todas as cores do app — usar aqui, nunca inline
│   │   └── app_categories.dart         # Categorias de receitas e despesas — fonte única de verdade
│   │   ├── app_config.dart             # AppConfig: número do WhatsApp do agente (whatsappAgentPhone/whatsappAgentUri) e appVersion
│   ├── navigation/app_routes.dart      # Roteamento centralizado — usar AppRoutes.<nome> nas navegações
│   ├── interfaces/
│   │   ├── i_auth_repository.dart      # Contrato para AuthRepository
│   │   └── i_transaction_repository.dart  # Contrato para TransactionRepository
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── home_widget_service.dart    # Atualiza widget Android (saldo) e configura número WhatsApp
│   │   ├── push_notification_service.dart  # Singleton FCM: permissão, token em users/{uid}.fcmToken, exibe push em foreground
│   │   └── theme_controller.dart       # ChangeNotifier + singleton `themeController` — importar daqui
│   ├── utils/
│   │   ├── currency_formatter.dart
│   │   └── password_rules.dart         # PasswordRules (RN003): regras da senha usadas no cadastro e no "Alterar senha"
│   └── widgets/                        # Componentes reutilizáveis globais
│       ├── app_button.dart
│       ├── app_input_field.dart
│       ├── app_card.dart
│       ├── app_back_button.dart
│       ├── transaction_tile.dart       # StatefulWidget com swipe-to-reveal (onEdit/onDelete/onTap/peek); sem callbacks = comportamento atual
│       └── theme_toggle_button.dart
├── features/
│   ├── auth/
│   │   ├── pages/
│   │   │   ├── login_page.dart
│   │   │   ├── signup_page.dart          # Onboarding multi-etapa: 7 passos (email) ou 3 passos (Google)
│   │   │   ├── forgot_password_page.dart # Recuperação de senha — 2 estados: formulário e confirmação
│   │   │   └── initial_page.dart         # Landing page
│   │   ├── controllers/
│   │   │   ├── signup_controller.dart
│   │   │   └── forgot_password_controller.dart
│   │   └── repositories/auth_repository.dart
│   ├── dashboard/
│   │   ├── pages/dashboard_page.dart   # Shell principal com 5 abas; GlobalKey<LimitesScreenState> e GlobalKey<TransactionsPageState>; onTap do tab Extratos dispara showSwipeHint()
│   │   ├── utils/spending_period_utils.dart  # Puro: sundayOf, weeksOfMonth, buildWeekSummary, buildMonthSummary → SpendingSummary/SpendingBar
│   │   └── widgets/
│   │       ├── financial_header.dart   # Header com saudação, Saldo Total (+ toggle de visibilidade), sino de notificações (badge + bottom sheet)
│   │       ├── spending_summary_card.dart # Card "hero stat" de gastos (valor + variação %), abas Semana/Mês, setinhas ‹ › de período
│   │       ├── spending_bars_chart.dart   # Barras em pílula (dois tons) + balão de valor ao tocar/segurar; recebe o TextStyle base (sem google_fonts, testável)
│   │       └── recent_transactions_section.dart  # Card de gastos + últimas transações
│   ├── limits/
│   │   ├── models/limite_model.dart              # Modelo de limite (tipo, limitemax, periodo YYYY-MM)
│   │   ├── models/limit_notification.dart        # Modelo de notificação in-memory (id, limiteId, title, message, isRead)
│   │   ├── controllers/
│   │   │   └── limit_notification_controller.dart  # ChangeNotifier — a partir de 50%, um aviso por aumento do gasto (% exato); persiste em SharedPreferences
│   │   ├── utils/limit_alert_rules.dart            # Puro: decideLimitAlert e buildLimitAlertText — mesma regra/texto da Cloud Function
│   │   ├── pages/limites_screen.dart             # Lista + donut, CRUD, clonagem, destacarLimite(id) via notificação
│   │   └── repositories/limites_repository.dart  # Firestore CRUD + stream combinado limites+gastos
│   ├── transactions/
│   │   ├── models/transaction_model.dart   # Modelo de transação (TransactionType enum, titulo obrigatório, dataVencimento opcional — apenas despesas)
│   │   ├── pages/
│   │   │   ├── add_transaction_page.dart  # Criação e edição unificadas; aceita `TransactionModel?` opcional
│   │   │   └── transactions_page.dart     # State público (TransactionsPageState); swipe-to-edit/delete; onTap abre bottom sheet de detalhe; showSwipeHint() acionado pelo dashboard na 1ª visita da sessão; botão "Exportar extrato" na AppBar
│   │   ├── repositories/transaction_repository.dart
│   │   ├── services/transaction_export_service.dart  # ExportFormat (xlsx/csv); grava o arquivo temporário e abre o compartilhamento (share_plus)
│   │   ├── utils/transaction_export_utils.dart       # Funções puras: buildTransactionsCsv, encodeCsvUtf8WithBom, buildTransactionsXlsx
│   │   └── utils/transaction_filter_utils.dart       # Puro: TransactionTypeFilter, filterTransactions, categoriesForTypeFilter, keepCategoriesForType, monthKeyOf, adjacentMonth, monthLabelLong
│   └── profile/
│       ├── pages/
│       │   ├── profile_page.dart                # Perfil: cartão do topo abre "Editar perfil" (nome); menus Notificações, Segurança, Exportar meus dados, Falar com o Poupaí, Ajuda & FAQ, Privacidade e Sobre
│       │   ├── notification_settings_page.dart  # Status da permissão, atalho para as configurações do Android (app_settings), apagar histórico do sino
│       │   ├── security_page.dart               # Forma de login; "Alterar senha" (e-mail) via AuthRepository.changePassword
│       │   ├── help_page.dart                   # FAQ fixo (HelpPage.faq)
│       │   └── about_privacy_page.dart          # Dados guardados, uso, direitos LGPD, versão e autores
│       ├── widgets/profile_subpage_scaffold.dart  # ProfileSubpageScaffold, ProfileSectionCard, ProfileParagraph (sem google_fonts, testáveis)
│       └── utils/profile_synthesis_utils.dart  # Funções puras: filtrarPorPeriodo, calcSubtitulo, calcLabelSecao, pluralLancamento
└── shared/
    └── widgets/user_avatar.dart
```

---

## Arquitetura

- **State management:** `ChangeNotifier` para tema global; `StatefulWidget` para estado local; `StreamBuilder` para dados em tempo real do Firestore.
- **Camadas:** Pages (UI) → Controllers (lógica de formulário) → Repositories (Firestore/Firebase) → Services (utilitários cross-cutting).
- **Interfaces:** `IAuthRepository` e `ITransactionRepository` em `core/interfaces/`. Repositories concretos implementam essas interfaces.
- **Banco de dados:** Cloud Firestore. Estrutura: `/users/{uid}/transacoes` (coleção única com campo `type: 'income' | 'expense'`).
- **Autenticação:** Firebase Auth — email/senha, Google Sign-In. Apple Sign-In removido da UI (botão retirado na branch `fix/ajustes-apresentacao`).
- **Google Sign-In web vs mobile:** `AuthRepository.signInWithGoogle()` usa `kIsWeb` para bifurcar: web → `FirebaseAuth.signInWithPopup(GoogleAuthProvider())`; mobile → fluxo `google_sign_in` (`_googleSignIn.authenticate()`). O Web Client ID fica em `web/index.html` via meta tag `google-signin-client_id`. Nunca usar `GoogleSignIn.authenticate()` no web — é API exclusivamente mobile.
- **Configuração Android:** `android/app/google-services.json` commitado no repositório (privado). Não remover — necessário para Google Sign-In e Firebase.
- **Versões do build Android:** Gradle 8.14.3 (`gradle-wrapper.properties`), AGP 8.11.1 e Kotlin 2.2.20 (`settings.gradle.kts`) — mínimos exigidos pelo Flutter 3.47+. Build requer **JDK 17–23**: o JDK embutido no Android Studio recente é Java 25, incompatível com Gradle 8.x; apontar o Flutter para um JDK 17 com `flutter config --jdk-dir=<caminho>`.
- **Roteamento:** Centralizado em `core/navigation/app_routes.dart`. Usar sempre `AppRoutes.<constante>` nas navegações nomeadas. Para telas sem rota nomeada (ex: `AddTransactionPage`), usar `MaterialPageRoute` diretamente.
- **themeController:** Singleton em `core/services/theme_controller.dart`. Nunca importar de `main.dart`.
- **Auth state no startup:** `main.dart` verifica `FirebaseAuth.instance.currentUser` após `Firebase.initializeApp()`. Usuários já logados vão direto ao dashboard.
- **Fluxo de logout:** Navega para `AppRoutes.initial` (landing page), limpando toda a pilha de navegação. `AuthRepository.signOut()` só aguarda o `FirebaseAuth.signOut()`; o `GoogleSignIn.signOut()` (no Android, `clearCredentialState` do Credential Manager, que leva alguns segundos) roda em segundo plano com `unawaited` e só para contas Google — antes ele era aguardado para todos e atrasava a saída.
- **Fluxo de cadastro:** Email — 7 passos (nome → email → telefone → senha → confirmar → saldo → sucesso). Google — 3 passos (telefone → saldo → sucesso). Saldo inicial salvo em `users/{uid}.initialBalance` e como receita `"Saldo Inicial"`.
- **Telefone no cadastro:** Obrigatório (mínimo 10 dígitos). Unicidade verificada antes de gravar pela Cloud Function `isPhoneAvailable` (`AuthService._isPhoneAvailable`, pacote `cloud_functions`, região `southamerica-east1`) — o app não lê mais a coleção `users`. Falha fechado: sem resposta da função, o cadastro mostra erro de conexão e não continua. Necessário para integração WhatsApp (RF016/RF022).
- **Guard de double-submit:** Usar flag `_isSaving` local para desabilitar botão durante operações assíncronas. Em modais com `StatefulBuilder`, o flag deve ser local à função (não campo da classe).
- **Dashboard — botão voltar do sistema:** Abre `AlertDialog` "Sair do app?"; confirmar chama `SystemNavigator.pop()`.
- **Limites por categoria:** Coleção `/users/{uid}/limites` com campos `tipo`, `limitemax`, `periodo` (formato `YYYY-MM`). `LimitesRepository._combineLatest` combina streams de limites e transações em memória, evitando índice Firestore composto.
- **Notificações in-app de limite:** `LimitNotificationController` (ChangeNotifier) recebe `List<LimiteModel>` e `List<TransactionModel>` via `checkLimitsCapacity()`, filtra por categoria **e** por `limite.periodo`, e, quando o gasto da categoria no mês está **≥ 50%** do limite **e maior que o último gasto alertado**, gera uma `LimitNotification` com o % exato usado e o que falta ("Você já usou 63% do limite de Alimentação. Restam R$ 148,00 (37%)."; 100% → "atingido"; acima → "ultrapassado" com o valor excedente). Regra e texto em `limit_alert_rules.dart` (`decideLimitAlert`/`buildLimitAlertText`), iguais aos da Cloud Function. Se o gasto cair (exclusão), a referência desce junto e o alerta volta a disparar quando subir. O % é calculado em centavos e arredondado para baixo. ID da notificação é único por aviso (`'${limiteId}_${periodo}_${microssegundos}_…'`). Estado persistido em `SharedPreferences` (chaves `limit_notifications` = histórico visual e `limit_last_alerted_spent` = último gasto alertado por `'${limiteId}_${periodo}'`; a chave antiga `limit_logical_alerts`, dos níveis 50/80/100, é apagada ao carregar); `clearNotifications()` (botão "Apagar histórico" no sino ou em Perfil → Notificações) limpa só o histórico, sem redisparar alertas. Persistência é local ao dispositivo. `checkLimitsCapacity` é `async` (aguarda o carregamento do estado) e é sempre chamado via `addPostFrameCallback` para não acionar `notifyListeners()` durante a fase de build.
- **Push notifications (FCM):** `PushNotificationService.instance.initialize()` é chamado em `main.dart` após `Firebase.initializeApp()`. Pede permissão (`POST_NOTIFICATIONS` no `AndroidManifest.xml`), salva o token FCM em `users/{uid}.fcmToken` (atualizado em login e `onTokenRefresh`) e exibe mensagens recebidas em foreground via `flutter_local_notifications` (canal Android `usage_alerts`). Em background, a notificação é exibida pelo sistema. `flutter_local_notifications` exige *core library desugaring* em `android/app/build.gradle.kts`.
- **Cloud Functions (`functions/`):** TypeScript, Node 22 (`runtime: nodejs22` no `firebase.json` — o Node 20 foi desativado pelo Google em 30/10/2026), compilado para `functions/lib/` (não versionado — `predeploy` no `firebase.json` roda o build no `firebase deploy`). `onTransactionWritten` (região `southamerica-east1`) dispara a cada escrita em `users/{uid}/transacoes`, recalcula o gasto **só das categorias/meses de despesa afetados pela escrita** (lógica pura em `functions/src/limit_calc.ts`: `computeCategorySpending`, `decideAlert`, `buildAlertText` — testada com `node:test`, `cd functions && npm test`; arquivos de lógica pura não importam `firebase-admin`/`firebase-functions`) e envia push FCM com o % exato quando o gasto está ≥ 50% do limite e subiu desde o último alerta. O último gasto alertado fica em `users/{uid}/limitAlerts/{periodo}_{categoria}.lastSpent`, gravado em transação Firestore **antes** do envio (evita push duplicado; se o envio falhar, aquele alerta se perde). Os documentos antigos `{periodo}_{categoria}_{nivel}` ficam sem uso. `isPhoneAvailable` (callable, `southamerica-east1`, aceita chamada sem login) recebe `{ phone }` e devolve só `{ available }` — consulta `users` pelo telefone com o Admin SDK e ignora a conta do próprio chamador; validação e regra em `functions/src/phone.ts` (puro, testado). `index.ts` também define `onWhatsappRegistration` (gatilho em `whatsappRegistrations/{id}` para o chatbot), mas ela **não é exportada** — não é publicada no deploy. `functions/node_modules/` e `functions/lib/` são ignorados (`functions/.gitignore`).
- **Saldo persistido (`users/{uid}.balance`):** Cloud Functions `onTransactionBalanceSync` (a cada escrita em `users/{uid}/transacoes`, do app ou do agente) e `onUserBalanceBackfill` (escrita em `users/{uid}` sem `balance` numérico — preenche contas antigas no próximo login, quando o app grava o token FCM), ambas em `southamerica-east1`. As duas chamam `syncBalance` (`functions/src/balance_sync.ts`): em transação Firestore, recalcula receitas − despesas a partir de **todas** as transações (lógica pura `computeBalance` em `functions/src/balance.ts`, mesma regra do app, arredondada a centavos) e grava `balance` + `balanceUpdatedAt`; se o documento do usuário não existe (conta excluída), não faz nada. Serve para o agente do WhatsApp ler o saldo sem somar transações. O app **continua calculando** o saldo localmente (tempo real e offline) — não lê esse campo. O campo fica alguns segundos atrás da escrita (latência da função).
- **Regras do Firestore:** versionadas em `firestore.rules` (referenciado no `firebase.json`). Cada usuário só lê/escreve em `users/{uid}` e subcoleções; todo o resto é negado ao app. Agente e Cloud Functions usam o Admin SDK e ignoram as regras. Publicar **só** com `firebase deploy --only firestore:rules --project poupai-db` (validar antes com `--dry-run`). Pré-requisito: o app não pode consultar `users` fora do próprio documento — por isso a unicidade de telefone é checada pela `isPhoneAvailable`.
- **Sino de notificações no header:** `FinancialHeader` exibe ícone com badge de contagem de não-lidas. Toque abre `ModalBottomSheet` com lista de notificações; tap em item marca como lida e navega para a aba Limites via `onNotificationTap(limiteId)`.
- **Navegação notificação → limite:** `_onNotificationTapped` em `_DashboardPageState` muda `_currentIndex` para 2 e chama `_limitesKey.currentState?.destacarLimite(limiteId)` via `addPostFrameCallback`. `destacarLimite` força modo lista, aplica pulse animation no card por 3 s e rola o `ListView` até o item via `ScrollController.animateTo`.
- **Home Widget Android:** `CustomHomeWidget.kt` lê `balance_summary` e `whatsapp_phone` via plugin `home_widget`. Número do WhatsApp vem de `AppConfig.whatsappAgentPhone` (`main.dart` grava no widget) — trocar para produção antes do lançamento.
- **Recuperação de senha:** `ForgotPasswordPage` + `ForgotPasswordController`. Integra com `FirebaseAuth.sendPasswordResetEmail`. Rota `AppRoutes.forgotPassword`.
- **Edição/exclusão de transações:** `TransactionTile` é `StatefulWidget` com `AnimationController` para swipe. Sem callbacks (`onEdit`/`onDelete`/`onTap` null) → swipe desabilitado (dashboard inalterado). `peek: true` dispara hint animation (wiggle esquerda→direita→centro, ~620ms) mostrando ambos os lados.
- **Detail bottom sheet de transação:** `onTap` no `TransactionTile` da tela Extratos abre `ModalBottomSheet` com cabeçalho colorido (valor, categoria, ícone) e cards de data, categoria, descrição. Botões "Fechar" e "Editar" no rodapé.
- **Hint de swipe (session-based):** `_DashboardPageState` usa `GlobalKey<TransactionsPageState>` e flag estática `_extratosHintShown`. No primeiro `onTap` no tab Extratos da sessão, chama `showSwipeHint()` via `addPostFrameCallback`. `SharedPreferences` removido — hint reseta a cada abertura do app. Padrão idêntico ao `_limitesKey`/`destacarLimite`.
- **Formulário unificado (criar/editar):** `AddTransactionPage` aceita `TransactionModel? transaction`. Se preenchido → modo edição: campos pré-carregados, toggle de tipo bloqueado (`IgnorePointer` + `Opacity(0.45)`), chama `updateTransaction`. Sem parâmetro → modo criação normal.
- **Telas do Perfil:** `profile_page.dart` abre as subtelas com `MaterialPageRoute` (sem rota nomeada) usando `ProfileSubpageScaffold`. "Editar perfil" (toque no cartão do topo ou no menu) troca só o **nome** — `AuthRepository.updateDisplayName` atualiza o `displayName` do Firebase Auth e `users/{uid}.name`; o telefone não é editável (é o vínculo com o WhatsApp e passa pela checagem de unicidade). "Segurança" → `AuthRepository.changePassword` (reautentica com a senha atual e chama `updatePassword`; conta Google só vê o aviso de que a senha é do Google). "Notificações" recebe o `LimitNotificationController` da dashboard (`ProfilePage(notificationController:)`), para "Apagar histórico" refletir no sino na hora. "Exportar meus dados" exporta todo o histórico (XLSX/CSV) com `TransactionExportService`. "Falar com o Poupaí" abre `AppConfig.whatsappAgentUri` com `url_launcher` (o `AndroidManifest.xml` já declara `<queries>` para `wa.me`/`com.whatsapp`).
- **Exclusão definitiva de conta (RF005/RN006):** item "Excluir Conta" na seção CONTA de `profile_page.dart`. Fluxo: dialog de confirmação reforçado (irreversível) → reautenticação (senha via `EmailAuthProvider` em bottom sheet com `AppInputField`, ou popup do Google via `reauthenticateWithCredential`/`reauthenticateWithPopup`, detectado por `user.providerData.first.providerId`) → `AuthRepository.deleteAccount()` apaga em lote `/users/{uid}/transacoes`, `/users/{uid}/limites`, o doc `/users/{uid}` e o usuário no Firebase Auth → `HomeWidgetService.clearWidget()` limpa o widget Android → navega para `AppRoutes.initial` limpando a pilha. Métodos novos em `IAuthRepository`/`AuthRepository`: `reauthenticateWithPassword`, `reauthenticateWithGoogle`, `deleteAccount`. Sem teste automatizado (mesmo padrão do débito técnico #1 — depende de Firebase real); validação manual.
- **Filtros do Extrato:** abas fixas **Todos / Receitas / Despesas** (cabem na largura, sem rolagem) e, abaixo, uma fila de chips só com as categorias do tipo escolhido ("Todas" + categorias; em Todos, receitas e despesas sem repetir "Outros"). Tipo e categorias se combinam (ex.: Despesas + Alimentação, Lazer); ao trocar de tipo, saem as categorias que não existem no novo tipo. Lógica em `transaction_filter_utils.dart` (puro, testado) — a exportação "Mês exibido (com os filtros)" usa o mesmo resultado. Antes era uma única fila com 21 chips misturando tipo e categoria, com "Outros" duplicado. O mês é escolhido com setinhas ‹ › ("Dezembro 2026") que andam só entre os meses com lançamentos (`adjacentMonth`, `monthLabelLong`) — substituiu a faixa de meses com rolagem lateral. O stream de transações é criado uma vez no `State` (antes, `getCombinedTransactions()` dentro do `build` remontava a tela a cada toque e a rolagem voltava ao início).
- **Grid de categorias:** 4 colunas (`crossAxisCount: 4`, `childAspectRatio: 0.85`, ícone 22px, texto 9px) em ambos os modos de `AddTransactionPage`.
- **Header da dashboard só com Saldo Total:** `FinancialHeader` não recebe mais `receitas`/`despesas` — mostrava um card com Receitas/Despesas/Saldo Mês redundante com a síntese já existente em `profile_page.dart`. `_HomeContent` (`dashboard_page.dart`) não computa mais esses totais mensais, só o `balance` (saldo total) via `fold` sobre todas as transações.
- **Card de gastos da dashboard (RF011):** `SpendingSummaryCard` substituiu o antigo `FinancialBarChart` (receita vs despesa com filtros de mês/ano). Foca só em despesas: valor total do período + variação % vs. período anterior equivalente (vermelho se o gasto subiu, verde se caiu — `AppColors.negative`/`positive`), barras em pílula (`AppColors.primary`). Semana sempre de **domingo a sábado**. Abas "Semana" (uma barra por dia Dom–Sáb, dias depois de hoje em placeholder tracejado) / "Mês" (uma barra por semana Dom→Sáb que tem ao menos um dia do mês — 4 a 6 barras, rótulos "Sem 1"…; a semana da virada aparece nos dois meses, com a parte de outro mês empilhada em cima em `AppColors.primary` apagado; semanas inteiramente no futuro em placeholder), no mesmo padrão visual do `_buildSegmentedControl` de `profile_page.dart`. O número do topo do Mês é o **mês do calendário** (bate com Limites/Extratos); a comparação usa o período anterior até o mesmo dia quando o período é o atual (no mês, limitado ao último dia do mês anterior), ou inteiro quando é passado. Tocar na % abre um `Tooltip` curto com o que ela compara ("Variação do gasto vs. 22/11–25/11", ou "vs. outubro" num mês passado — `SpendingSummary.comparisonLabel`). Despesas com data depois de hoje não entram em nenhuma soma. Setinhas ‹ › entre o cabeçalho e o valor navegam pelos períodos passados (› desabilitada no atual; trocar de aba volta ao atual; título "Gastos essa semana/esse mês" no atual e "Gastos da semana/do mês" nos passados). Tocar numa barra abre um balão com o título do período e o valor (e "R$ X em <mês>" quando a semana cruza o mês); tocar de novo, fora, ou trocar de período fecha (`ValueKey` de aba+período no `SpendingBarsChart`); segurar e arrastar move o balão. Cálculos em `spending_period_utils.dart` (puro, testado); barras e balão em `spending_bars_chart.dart`. `financial_bar_chart.dart` e `models/financial_entry.dart` foram removidos (sem outros usos). `fl_chart` continua no projeto só por causa do donut de limites (RF008).
- **Consistência visual dos cards da dashboard:** `SpendingSummaryCard` ganhou a mesma borda sutil (`AppColors.primary` alpha 0.2 dark / 0.1 light) que o card "Saldo Total" de `FinancialHeader` já tinha — antes só o Saldo tinha borda. Gap interno de `FinancialHeader` (saudação → card Saldo) alinhado para 20px, igual ao gap entre `FinancialHeader` e `SpendingSummaryCard` em `dashboard_page.dart` (antes era 24 vs 20). `SpendingSummaryCard` ganhou uma linha guia sólida e sutil (`gridColor`) no topo da área das barras, alinhada com o rótulo do eixo — antes o número ficava sem nenhuma referência visual. Eixo com valores redondos: topo = `niceAxisTop(maior barra)` (188 → 200, 145 → 150; passos 1/1,5/2/2,5/3/4/5/6/8 × 10ⁿ; sem gastos 200) e uma segunda linha guia na metade com o valor ao lado; rótulos via `formatAxisValue` ("R$ 1,5 mil" a partir de mil). A altura das barras é proporcional ao topo do eixo (a linha do topo e a do meio batem com os valores). O balão de uma barra alta desce sobre a barra em vez de subir mais de 20px acima do gráfico.

---

## Convenções

- **Nomenclatura de arquivos:** `snake_case` com sufixo do tipo (`_page`, `_controller`, `_repository`, `_widget`). Todos os arquivos em inglês.
- **Cores:** Sempre usar `AppColors`. Nunca `Color(0xFF...)` inline.
- **Categorias:** Sempre usar `AppCategories` de `core/constants/app_categories.dart`. Nunca duplicar listas de categorias localmente.
- **Widgets reutilizáveis:** Usar `AppButton`, `AppInputField`, `AppCard` de `core/widgets/`. Não criar variantes ad-hoc.
- **Avatar de usuário:** Usar `UserAvatar` de `shared/widgets/user_avatar.dart`. Não criar `CircleAvatar` com lógica de iniciais inline.
- **Modelo de transação:** Usar **somente** `features/transactions/models/transaction_model.dart`.
- **Rotas:** Usar `AppRoutes.<constante>` em vez de strings literais (`'/dashboard'`, `'/login'`, etc.).
- **Lockfiles versionados:** `pubspec.lock` (e `ios/Podfile.lock`, quando existir) são commitados — recomendação oficial do Dart para aplicativos, garante as mesmas versões de dependências em todas as máquinas. Commitar o lock junto com qualquer mudança no `pubspec.yaml`.

---

## Dependências Relevantes

| Pacote | Uso |
|---|---|
| `firebase_auth` | Autenticação |
| `cloud_firestore` | Banco de dados |
| `cloud_functions` | Chama a Cloud Function `isPhoneAvailable` no cadastro |
| `google_sign_in` | Login Google |
| `sign_in_with_apple` | Login Apple |
| `fl_chart` | Gráficos — gráfico donut de limites (RF008) |
| `home_widget` | Widget Android na tela inicial |
| `firebase_messaging` | Push notifications (FCM) — alertas de limite |
| `flutter_local_notifications` | Exibe push recebido com o app em foreground |
| `shared_preferences` | Persistência local das notificações de limite |
| `intl` | Formatação de moeda e datas |
| `share_plus` | Compartilhamento do extrato exportado (RF012) |
| `excel` | Geração do extrato em XLSX (RF012) |
| `url_launcher` | Abre o WhatsApp do agente ("Falar com o Poupaí") |
| `app_settings` | Abre as configurações de notificação do Android |
| `path_provider` | Diretório temporário do arquivo exportado |
| `google_fonts` | Tipografia |

---

## Requisitos Funcionais — Status

| RF | Descrição | Status |
|---|---|---|
| RF001/RF002 | Cadastro e login email/senha | Implementado |
| RF003 | Login via Google | Implementado |
| RF004 | Recuperação de senha | Implementado (`ForgotPasswordPage` + Firebase `sendPasswordResetEmail`) |
| RF005 | Exclusão de conta | Implementado (`ProfilePage` → reautenticação → `AuthRepository.deleteAccount()`) |
| RF006/RF007 | Inserção, edição e exclusão de receitas e despesas | Implementado (edição via swipe na tela Extratos; `dataVencimento` pendente em RF007) |
| RF008/RF009 | Limites de gastos por categoria | Implementado (`LimitesScreen`: CRUD, barra de progresso, gráfico donut, clonagem de mês, navegação por mês) |
| RF010 | Lista de lançamentos com filtros | Implementado |
| RF011 | Dashboard gráfico | Implementado (`SpendingSummaryCard`: card de gastos com abas Semana/Mês, setinhas de período e balão de valor por barra) |
| RF012 | Exportação XLSX/CSV | Implementado (botão "Exportar extrato" nos Extratos: formato Excel (.xlsx, padrão) ou CSV + período — mês exibido com os filtros ou histórico completo; gerado por `transaction_export_utils.dart` e compartilhado via `share_plus`) |
| RF013 | Resumos diários via IA — conteúdo educacional financeiro diário via agente | **Pendente** |
| RF014 | Busca por período/item | Implementado |
| RF015 | Categorização automática via IA | **Pendente** |
| RF016 | Agente IA via WhatsApp | **Pendente** (aba IA Coach é placeholder) |
| RF017/RF018 | Notificações de vencimento e gastos | Parcial (RF018: alertas in-app — `LimitNotificationController` — e push FCM via Cloud Function `onTransactionWritten` a partir de 50% do limite por categoria/mês, um alerta a cada aumento do gasto com o % exato usado e o que falta; RF017: notificação de vencimento ainda pendente) |
| RF019 | Indicadores financeiros (Selic, IPCA) | **Pendente** |
| RF020 | Síntese de dados no perfil | Implementado (`profile_page.dart` + `profile_synthesis_utils.dart`: card com saldo, receitas/despesas, toggle mês/ano, ícone de visibilidade) |
| RF021 | Configurar limite de gastos sugerido pela IA | **Pendente** (CRUD manual está no RF008; RF021 depende de RF015) |
| RF022 | Vinculação de WhatsApp | Parcial (telefone obrigatório no signup; sem validação de formato real nem integração Twilio) |
| RF023–RF028 | Agente WhatsApp (texto, voz, imagem, relatórios, educação financeira, CRUD via chat) | **Pendente** — dependem do backend Node.js |

---

## Regras de Negócio — Status

| RN | Descrição | Status |
|---|---|---|
| RN001 | Autenticação obrigatória | Implementado |
| RN002 | E-mail e telefone únicos | Parcial (email pelo Firebase Auth; telefone pela Cloud Function `isPhoneAvailable`, no servidor) |
| RN003 | Senha mínima 8 chars + letras e números | Implementado |
| RN004 | Título, valor, categoria e data obrigatórios; descrição e `dataVencimento` opcionais (apenas despesas) | Parcial (`dataVencimento` não está no modelo ainda; demais campos validados em `add_transaction_page.dart`) |
| RN005 | Proibir valores negativos/zerados | Implementado (validação em `add_transaction_page.dart`) |
| RN006 | Exclusão definitiva de conta | Implementado |
| RN007 | Notificação 1 dia antes e no dia do vencimento | **Pendente** |
| RN008 | Apenas 1 resumo diário por dia | **Pendente** |
| RN009 | Saldo = Receitas − Despesas | Implementado (tempo real via `StreamBuilder` em `financial_header.dart` e `profile_page.dart`; persistido em `users/{uid}.balance` pela Cloud Function `onTransactionBalanceSync` para o agente) |
| RN010 | Limite = (valor gasto × 100) / valor limite | Implementado (`percent = gastoAtual / limitemax` em `limites_screen.dart`) |
| RN011 | Saldo inicial inserido no cadastro | Implementado |

---

## Requisitos Não Funcionais — Status

| RNF | Categoria | Descrição | Status |
|---|---|---|---|
| RNF001 | Usabilidade | Interface intuitiva, responsiva e de fácil navegação | Implementado |
| RNF002 | Acessibilidade | Boas práticas de acessibilidade (contraste, leitura por voz, tamanho de fonte) | **Pendente** — sem `Semantics` |
| RNF003 | Segurança | Senhas criptografadas; dados protegidos conforme LGPD | Parcial (Firebase Auth criptografa senhas; Vertex AI com retenção zero pendente de implementação) |
| RNF004 | Compatibilidade | Android e iOS | Parcial (Android testado; iOS não validado em device real) |
| RNF005 | Escalabilidade | Arquitetura que suporte crescimento de usuários | Parcial (Firestore escala; unicidade de telefone consultada no servidor com índice automático de campo) |
| RNF006 | Confiabilidade | Integridade dos dados em caso de falha de conexão | Parcial (Firestore com cache offline; sem tratamento explícito de retry) |
| RNF007 | Manutenibilidade | Código modular e documentado | Implementado (estrutura por features, interfaces e convenções no CLAUDE.md) |

---

## Débitos Técnicos Conhecidos

1. **Testes parciais** — `limite_model_test.dart`, `transaction_model_test.dart`, `profile_synthesis_utils_test.dart`, `transaction_repository_contract_test.dart`, `limit_alert_rules_test.dart` (regra ≥ 50% + aumento, centavos, textos), `limit_notification_controller_test.dart` (alerta por aumento de gasto, sem repetir com o mesmo gasto, volta a alertar após exclusão, descarte do estado antigo 50/80/100, filtros de categoria/mês/tipo, `markAsRead`, `clearNotifications` sem redisparar, restauração do estado via `SharedPreferences.setMockInitialValues`) e 8 testes de widget para `TransactionTile` (swipe executa a ação ao passar de 70px: esquerda = editar, direita = excluir; soltar antes não faz nada; `onTap`), `spending_period_utils_test.dart` (semana de domingo, semanas do mês — 4, 5 e 6 semanas, virada de ano —, totais, barra em dois tons, placeholders, despesas futuras ignoradas, comparação até o mesmo dia com dia 31, rótulo da comparação, topo redondo do eixo e formato dos rótulos) , `transaction_filter_utils_test.dart` (tipo + categoria combinados, "Outros" sem duplicar, troca de tipo, busca) e `spending_bars_chart_test.dart` (balão abre/fecha ao tocar, terceira linha da semana que cruza o mês, placeholder sem balão, tocar fora, segurar e arrastar, novas barras fecham, eixo redondo com o valor do meio). O `SpendingSummaryCard` em si não tem teste de widget (usa `google_fonts`). Suíte inteira verde (`flutter test`). Sem testes para `PushNotificationService` (singleton preso ao Firebase). Sem testes de widget para páginas com Firebase (repositórios instanciados internamente).
2. **Notificações in-app persistidas só localmente** — `LimitNotificationController` salva em `SharedPreferences`; o histórico não sincroniza entre dispositivos nem com `users/{uid}/limitAlerts` (usado pela Cloud Function). Solução futura: ler o histórico do Firestore.
3. **Acessibilidade ausente** — sem `Semantics` (RNF002).
4. **Repositories instanciados nos widgets** — `_HomeContent`, `ProfilePage` etc. criam instâncias diretamente. Sem Riverpod/DI, aceitável no escopo do TCC.
5. ~~**Unicidade de telefone via collection scan**~~ — resolvido: a consulta `where(phone ==)` roda na Cloud Function `isPhoneAvailable` (Admin SDK) e usa o índice automático de campo único do Firestore; o app não consulta mais a coleção `users`.
6. **`dataVencimento` ausente em `TransactionModel`** — RF007 prevê data de vencimento em despesas; campo ainda não existe no modelo nem na UI. Ver roadmap no Plano de Sprints.
7. **Número WhatsApp do agente é o sandbox da Twilio** — centralizado em `AppConfig.whatsappAgentPhone` (`core/constants/app_config.dart`), usado pelo widget Android e pelo "Falar com o Poupaí". Trocar para o número de produção antes do lançamento.
8. **Toque na push notification não navega** — `main.dart` chama `PushNotificationService.instance.initialize()` sem `onTap`, e a rota enviada pelas Cloud Functions (`/notifications`) não existe em `AppRoutes`. Tocar no push só abre o app.
9. **Exclusão de conta não apaga `limitAlerts`** — `AuthRepository.deleteAccount()` apaga `transacoes` e `limites`, mas não a subcoleção `users/{uid}/limitAlerts` criada pela Cloud Function. Subcoleções não são apagadas junto com o documento pai no Firestore → dados órfãos (RN006/LGPD).
10. **`onWhatsappRegistration` não exportada** — definida em `functions/src/index.ts` mas fora do `export`; não é publicada.

---

## Plano de Sprints

Detalhado em [`docs/superpowers/specs/2026-04-27-plano-sprints-finalizacao.md`](docs/superpowers/specs/2026-04-27-plano-sprints-finalizacao.md).

- **Junho de 2026** — apresentação **intermediária** (qualificação). MVP funcional com os RFs de maior prioridade.
- **Dezembro de 2026** — apresentação **final** com projeto completo e integração com agente WhatsApp.

### Roadmap de `dataVencimento` (despesas com vencimento)

**Até junho:**
- Adicionar campo `dataVencimento` (opcional) em `TransactionModel` e na UI de criação de despesa.
- Seção "Contas a Pagar" — lista de despesas com vencimento futuro ordenadas por data, com toggle **Pendente / Paga**.
- Chip "Vence em breve" no `FinancialHeader` — quantas contas vencem nos próximos 7 dias. Habilita RF017/RN007.

**Até dezembro:**
- **Projeção de saldo futuro** — `saldo atual − despesas Pendentes com vencimento nos próximos X dias`. Exibido no dashboard a 7 e 30 dias.
- Integração com agente WhatsApp (RF026) — agente responde projeções de saldo usando a mesma lógica.

---

## Tecnologias

### Em uso

| Pacote / Serviço | Uso |
|---|---|
| Flutter + Dart | Framework mobile |
| Firebase Auth | Autenticação (email, Google, Apple) |
| Cloud Firestore | Banco de dados em tempo real |
| Firebase Cloud Messaging | Push notifications de alertas de limite |
| Cloud Functions for Firebase | Backend serverless (TypeScript, Node 22) em `functions/` — alertas de limite |
| Twilio (sandbox) | Integração WhatsApp — número de produção pendente |

### Planejadas (não integradas)

| Tecnologia | Uso planejado |
|---|---|
| Node.js + PostgreSQL | Backend para o agente WhatsApp |
| Gemini API | IA para coach, categorização e resumos |
| Twilio (produção) | Integração WhatsApp com número real |
| Heroku | Hospedagem do backend Node.js |
| Vertex AI | Comunicação com Gemini com retenção zero de dados (LGPD) |

<!-- code-review-graph MCP tools -->
## MCP Tools: code-review-graph

**IMPORTANT: This project has a knowledge graph. ALWAYS use the
code-review-graph MCP tools BEFORE using Grep/Glob/Read to explore
the codebase.** The graph is faster, cheaper (fewer tokens), and gives
you structural context (callers, dependents, test coverage) that file
scanning cannot.

### When to use graph tools FIRST

- **Exploring code**: `semantic_search_nodes` or `query_graph` instead of Grep
- **Understanding impact**: `get_impact_radius` instead of manually tracing imports
- **Code review**: `detect_changes` + `get_review_context` instead of reading entire files
- **Finding relationships**: `query_graph` with callers_of/callees_of/imports_of/tests_for
- **Architecture questions**: `get_architecture_overview` + `list_communities`

Fall back to Grep/Glob/Read **only** when the graph doesn't cover what you need.

### Key Tools

| Tool | Use when |
|------|----------|
| `detect_changes` | Reviewing code changes — gives risk-scored analysis |
| `get_review_context` | Need source snippets for review — token-efficient |
| `get_impact_radius` | Understanding blast radius of a change |
| `get_affected_flows` | Finding which execution paths are impacted |
| `query_graph` | Tracing callers, callees, imports, tests, dependencies |
| `semantic_search_nodes` | Finding functions/classes by name or keyword |
| `get_architecture_overview` | Understanding high-level codebase structure |
| `refactor_tool` | Planning renames, finding dead code |

### Workflow

1. The graph auto-updates on file changes (via hooks).
2. Use `detect_changes` for code review.
3. Use `get_affected_flows` to understand impact.
4. Use `query_graph` pattern="tests_for" to check coverage.
