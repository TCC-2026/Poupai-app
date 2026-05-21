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
│   ├── navigation/app_routes.dart      # Roteamento centralizado — usar AppRoutes.<nome> nas navegações
│   ├── interfaces/
│   │   ├── i_auth_repository.dart      # Contrato para AuthRepository
│   │   └── i_transaction_repository.dart  # Contrato para TransactionRepository
│   ├── services/
│   │   ├── auth_service.dart
│   │   ├── home_widget_service.dart    # Atualiza widget Android (saldo) e configura número WhatsApp
│   │   └── theme_controller.dart       # ChangeNotifier + singleton `themeController` — importar daqui
│   ├── utils/currency_formatter.dart
│   └── widgets/                        # Componentes reutilizáveis globais
│       ├── app_button.dart
│       ├── app_input_field.dart
│       ├── app_card.dart
│       ├── app_back_button.dart
│       ├── transaction_tile.dart
│       └── theme_toggle_button.dart
├── features/
│   ├── auth/
│   │   ├── pages/
│   │   │   ├── login_page.dart
│   │   │   ├── signup_page.dart          # Onboarding multi-etapa: 7 passos (email) ou 3 passos (Google: telefone → saldo → sucesso)
│   │   │   ├── forgot_password_page.dart # Recuperação de senha — 2 estados: formulário e confirmação
│   │   │   └── initial_page.dart         # Landing page
│   │   ├── controllers/
│   │   │   ├── signup_controller.dart
│   │   │   └── forgot_password_controller.dart
│   │   └── repositories/auth_repository.dart
│   ├── dashboard/
│   │   ├── models/financial_entry.dart # Modelo de entrada para o gráfico (data, income, expense)
│   │   ├── pages/dashboard_page.dart   # Shell principal com 5 abas
│   │   └── widgets/
│   │       ├── financial_header.dart   # Header com saudação, saldo ocultável e indicadores do mês
│   │       ├── financial_bar_chart.dart # Gráfico de barras receitas vs despesas (fl_chart)
│   │       └── recent_transactions_section.dart  # Gráfico + últimas transações
│   ├── limits/
│   │   ├── models/limite_model.dart         # Modelo de limite (tipo, limitemax, periodo YYYY-MM)
│   │   ├── pages/limites_screen.dart        # Tela de limites: lista + gráfico donut, CRUD, clonagem de mês
│   │   └── repositories/limites_repository.dart  # Firestore CRUD + stream combinado limites+gastos
│   ├── transactions/
│   │   ├── models/transaction_model.dart   # Modelo de transação (com TransactionType enum, campo titulo obrigatório e dataVencimento opcional — apenas despesas)
│   │   ├── pages/
│   │   │   ├── add_transaction_page.dart
│   │   │   └── transactions_page.dart
│   │   └── repositories/transaction_repository.dart
│   └── profile/
│       ├── pages/profile_page.dart
│       └── utils/profile_synthesis_utils.dart  # Funções puras: filtrarPorPeriodo, calcSubtitulo, calcLabelSecao, pluralLancamento
└── shared/
    ├── widgets/user_avatar.dart
    └── repositories/                  # Pasta vazia
