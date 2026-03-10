# Funcionalidade: Autenticação (Auth)

Esta pasta contém toda a lógica de Cadastro, Login e Recuperação de Senha do **Poupaí**. A estrutura foi simplificada para facilitar o desenvolvimento do seu primeiro projeto Flutter, mantendo a organização para o TCC.

## Estrutura de Pastas

1.  **`controllers/`**: Faz a ponte entre a tela e os dados. Gerencia o "estado" (ex: se está carregando o login ou se deu erro).
2.  **`models/`**: Define como os dados do usuário são organizados (ex: Nome, E-mail, ID).
3.  **`pages/`**: Contém as telas completas (Login, Cadastro).
4.  **`repositories/`**: Contém o código que fala com o Firebase (Login com e-mail/senha, Login Google).
5.  **`widgets/`**: Componentes pequenos e reutilizáveis exclusivos do Auth (ex: campos de texto, botões de login social).

## Fluxo de Dados (Exemplo de Login)

1.  O usuário digita os dados na **Page** (`login_page.dart`).
2.  A **Page** chama uma função no **Controller** (`auth_controller.dart`).
3.  O **Controller** avisa a tela para mostrar um ícone de "carregando" e chama o **Repository** (`auth_repository.dart`).
4.  O **Repository** se comunica com o Firebase e retorna o resultado.
5.  O **Controller** recebe o resultado, transforma em um **Model** (`user_model.dart`) se necessário, e avisa a **Page** se o login deu certo ou errado.
