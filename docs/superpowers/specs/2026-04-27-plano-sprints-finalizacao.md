# Plano de Sprints — Finalização do Poupai (TCC)

**Deadline:** 9 de junho de 2026  
**Período:** 28 de abril – 8 de junho de 2026 (6 semanas)  
**Repositório Flutter:** `poupai-app`  
**Backend Node.js:** repositório separado, em andamento

---

## Critérios de alocação

- Features simples e independentes primeiro (reduz risco de bloqueio inicial)
- Features com dependência do backend Node.js (IA) alocadas no Sprint 4, dando tempo ao backend de amadurecer
- Sprint 6 reservado exclusivamente para estabilização e entrega — sem features novas
- IA Coach (aba no app) fora do escopo: funcionalidade entregue pelo chat no WhatsApp via backend

---

## Sprint 1 — Correções de base e Auth
**28 abr – 4 mai**

- [ ] **RF004** — Recuperação de senha: tela + chamada Firebase (`sendPasswordResetEmail`)
- [ ] **RN005** — Bloquear valores negativos e zerados no formulário de transação
- [ ] **RN011** — Campo de saldo inicial no cadastro (step extra no signup ou validação no primeiro acesso ao dashboard)
- [ ] **RF010/RF014** — Finalizar filtros e busca na tela de transações (já parcialmente implementados)

---

## Sprint 2 — Dashboard gráfico e Perfil
**5 mai – 11 mai**

- [ ] **RF011** — Gráfico donut por categoria de despesas usando `fl_chart` (gráfico de barras receitas vs despesas já entregue via `feature/dashboard`)
- [ ] **RF020** — Síntese de dados no perfil: totais históricos de receitas, despesas e saldo acumulado
- [ ] **RN009** — Saldo em tempo real: garantir que o saldo do header recalcula ao adicionar/remover transação

---

## Sprint 3 — Limites de gastos por categoria
**12 mai – 18 mai**

- [ ] **RF008/RF009/RF021** — Tela para criar e gerenciar limites por categoria (ex: R$100 para Assinatura/Streaming)
- [ ] **RN010** — Cálculo em tempo real: `(valor gasto × 100) / valor limite`, exibido como barra de progresso por categoria
- [ ] Alerta visual quando o limite está acima de 80% ou ultrapassado
- [ ] **RF005/RN006** — Exclusão definitiva de conta: tela no perfil, confirmação, limpeza no Firestore + Firebase Auth

---

## Sprint 4 — Integração IA e Exportação
**19 mai – 25 mai**

- [ ] **RF015** — Categorização automática via IA: ao adicionar transação, sugerir categoria com base na descrição (chamada ao backend Node.js)
- [ ] **RF013** — Resumos diários via IA: card no dashboard com resumo gerado pelo Gemini via backend
- [ ] **RN008** — Controle no Firestore para garantir apenas 1 resumo por dia
- [ ] **RF012** — Exportação XLSX/CSV: botão no perfil ou na tela de transações para exportar histórico do período

> **Dependência:** RF013 e RF015 exigem endpoints prontos no backend Node.js. Se o backend atrasar, priorizar RF012 (sem dependência externa) e negociar prazo das features de IA.

---

## Sprint 5 — Notificações e Indicadores financeiros
**26 mai – 1 jun**

- [ ] **RF017/RF018** — Notificações push via Firebase Cloud Messaging: gastos acima do limite de categoria e vencimentos
- [ ] **RN007** — Notificação 1 dia antes e no dia do vencimento
- [ ] **RF019** — Indicadores financeiros: consumir API pública do Banco Central (Selic, IPCA) e exibir no dashboard ou perfil

> Notificações exigem setup do FCM no projeto Firebase — possível atrito de configuração. Sprint 6 serve de buffer caso algo travar aqui.

---

## Sprint 6 — Polish, débitos técnicos e entrega
**2 jun – 8 jun**

- [ ] **RF022** — Finalizar vinculação de WhatsApp: validação do número cadastrado no signup
- [x] Gráfico de barras receita vs despesa por mês — entregue via `feature/dashboard`
- [ ] Débitos técnicos: resolver `BuildContext` async gaps em `profile_page.dart:211` e `:218`
- [ ] Débitos técnicos: unificar `AuthInputField` com `AppInputField`
- [ ] Testes manuais do fluxo completo (golden path + edge cases de cada feature)
- [ ] Atualizar CLAUDE.md e README com estado final do projeto
- [ ] **Sem features novas** — sprint exclusivo para estabilização e entrega

---

## Resumo de RFs e RNs cobertos

| Item | Sprint |
|------|--------|
| RF004 Recuperação de senha | 1 |
| RF005 Exclusão de conta | 3 |
| RF008/RF009/RF021 Limites por categoria | 3 |
| RF010 Filtros de transações | 1 |
| RF011 Dashboard gráfico (barras) | ✅ feature/dashboard |
| RF011 Dashboard gráfico (donut) | 2 |
| RF012 Exportação XLSX/CSV | 4 |
| RF013 Resumos diários via IA | 4 |
| RF014 Busca por período/item | 1 |
| RF015 Categorização automática via IA | 4 |
| RF017/RF018 Notificações | 5 |
| RF019 Indicadores financeiros | 5 |
| RF020 Síntese de dados no perfil | 2 |
| RF022 Vinculação de WhatsApp | 6 |
| RN005 Bloquear valores inválidos | 1 |
| RN006 Exclusão definitiva | 3 |
| RN007 Notificação antecipada | 5 |
| RN008 1 resumo por dia | 4 |
| RN009 Saldo em tempo real | 2 |
| RN010 Cálculo de limite | 3 |
| RN011 Saldo inicial no cadastro | 1 |
