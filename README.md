# Poupaí

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=flat&logo=Flutter&logoColor=white)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-%23039BE5.svg?style=flat&logo=Firebase&logoColor=white)](https://firebase.google.com/)

O **Poupaí** é um aplicativo mobile de gestão financeira pessoal com integração de IA, desenvolvido como Trabalho de Conclusão de Curso (TCC) no Centro Universitário Hermínio Ometto (FHO).

## 🚀 Funcionalidades

- **Gestão de Transações:** Cadastro de receitas e despesas com categorização.
- **Dashboard Inteligente:** Gráficos intuitivos para visualização de gastos vs. ganhos.
- **Autenticação:** Suporte a Login por E-mail, Google e Apple.
- **IA Coach (Em desenvolvimento):** Insights personalizados sobre sua saúde financeira utilizando a Gemini API.

## 🛠️ Tecnologias Utilizadas

- **Frontend:** Flutter
- **Backend:** Firebase (Authentication, Cloud Firestore)
- **IA:** Google Gemini API
- **Gráficos:** fl_chart

## 📂 Estrutura do Projeto

O projeto segue uma arquitetura baseada em funcionalidades (`features`) e um núcleo compartilhado (`core`), visando escalabilidade e manutenção.

- `lib/core/`: Componentes transversais, utilitários, temas e navegação.
- `lib/features/`: Módulos específicos da aplicação (Auth, Dashboard, Transactions, Profile).
- `lib/shared/`: Modelos e componentes reutilizáveis entre features.

## 🏁 Como Começar

1. **Pré-requisitos:** Ter o Flutter SDK instalado na versão 3.27 ou superior.
2. **Instalação:**
   ```bash
   flutter pub get
   ```
3. **Execução:**
   ```bash
   flutter run
   ```

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.

---
Desenvolvido por Eric e equipe Poupaí.
