# Transaction Detail Modal — Design Spec

**Data:** 2026-05-27
**Branch:** feature/EditarTransacoes
**Status:** Aprovado

---

## Objetivo

Ao tocar em qualquer `TransactionTile` na tela de Extratos, exibir um bottom sheet com os detalhes completos da transação de forma visualmente organizada. O toque só é ativado quando o tile está em posição neutra (sem swipe aberto).

---

## Arquitetura

O modal é implementado como uma função `_showTransactionDetail(BuildContext, TransactionModel)` chamada dentro de `TransactionsPage`. Não é um widget separado — usa `showModalBottomSheet` do Flutter diretamente.

`TransactionTile` recebe um novo callback `onTap` opcional (análogo ao `onEdit`/`onDelete` já existentes). Quando `_offsetX.abs() <= 0.5` e `onTap != null`, o `GestureDetector` já existente chama `onTap` em vez de `_close`.

---

## Componentes

### TransactionTile — mudança mínima

- Adicionar parâmetro `VoidCallback? onTap` ao construtor.
- No `GestureDetector.onTap` existente:
  - **Antes:** `onTap: _offsetX.abs() > 0.5 ? _close : null`
  - **Depois:** `onTap: _offsetX.abs() > 0.5 ? _close : onTap`
- Sem outras mudanças na lógica de swipe.

### TransactionsPage — wiring

Passar `onTap: () => _showTransactionDetail(context, transaction)` em cada `TransactionTile`.

### Bottom Sheet — estrutura visual

```
╔══════════════════════════════╗
║  [drag handle]               ║  ← colored background (expense: #FF6B6B 18% / income: #4CAF82 18%)
║  [icon 46px]  Título         ║
║               R$ 245,00      ║  ← valor colorido (neg/pos), 17px bold
╠══════════════════════════════╣
║  [Data      ] [Categoria   ] ║  ← info-grid: 2 cards lado a lado
║  [Descrição (card full-width)]║
║  [ Fechar ]  [✎ Editar     ] ║  ← botões: flex 1 outline + flex 2 colored
╚══════════════════════════════╝
```

**Header (fundo colorido):**
- `borderRadius: 20px 20px 0 0`
- Fundo: `color.withValues(alpha: 0.18)` — vermelho para despesa, verde para receita
- Drag handle: `color.withValues(alpha: 0.4)`, 32×3px, centralizado
- Ícone: `AppCategories.allCategories[transaction.category]`, container 46×46px, `borderRadius: 13`, fundo `color.withValues(alpha: 0.25)`
- Título: 13px, bold, branco, `overflow: TextOverflow.ellipsis`
- Valor: 17px, bold, colorido (`AppColors.positive` / `AppColors.negative`), prefixo `+ ` ou `- `

**Body (fundo #1e1e1e):**
- Info-grid: `GridView` 2 colunas ou `Row` com dois cards (`#252525`, `borderRadius: 10`)
  - Card 1 — **Data:** `DateFormat('dd MMM. yyyy', 'pt_BR').format(transaction.date)`
  - Card 2 — **Categoria:** `transaction.category`
- Descrição: card full-width; se `transaction.description.isNotEmpty`, exibe o texto em `#aaa`; caso contrário exibe `"Sem descrição"` em `Colors.white24` (dark) / `Colors.black26` (light)
- Botões:
  - **Fechar** (flex 1): outline border `#333`, texto `#aaa`
  - **Editar** (flex 2): fundo colorido, texto preto, ícone `Icons.edit_outlined`

**Comportamento do botão Editar:**
- Fecha o modal (`Navigator.pop`) e abre `AddTransactionPage` com a transação passada (modo edição já existente).

---

## Fluxo

1. Usuário toca no tile (sem swipe aberto) → `onTap` chamado
2. `_showTransactionDetail` abre `showModalBottomSheet` com `isScrollControlled: false`, `backgroundColor: Colors.transparent`, `shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20)))`
3. Botão **Fechar** → `Navigator.pop(context)`
4. Botão **Editar** → `Navigator.pop(context)` + navega para `AddTransactionPage(transaction: transaction)`

---

## Fora do escopo

- Modal não aparece no Dashboard (tiles sem `onTap`).
- Sem animação de entrada customizada além do padrão do `showModalBottomSheet`.
- Sem ação de exclusão dentro do modal (exclusão permanece no swipe do tile).
