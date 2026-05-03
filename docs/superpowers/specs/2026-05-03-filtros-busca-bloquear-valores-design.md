# Design: Filtros de Busca, Campo Título e Migração para Coleção Única

**Data:** 2026-05-03  
**Branch:** Feature/FiltroBuscaBloquearValores  
**RFs cobertos:** RF010, RF014  
**RNs cobertos:** RN005

---

## Contexto

A tela de extratos possui filtros por tipo/categoria implementados, mas o seletor de mês é hardcoded e não filtra nada, e o botão de busca é um no-op. O formulário de nova transação bloqueia valores zerados via SnackBar mas sem validação inline no formulário. Além disso, o banco de dados usa duas subcoleções separadas (`receitas` e `despesas`), o que complica queries e a futura integração com IA.

---

## Escopo

1. **Migrar estrutura Firestore** para coleção única `transacoes`
2. **Adicionar campo `titulo`** ao modelo de transação
3. **Finalizar filtros de busca** na tela de extratos
4. **Bloquear valores negativos/zerados** com validação inline
5. **Atualizar `TransactionTile`** para exibir título

---

## 1. Modelo de Dados

### TransactionModel

Adicionar campo `titulo` obrigatório:

```dart
final String titulo; // obrigatório, identificador curto da transação
```

`toMap()` inclui `'titulo': titulo`.  
`fromMap()` lê `map['titulo'] as String? ?? ''` como fallback para documentos legados durante a migração.

### Estrutura Firestore

**Antes:**
```
users/{uid}/receitas/{docId}   → { value, date, category, description, type }
users/{uid}/despesas/{docId}   → { value, date, category, description, type }
```

**Depois:**
```
users/{uid}/transacoes/{docId} → { titulo, value, date, category, description, type }
```

O campo `type` já era serializado como `'income'` ou `'expense'` — sem alteração semântica.

---

## 2. Repositório

### TransactionRepository

Substituir as duas `CollectionReference` por uma única:

```dart
CollectionReference get _transacoesRef =>
    _firestore.collection('users').doc(_userId).collection('transacoes');
```

`getCombinedTransactions()` deixa de usar o `StreamController` com dupla subscription e passa a um único `.snapshots()`:

```dart
Stream<List<TransactionModel>> getCombinedTransactions() {
  return _transacoesRef
      .orderBy('date', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList());
}
```

`addTransaction()` sempre escreve em `_transacoesRef`.

### ITransactionRepository

Nenhuma alteração de assinatura necessária — a interface já reflete o contrato atual.

---

## 3. Formulário de Nova Transação (AddTransactionPage)

### Campo Título

- Inserido entre o campo de valor e o campo de data
- Obrigatório: `validator` retorna erro se vazio
- Label: `TÍTULO`, hint: `Ex: Aluguel, Mercado, Salário...`
- Usa `AppInputField` com `prefixIcon: Icons.title`

### Validação de Valor

Mover a verificação de valor ≤ 0 do bloco imperativo pós-`validate()` para o `validator:` do `TextFormField`:

```dart
validator: (value) {
  final parsed = double.tryParse(
    (value ?? '').replaceAll('.', '').replaceAll(',', '.'));
  if (parsed == null || parsed <= 0) return 'Informe um valor maior que zero';
  return null;
},
```

O SnackBar de erro de valor é removido; o erro aparece inline abaixo do campo.

---

## 4. TransactionTile

Exibir: **ícone da categoria + título + valor** — mesmo layout atual, mas `transaction.titulo` no lugar de `transaction.description` no texto principal.

A descrição não é exibida no tile (só existe no formulário de cadastro).

---

## 5. Tela de Extratos (TransactionsPage)

### 5.1 Seletor de Mês Dinâmico

- Gerado a partir dos meses distintos presentes nas transações carregadas pelo stream
- Ordenado do mais recente para o mais antigo
- O mês mais recente é selecionado por padrão
- Ao mudar de mês, a lista e os cards de resumo refletem apenas as transações daquele mês
- Estado: `DateTime? _selectedMonth` (ano + mês, dia ignorado)

### 5.2 Busca por Título

- Ao tocar na lupa, uma `TextField` de busca substitui o título da AppBar inline
- Filtragem client-side: `transactions.where((t) => t.titulo.toLowerCase().contains(_searchQuery))` 
- Ícone de fechar (×) limpa a busca e restaura a AppBar original
- Estado: `bool _isSearching`, `String _searchQuery`

### 5.3 Filtros de Categoria (Multi-seleção)

- Pills "Todos", "Receitas", "Despesas" e categorias individuais
- Estado: `Set<String> _activeFilters` (vazio = "Todos")
- "Todos" limpa o set e mostra tudo
- "Receitas" e "Despesas" são filtros de tipo — mutuamente exclusivos entre si, mas podem coexistir com categorias selecionadas
- Categorias individuais são multi-selecionáveis
- **Lógica de filtragem:** se o set contém um tipo + categorias, exibe transações do tipo ativo COM aquelas categorias; se contém apenas categorias (sem tipo), exibe transações dessas categorias independente do tipo

Exemplos:
- `{}` → todos
- `{'Receitas'}` → apenas receitas
- `{'Alimentação', 'Transporte'}` → despesas de alimentação OU transporte
- `{'Despesas', 'Alimentação'}` → apenas despesas de alimentação

Filtragem aplicada em cascata: **mês → busca por título → tipo/categoria**

### Ordem de filtros aplicados

```
stream → filtro de mês → filtro de busca por título → filtro de tipo/categoria
```

---

## 6. Migração de Dados

A migração é feita uma única vez durante o desenvolvimento via script Dart temporário — **não há nenhuma lógica de migração no app**.

O script:
1. Lê todos os documentos de `users/{uid}/receitas` e `users/{uid}/despesas`
2. Escreve cada documento em `users/{uid}/transacoes` com o campo `type` correto e `titulo: description` como fallback inicial (já que documentos antigos não têm título)
3. Opcionalmente deleta as coleções antigas após confirmação

O script não é commitado ao repositório.

---

## Arquivos Modificados

| Arquivo | Mudança |
|---|---|
| `features/transactions/models/transaction_model.dart` | Adicionar campo `titulo` |
| `features/transactions/repositories/transaction_repository.dart` | Coleção única, stream simplificado |
| `features/transactions/pages/add_transaction_page.dart` | Campo título, validação inline de valor |
| `features/transactions/pages/transactions_page.dart` | Mês dinâmico, busca, multi-seleção categoria |
| `core/widgets/transaction_tile.dart` | Exibir `titulo` |

---

## Débitos Técnicos Resolvidos

- RN005 (valores negativos/zerados): validação inline no formulário
- Débito #7 (seletor de mês hardcoded): substituído por seletor dinâmico

## Novos Débitos

- Documentos legados sem campo `titulo` terão string vazia após migração (aceito)
