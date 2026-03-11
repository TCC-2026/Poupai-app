# Estrutura do Projeto

Este projeto utiliza uma arquitetura **Feature-First** (baseada em funcionalidades), organizada para garantir escalabilidade, facilidade de testes e uma separação clara de responsabilidades.

## Organização de Pastas (Diretório `lib/`)

### 1. `app/`
Contém as configurações globais que inicializam e "vestem" o aplicativo.
- **Exemplos**: `app.dart` (MaterialApp), `app_routes.dart` (Navegação), `app_theme.dart` (Cores e estilos globais).

### 2. `core/`
Onde fica o código "puro" e utilitário que não conhece as regras de negócio do Poupaí. É o que você poderia copiar para outro projeto sem precisar mudar quase nada.
- **Exemplos**: Formatadores de moeda, validadores de campos, constantes de cores e clientes de API (Firebase/Gemini).

### 3. `features/`
A parte principal do app. Cada pasta aqui dentro representa uma funcionalidade completa do sistema.
- **Exemplo (`auth/`)**: Cadastro, Login e Recuperação de Senha.
- **Estrutura interna das features**: Seguimos um padrão simplificado de **Controller -> Repository -> Model -> Page -> Widget**.

### 4. `shared/`
Contém o que é compartilhado entre várias funcionalidades, mas que possui "cheiro" de negócio.
- **Exemplos**: O modelo de dados `TransactionModel` (usado tanto no Dashboard quanto no extrato) e o widget `TransactionCard`.