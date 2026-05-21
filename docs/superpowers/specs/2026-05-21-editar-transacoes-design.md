# Editar e Excluir Transações — Design Spec

**Data:** 2026-05-21
**Status:** Aprovado — pronto para implementação
**Branch:** `feature/EditarTransacoes`

---

## Objetivo

Permitir que o usuário edite e exclua transações existentes a partir da tela Extratos, sem navegar para outra tela de listagem.

---

## Interação na tela Extratos (`transactions_page.dart`)

### Swipe para revelar ações

Cada `TransactionTile` suporta swipe para a esquerda, revelando dois botões atrás do tile:

- **Editar** — fundo `Colors.blue` (`#448aff`), ícone `Icons.edit_outlined`, largura 72px
- **Excluir** — fundo `AppColors.negative`, ícone `Icons.delete_outline`, largura 72px

Implementação: `GestureDetector` + `AnimationController` + `Stack`. O tile desliza sobre os botões fixos atrás. Ao soltar, o tile volta à posição original (não há swipe completo para dismiss). Sem pacote externo.

**Limites de arraste:**
- Máximo: `-144px` (largura dos dois botões)
- Ao soltar: se arrastou mais de `-72px` (metade) → snapa para `-144px` (botões visíveis); se menos → snapa de volta para `0`
- Tocar em qualquer lugar fora dos botões enquanto aberto → fecha (snapa para `0`)

### Peek animation (first-time hint)

Na primeira abertura da tela Extratos, o primeiro tile executa uma animação automática:
1. Desliza `-50px` em `400ms` (curva `easeOut`)
2. Aguarda `600ms`
3. Volta para `0` em `300ms` (curva `easeIn`)

Flag `extratos_swipe_hint_shown` salva em `SharedPreferences` após a animação. Nunca repete.

### Excluir

Toque no botão Excluir → `AlertDialog`:

```
Título: "Excluir transação"
Corpo:  "Tem certeza? Esta ação não pode ser desfeita."
Ações:  [Cancelar]  [Excluir]   ← Excluir em AppColors.negative
```

Confirmado → `transactionRepository.deleteTransaction(tx.id)` → tile desaparece via stream.

### Editar

Toque no botão Editar → `Navigator.push` para `AddTransactionPage(transaction: tx)`.

---

## Formulário unificado (`add_transaction_page.dart`)

### Parâmetro opcional

```dart
class AddTransactionPage extends StatefulWidget {
  final TransactionModel? transaction;
  const AddTransactionPage({super.key, this.transaction});
}
```

### Comportamento por modo

| | Criar (transaction == null) | Editar (transaction != null) |
|---|---|---|
| Título AppBar | `"Nova Transação"` | `"Editar Transação"` |
| Valores iniciais | padrões | pré-carregados da transação |
| Toggle tipo | habilitado | **desabilitado** (cor esmaecida, `ignorePointer: true`) |
| Botão salvar | `"Salvar Transação"` | `"Salvar Alterações"` |
| Ação salvar | `addTransaction(tx)` | `updateTransaction(tx.id, tx)` |

### Pré-carregamento no `initState`

```dart
if (widget.transaction != null) {
  final tx = widget.transaction!;
  _type = tx.type;
  _valueController.text = tx.value.toStringAsFixed(2).replaceAll('.', ','); // ex: "180,00"
  _titleController.text = tx.titulo;
  _descriptionController.text = tx.description;
  _selectedDate = tx.date;
  _dateController.text = '${tx.date.day}/${tx.date.month}/${tx.date.year}';
  _selectedCategory = tx.category;
}
```

### Seletor de categoria — grid 4 colunas

Substitui o `GridView` atual (3 colunas, `childAspectRatio: 1`) em **ambos os modos**:

```dart
GridView.builder(
  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 4,
    mainAxisSpacing: 8,
    crossAxisSpacing: 8,
    childAspectRatio: 0.85,
  ),
  ...
)
```

Ícone reduzido para `22px`, texto para `9px`. Redução de altura aproximada: 35%.

---

## Repository (`transaction_repository.dart`)

### Novos métodos

```dart
Future<void> updateTransaction(String id, TransactionModel transaction) async {
  if (_userId.isEmpty) throw Exception('Usuário não autenticado');
  await _transacoesRef.doc(id).update(transaction.toMap());
}

Future<void> deleteTransaction(String id) async {
  if (_userId.isEmpty) throw Exception('Usuário não autenticado');
  await _transacoesRef.doc(id).delete();
}
```

### Interface (`i_transaction_repository.dart`)

Adicionar as assinaturas:

```dart
Future<void> updateTransaction(String id, TransactionModel transaction);
Future<void> deleteTransaction(String id);
```

---

## `TransactionTile`

Passa a aceitar callbacks opcionais:

```dart
class TransactionTile extends StatefulWidget {
  final TransactionModel transaction;
  final bool isCompact;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.isCompact = false,
    this.onEdit,
    this.onDelete,
  });
}
```

- Se `onEdit == null && onDelete == null`: swipe desabilitado (comportamento atual — usado no dashboard `RecentTransactionsSection`)
- Se callbacks fornecidos: swipe habilitado

O estado do swipe (`AnimationController`, `_dragOffset`) fica em `_TransactionTileState`.

---

## `TransactionsPage`

Responsável por:
1. Checar `SharedPreferences` e disparar peek animation no primeiro tile
2. Fornecer callbacks `onEdit` e `onDelete` para cada `TransactionTile`
3. Chamar `deleteTransaction` com confirmação
4. Navegar para `AddTransactionPage(transaction: tx)` no edit

```dart
TransactionTile(
  transaction: tx,
  onEdit: () => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => AddTransactionPage(transaction: tx)),
  ),
  onDelete: () => _confirmDelete(context, tx),
)
```

---

## Fora do escopo

- Reordenação de transações
- Edição em lote
- Histórico de alterações
- Edição direto do dashboard (RecentTransactionsSection mantém tiles sem swipe)
- Alteração do tipo (receita ↔ despesa) durante edição
