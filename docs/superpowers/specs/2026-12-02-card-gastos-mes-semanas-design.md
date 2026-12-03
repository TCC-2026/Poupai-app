# Card de gastos — aba Mês, semana de domingo e valor ao tocar na barra (design)

**Data:** 02/12/2026
**Arquivo afetado:** `lib/features/dashboard/widgets/spending_summary_card.dart` (usado só em `recent_transactions_section.dart`)
**Tamanho:** mudança pequena (um widget + funções puras com testes)

## Intenção

O `SpendingSummaryCard` da dashboard (RF011) hoje tem as abas "Semana" (Seg→Dom) e "Semanas" (últimas 4 semanas soltas, que podem cruzar meses). O usuário quer:

1. Que a semana siga o calendário: **começa no domingo** (Dom, Seg, …, Sáb).
2. Trocar "Semanas" por **"Mês"**: as semanas de um mês, com **setinhas ‹ ›** para navegar entre meses.
3. **Tocar/segurar numa barra mostra o valor** dela.

## Objetivos

- Semana de domingo a sábado em todo o card.
- Aba "Mês": uma barra por semana do mês, rótulos **"Sem 1", "Sem 2", …**.
- Navegação ‹ › nas duas abas (Semana e Mês).
- Balão com o valor ao tocar/segurar uma barra.

## Não-objetivos

- Não mexer em Firebase, modelo de transação, Limites ou Extratos.
- Não migrar para `fl_chart`.
- Não persistir o período escolhido (ao reabrir o app, volta ao período atual).

## Anti-objetivos

- O número grande do topo **não pode divergir** do que Limites/Extratos mostram para o mesmo mês do calendário.
- Barras de tamanhos de período diferentes (semana "picada" de 2–3 dias) — rejeitado pelo usuário.

## Abordagens consideradas

- **A) Manter as barras feitas à mão + balão sobre a barra tocada** — **escolhida.** Preserva o visual atual (pílulas, placeholder tracejado) e é o que o usuário descreveu.
- B) Migrar para o `BarChart` do `fl_chart` (tooltip pronto) — descartada: obrigaria a recriar o estilo em pílula e o tracejado dentro do pacote, sem ganho que justifique.
- C) Sem balão; o número do topo troca pelo valor da barra tocada — descartada: menos óbvio que "aparece em cima da barra".

Sobre as semanas do mês:

- Cortar as semanas no limite do mês (Sem 5 = 29–31) — rejeitado pelo usuário ("fica muito picado").
- Cada semana pertence a um só mês (regra da maioria dos dias) — descartado: dias da borda do mês sumiriam das barras daquele mês.
- **Semanas completas Dom→Sáb; a semana da virada aparece nos dois meses, com a parte do outro mês apagada** — **escolhido.**

## Design decidido

### Semanas
- Semana = domingo a sábado.
- Mês: todas as semanas Dom→Sáb que contêm **ao menos um dia** do mês, em ordem → 4 a 6 barras. Ex.: março/2026 → Sem 1 01–07/03 … Sem 5 29/03–04/04; abril/2026 → Sem 1 29/03–04/04 (a mesma semana) … Sem 5 26/04–02/05.

### Barra em dois tons (aba Mês)
- Cada barra soma a semana **inteira** (altura).
- A parte da barra referente a dias **do mês exibido** fica na cor normal (`AppColors.primary`); a parte de dias de **outro mês** fica apagada (`AppColors.primary` com alpha baixo), empilhada acima.
- Assim a soma das partes em cor normal = total do topo.

### Número do topo e comparação
- **Semana:** total da semana exibida (até hoje, se for a atual). Comparação % com a semana anterior — até o mesmo dia da semana, se for a semana atual; inteira, se for passada.
- **Mês:** total do **mês do calendário** (dia 1 ao último dia; até hoje, se for o mês atual) — bate com Limites/Extratos. Comparação % com o mês anterior — até o mesmo dia do mês (limitado ao último dia do mês anterior), se for o mês atual; inteiro, se for passado.
- Cor da variação inalterada (vermelho subiu, verde caiu).

### Navegação
- Linha com ‹ rótulo › entre o cabeçalho e o valor, no padrão da tela de Limites (`Icons.chevron_left/right`).
- Rótulo: Semana → "29/11 – 05/12"; Mês → "MARÇO 2026".
- › desabilitada no período atual (não navega para o futuro). ‹ sem limite.
- Trocar de aba volta ao período atual. Título: "Gastos essa semana" / "Gastos esse mês" no período atual; "Gastos da semana" / "Gastos do mês" em períodos passados.

### Futuro
- Semana atual: dias futuros em placeholder tracejado (como hoje).
- Mês atual: semanas inteiramente no futuro em placeholder tracejado; a semana em andamento mostra o valor até agora.

### Balão
- Toque numa barra mostra o balão acima dela; novo toque na mesma barra (ou fora, ou troca de período/aba) fecha.
- Segurar e arrastar move o balão entre as barras; soltar mantém o balão na última barra.
- Conteúdo: Semana → "Ter, 01/12" + valor. Mês → "Semana 5 · 29/03–04/04" + valor da semana; se a semana cruza o mês, linha extra "R$ X em março".
- Nas barras das pontas o balão é deslocado para dentro, sem sair do card.
- Placeholders não abrem balão.

### Organização do código
- Lógica de datas e somas em funções puras em `lib/features/dashboard/utils/spending_period_utils.dart` (sem Flutter/Firebase), testadas em `test/features/dashboard/utils/spending_period_utils_test.dart` — mesmo padrão de `profile_synthesis_utils.dart`.
- Casos de teste obrigatórios: mês que começa no domingo (março/2026, 5 semanas), mês com 6 semanas (agosto/2026), semana que atravessa o ano (dez/2026 → jan/2027), fevereiro, comparação no mês atual com dia 31 vs. mês anterior de 30 dias.
- Widget de teste do card: toque mostra o balão; seta › desabilitada no período atual.

## Deixado ao implementador

- Alpha exato da parte apagada e estilo do balão (seguir `AppColors` e o tema claro/escuro).
- Nome exato das funções puras.

## Riscos

- Técnico baixo (um widget, sem dados gravados; reversível com `git revert`).
- Calendário: banca entre 6 e 12/12/2026 com congelamento uma semana antes — implementar em branch própria e só mesclar depois de testar no celular.
