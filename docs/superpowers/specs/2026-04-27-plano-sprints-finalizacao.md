# Plano de Sprints — Finalização do Poupai (TCC)

**Deadline:** 9 de junho de 2026  
**Período:** 28 de abril – 8 de junho de 2026 (6 semanas)  
**Repositório Flutter:** `poupai-app`  
**Backend Node.js:** repositório separado, em andamento

> **Última atualização:** 2026-05-21 (RF020 entregue; Sprint 4 em andamento)

---

## Legenda

| Símbolo | Significado |
|---------|-------------|
| ✅ | Implementado e no código |
| ⚠️ | Parcialmente implementado |
| ❌ | Pendente |
| 🔄 | Em andamento (sprint atual) |

---

## Critérios de alocação

- Features simples e independentes primeiro (reduz risco de bloqueio inicial)
- Features com dependência do backend Node.js (IA) alocadas no Sprint 4, dando tempo ao backend de amadurecer
- Sprint 6 reservado exclusivamente para estabilização e entrega — sem features novas
- IA Coach (aba no app) fora do escopo: funcionalidade entregue pelo chat no WhatsApp via backend

---

## Sprint 1 — Correções de base e Auth ✅ CONCLUÍDO
**28 abr – 4 mai**

- [x] **RF004** — Recuperação de senha: tela + chamada Firebase (`sendPasswordResetEmail`) — `ForgotPasswordPage` + `ForgotPasswordController`
- [x] **RN005** — Bloquear valores negativos e zerados no formulário de transação — validação em `add_transaction_page.dart`
- [x] **RN011** — Campo de saldo inicial no cadastro — step extra no onboarding (7 passos email / 3 passos Google)
- [x] **RF010/RF014** — Filtros e busca na tela de transações — seletor de mês dinâmico, busca por título, filtros multi-seleção em `transactions_page.dart`

---

## Sprint 2 — Dashboard gráfico e Perfil ✅ CONCLUÍDO
**5 mai – 11 mai**

- [x] **RF011** — Gráfico de barras receitas vs despesas (`FinancialBarChart` com filtros por período) — entregue via `feature/dashboard`
- [x] **RF020** ✅ — Síntese de dados no perfil: card com saldo acumulado, receitas/despesas, toggle mês/ano, ícone de visibilidade — `profile_page.dart` + `profile_synthesis_utils.dart` (14 testes unitários)
- [x] **RN009** ✅ — Saldo em tempo real: `StreamBuilder` em `getCombinedTransactions()` recalcula automaticamente ao adicionar/remover transação — `_HomeContent` (dashboard) e `profile_page.dart`

---

## Sprint 3 — Limites de gastos por categoria ⚠️ PARCIALMENTE CONCLUÍDO
**12 mai – 18 mai**

- [x] **RF008/RF009/RF021** — Tela de limites: CRUD completo, barra de progresso por categoria, gráfico donut, clonagem do mês anterior, navegação por mês — `LimitesScreen` + `LimitesRepository`
- [x] **RN010** — Cálculo em tempo real: `percent = gastoAtual / limitemax` exibido como barra de progresso e % no gráfico donut
- [x] Alerta visual quando limite está acima de 80% ou ultrapassado — implementado via cores na barra de progresso
- [ ] **RF005/RN006** ❌ — Exclusão definitiva de conta: tela no perfil, confirmação, limpeza no Firestore + Firebase Auth — **pendente**

---

## Sprint 4 — Integração IA e Exportação 🔄 EM ANDAMENTO
**19 mai – 25 mai**

- [ ] **RF015** 🔄 — Categorização automática via IA: ao adicionar transação, sugerir categoria com base na descrição (chamada ao backend Node.js)
- [ ] **RF013** 🔄 — Resumos diários via IA: card no dashboard com resumo gerado pelo Gemini via backend
- [ ] **RN008** 🔄 — Controle no Firestore para garantir apenas 1 resumo por dia
- [ ] **RF012** 🔄 — Exportação XLSX/CSV: botão no perfil ou na tela de transações para exportar histórico do período

> **Dependência:** RF013 e RF015 exigem endpoints prontos no backend Node.js. Se o backend atrasar, priorizar RF012 (sem dependência externa) e negociar prazo das features de IA.