```

---

## Arquitetura

- **State management:** `ChangeNotifier` para tema global; `StatefulWidget` para estado local; `StreamBuilder` para dados em tempo real do Firestore.
- **Camadas:** Pages (UI) → Controllers (lógica de formulário) → Repositories (Firestore/Firebase) → Services (utilitários cross-cutting).
- **Interfaces:** `IAuthRepository` e `ITransactionRepository` em `core/interfaces/`. Repositories concretos implementam essas interfaces.
- **Banco de dados:** Cloud Firestore. Estrutura: `/users/{uid}/transacoes` (coleção única com campo `type: 'income' | 'expense'`).
- **Autenticação:** Firebase Auth — email/senha, Google Sign-In, Apple Sign-In.
- **Configuração Android:** Plugin Gradle `google-services` ativo; `android/app/google-services.json` está commitado no repositório (privado). Não remover — necessário para Google Sign-In e Firebase.
- **Roteamento:** Centralizado em `core/navigation/app_routes.dart`. Usar sempre `AppRoutes.<constante>` nas navegações nomeadas. Para telas fora do mapa de rotas (ex: `AddTransactionPage`), ainda se usa `MaterialPageRoute` diretamente.
- **themeController:** Singleton em `core/services/theme_controller.dart`. Nunca importar de `main.dart`.
- **Auth state no startup:** `main.dart` verifica `FirebaseAuth.instance.currentUser` após `Firebase.initializeApp()` e passa `initialRoute` para `MainApp`. Usuários já logados vão direto ao dashboard.
- **Fluxo de logout:** Navega para `AppRoutes.initial` (landing page), não para login. Limpa toda a pilha de navegação.
- **Fluxo de cadastro (email):** 7 passos — nome → email → telefone → senha → confirmar senha → saldo inicial → sucesso. Após sucesso, navega para `AppRoutes.dashboard` limpando a pilha.
- **Fluxo de cadastro (Google):** `SignupController.signUpWithGoogle()` autentica via Firebase, verifica `additionalUserInfo.isNewUser`. Se já tem conta, redireciona ao dashboard via flag `shouldNavigateToDashboard`. Se novo, pula para 3 passos: telefone → saldo inicial → sucesso.
- **Indicador de progresso no onboarding:** `SignupController` expõe `displayStep` e `displayTotalSteps` — adapta automaticamente o contador e os dots para 7 (email) ou 3 (Google).
- **Saldo inicial:** Capturado no último passo do onboarding. Salvo em `users/{uid}.initialBalance` e como transação de receita `"Saldo Inicial"` em `/receitas`. Duplicatas evitadas por busca prévia (fluxo Google).
- **Telefone no cadastro:** Obrigatório para todos os usuários (mínimo 10 dígitos numéricos). Necessário para integração futura com WhatsApp (RF016/RF022). Unicidade verificada por query Firestore antes de qualquer gravação.
- **Guard de double-submit:** Toda operação de escrita assíncrona deve usar um flag `_isSaving` local para desabilitar o botão enquanto o Firestore processa. Padrão já aplicado em `add_transaction_page.dart` e `signup_controller.dart`. Em modais com `StatefulBuilder`, o flag deve ser local à função (não campo da classe).
- **Dashboard — botão voltar do sistema:** Abre `AlertDialog` "Sair do app?"; confirmar chama `SystemNavigator.pop()`.
- **Limites por categoria:** Coleção `/users/{uid}/limites` com campos `tipo`, `limitemax`, `periodo` (formato `YYYY-MM`). `LimitesRepository._combineLatest` combina stream de limites e stream de transações para calcular gasto em memória, evitando índice Firestore composto. Stream cacheada no estado da tela — recriada apenas na mudança de mês.
- **Home Widget Android:** `CustomHomeWidget.kt` lê `balance_summary` e `whatsapp_phone` do `widgetData` (SharedPreferences do plugin `home_widget`). Número do WhatsApp configurado via `HomeWidgetService.setWhatsappPhone()` chamado no `main.dart` — trocar para número de produção antes do lançamento.
- **Recuperação de senha:** `ForgotPasswordPage` + `ForgotPasswordController`. Dois estados: formulário de e-mail e confirmação. Integra com `FirebaseAuth.sendPasswordResetEmail` via `AuthRepository`. Rota `AppRoutes.forgotPassword`.

---

## Convenções

- **Nomenclatura de arquivos:** `snake_case` com sufixo do tipo (`_page`, `_controller`, `_repository`, `_widget`). Todos os arquivos em inglês.
- **Cores:** Sempre usar `AppColors`. Nunca `Color(0xFF...)` inline.
- **Categorias:** Sempre usar `AppCategories` de `core/constants/app_categories.dart`. Nunca duplicar listas de categorias localmente.
- **Widgets reutilizáveis:** Usar `AppButton`, `AppInputField`, `AppCard` de `core/widgets/`. Não criar variantes ad-hoc.
- **Avatar de usuário:** Usar `UserAvatar` de `shared/widgets/user_avatar.dart`. Não criar `CircleAvatar` com lógica de iniciais inline.
- **Modelo de transação:** Usar **somente** `features/transactions/models/transaction_model.dart`.
- **Rotas:** Usar `AppRoutes.<constante>` em vez de strings literais (`'/dashboard'`, `'/login'`, etc.).

---

## Dependências Relevantes

| Pacote | Uso |
|---|---|
| `firebase_auth` | Autenticação |
| `cloud_firestore` | Banco de dados |
| `google_sign_in` | Login Google |
| `sign_in_with_apple` | Login Apple |
| `fl_chart` | Gráficos — `FinancialBarChart` (RF011) e gráfico donut de limites (RF008) |
| `home_widget` | Widget Android na tela inicial |
| `intl` | Formatação de moeda e datas |
| `google_fonts` | Tipografia |

---

## Requisitos Funcionais — Status

| RF | Descrição | Status |
|---|---|---|
| RF001/RF002 | Cadastro e login email/senha | Implementado |
| RF003 | Login via Google | Implementado |
| RF004 | Recuperação de senha | Implementado (`ForgotPasswordPage` + Firebase `sendPasswordResetEmail`) |
| RF005 | Exclusão de conta | **Pendente** |
| RF006/RF007 | Inserção de receitas e despesas | Implementado |
| RF008/RF009/RF021 | Limites de gastos por categoria | Implementado (`LimitesScreen`: CRUD de limites, barra de progresso, gráfico donut, clonagem de mês anterior, navegação por mês) |
| RF010 | Lista de lançamentos com filtros | Implementado |
| RF011 | Dashboard gráfico | Implementado (`FinancialBarChart` com filtros por período) |
| RF012 | Exportação XLSX/CSV | **Pendente** |
| RF013 | Resumos diários via IA — geração de notícias, curiosidades ou conteúdo educacional financeiro via agente | **Pendente** |
| RF014 | Busca por período/item | Implementado |
| RF015 | Categorização automática via IA | **Pendente** |
| RF016 | Agente IA via WhatsApp | **Pendente** (aba IA Coach é placeholder) |
| RF017/RF018 | Notificações de vencimento e gastos | **Pendente** |
| RF019 | Indicadores financeiros (Selic, IPCA) | **Pendente** |
| RF020 | Síntese de dados no perfil | Implementado (`profile_page.dart` + `profile_synthesis_utils.dart`: card com saldo, receitas/despesas, toggle mês/ano, ícone de visibilidade) |
| RF022 | Vinculação de WhatsApp | Parcial (telefone obrigatório no signup; sem validação de formato real nem integração Twilio) |
| RF023 | Agente recebe mensagens de texto e identifica intenções | **Pendente** |
| RF024 | Agente processa mensagens de voz, transcreve e extrai dados | **Pendente** |
| RF025 | Agente lê comprovantes/notas fiscais via imagem e extrai valores | **Pendente** |
| RF026 | Usuário solicita resumos de gastos e projeções via chat | **Pendente** |
| RF027 | Assistente atua como educador financeiro via WhatsApp | **Pendente** |
| RF028 | Agente cadastra, edita e exclui receitas/despesas via WhatsApp | **Pendente** |

## Regras de Negócio — Status

| RN | Descrição | Status |
|---|---|---|
| RN001 | Autenticação obrigatória | Implementado |
| RN002 | E-mail e telefone únicos | Parcial (email pelo Firebase Auth; telefone por query Firestore antes de salvar — sem índice dedicado) |
| RN003 | Senha mínima 8 chars + letras e números | Implementado |
| RN004 | Valor, categoria e data obrigatórios; descrição e dataVencimento são opcionais (apenas despesas) | Parcial (dataVencimento não está no modelo ainda) |
| RN005 | Proibir valores negativos/zerados | Implementado (validação em `add_transaction_page.dart`) |
| RN006 | Exclusão definitiva de conta | **Pendente** |
| RN007 | Notificação 1 dia antes e no dia do vencimento | **Pendente** |
| RN008 | Apenas 1 resumo diário por dia | **Pendente** |
| RN009 | Saldo = Receitas − Despesas | Implementado (calculado em tempo real via `StreamBuilder` em `profile_page.dart` e `financial_header.dart`) |
| RN010 | Limite = (valor gasto × 100) / valor limite | Implementado (`percent = gastoAtual / limitemax` em `limites_screen.dart`; exibido como barra de progresso e % no gráfico) |
| RN011 | Saldo inicial inserido no cadastro | Implementado |

---

## Débitos Técnicos Conhecidos

1. **Testes parciais** — apenas `limite_model_test.dart` (serialização) e `transaction_model_test.dart`. Sem testes de widget ou integração.
2. **Sem `Semantics`** — acessibilidade não implementada (RNF002).
3. **`BuildContext` async gaps** em `profile_page.dart:211` e `:218` — avisos do linter pré-existentes.
4. **Repositories instanciados nos widgets** — `_HomeContent`, `ProfilePage` etc. criam instâncias diretamente. Sem Riverpod/DI, isso é aceitável no escopo do TCC.
5. **Seletor de mês em `transactions_page.dart`** hardcoded com lista estática — não reflete meses reais das transações.
6. **Unicidade de telefone via collection scan** — a query `where('phone', isEqualTo: phone)` percorre todos os documentos de `users`. Para escala, criar subcoleção `/phones/{numero}` com `{uid}` como valor (lookup O(1)). Aceitável no escopo do TCC.
7. **Número WhatsApp do widget hardcoded em `main.dart`** — `HomeWidgetService.setWhatsappPhone('14155238886')` usa sandbox Twilio. Trocar para número de produção antes do lançamento.

---

## Plano de Sprints

Detalhado em [`docs/superpowers/specs/2026-04-27-plano-sprints-finalizacao.md`](docs/superpowers/specs/2026-04-27-plano-sprints-finalizacao.md).

- **Junho de 2026** — apresentação **intermediária** (qualificação). MVP funcional com os RFs de maior prioridade.
- **Dezembro de 2026** — apresentação **final** com projeto completo, dados reais e integração com agente WhatsApp.

### Roadmap de `dataVencimento` (despesas com vencimento)

**Até junho:**
- Adicionar campo `dataVencimento` (opcional) em `TransactionModel` e na UI de criação de despesa.
- Seção "Contas a Pagar" — lista de despesas com vencimento futuro ordenadas por data, com toggle **Pendente / Paga**.
- Chip "Vence em breve" no `FinancialHeader` exibindo quantas contas vencem nos próximos 7 dias. Clicar filtra a lista.
- Habilita RF017/RN007 (notificação de vencimento).

**Até dezembro:**
- **Projeção de saldo futuro** — `saldo atual − soma das despesas Pendentes com vencimento nos próximos X dias`. Exibido no dashboard como saldo projetado a 7 e 30 dias, com gráfico de linha do tempo.
- Integração com agente WhatsApp (RF026) — agente responde "quanto vou ter no fim do mês?" usando a mesma lógica de projeção.

---

## Tecnologias Planejadas (ainda não integradas)

- **Node.js + PostgreSQL** — backend para o agente WhatsApp
- **Gemini API** — IA para coach, categorização e resumos
- **Twilio** — integração WhatsApp
- **Heroku** — hospedagem do backend Node.js
- **Vertex AI** — plataforma para comunicação com Gemini com retenção zero de dados (relevante para conformidade com LGPD)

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