---

## Sprint 5 — Notificações e Indicadores financeiros ❌ PRÓXIMO
**26 mai – 1 jun**

- [ ] **RF017/RF018** — Notificações push via Firebase Cloud Messaging: gastos acima do limite de categoria e vencimentos
- [ ] **RN007** — Notificação 1 dia antes e no dia do vencimento
- [ ] **RF019** — Indicadores financeiros: consumir API pública do Banco Central (Selic, IPCA) e exibir no dashboard ou perfil

> Notificações exigem setup do FCM no projeto Firebase — possível atrito de configuração. Sprint 6 serve de buffer caso algo travar aqui.

---

## Sprint 6 — Polish, débitos técnicos e entrega ❌ PRÓXIMO
**2 jun – 8 jun**

- [ ] **RF005/RN006** — Exclusão definitiva de conta (arrastou do Sprint 3)
- [ ] **RF022** — Finalizar vinculação de WhatsApp: validação de formato real do número + integração Twilio (hoje só armazena o número)
- [ ] Débitos técnicos: resolver `BuildContext` async gaps em `profile_page.dart:211` e `:218`
- [ ] Débitos técnicos: unificar `AuthInputField` com `AppInputField`
- [ ] Testes manuais do fluxo completo (golden path + edge cases de cada feature)
- [ ] Atualizar CLAUDE.md e README com estado final do projeto
- [ ] **Sem features novas** — sprint exclusivo para estabilização e entrega

---

## Visão Geral — O que falta (em 21/05/2026)

### Features pendentes por prioridade

| Item | Sprint original | Situação | Risco |
|------|----------------|----------|-------|
| RF012 Exportação XLSX/CSV | 4 | ❌ Não iniciado | Baixo (sem dependência externa) |
| RF013 Resumos diários via IA | 4 | ❌ Não iniciado | **Alto** (depende backend Node.js) |
| RF015 Categorização automática via IA | 4 | ❌ Não iniciado | **Alto** (depende backend Node.js) |
| RF005/RN006 Exclusão de conta | 3 → 6 | ❌ Não iniciado | Médio |
| RF017/RF018 Notificações push | 5 | ❌ Não iniciado | Médio (setup FCM) |
| RN007 Notificação antecipada | 5 | ❌ Não iniciado | Médio |
| RF019 Indicadores financeiros | 5 | ❌ Não iniciado | Baixo (API pública) |
| RF022 WhatsApp (validação real) | 6 | ⚠️ Parcial | Baixo |

### Itens concluídos

| Item | Sprint entregue |
|------|----------------|
| RF001/RF002 Cadastro e login email/senha | Pré-planejamento |
| RF003 Login via Google | Pré-planejamento |
| RF004 Recuperação de senha | Sprint 1 |
| RF006/RF007 Inserção de receitas e despesas | Pré-planejamento |
| RF008/RF009/RF021 Limites por categoria | Sprint 3 |
| RF010 Filtros de transações | Sprint 1 |
| RF011 Dashboard gráfico (barras) | feature/dashboard |
| RF014 Busca por período/item | Sprint 1 |
| RF020 Síntese de dados no perfil | Sprint 2 (entregue 21/05) |
| RN009 Saldo em tempo real | Sprint 2 (entregue 21/05) |
| RN001 Autenticação obrigatória | Pré-planejamento |
| RN002 Unicidade e-mail/telefone | Sprint 1 |
| RN003 Senha mínima segura | Pré-planejamento |
| RN005 Bloquear valores inválidos | Sprint 1 |
| RN010 Cálculo de limite | Sprint 3 |
| RN011 Saldo inicial no cadastro | Sprint 1 |

---

## Alerta de prazo

- **Hoje:** 21/05/2026 — 2ª semana do Sprint 4
- **Deadline:** 09/06/2026 — **19 dias restantes**
- **Sprints restantes:** Sprint 4 (4 dias), Sprint 5 (7 dias), Sprint 6 (7 dias)
- **RF020 e RN009 entregues** — Sprint 2 agora 100% concluído
- **Maior risco:** RF013 e RF015 dependem de backend Node.js pronto — se não estiver, essas features devem ser descartadas ou substituídas por mock local antes do prazo
