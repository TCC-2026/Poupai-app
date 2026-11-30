# Poupaí

[![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=flat&logo=Flutter&logoColor=white)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-%23039BE5.svg?style=flat&logo=Firebase&logoColor=white)](https://firebase.google.com/)

O **Poupaí** é um aplicativo mobile de gestão financeira pessoal com integração de IA, desenvolvido como Trabalho de Conclusão de Curso (TCC) no Centro Universitário Hermínio Ometto (FHO).

## 🚀 Funcionalidades

- **Gestão de Transações:** Cadastro de receitas e despesas com categorização.
- **Dashboard Inteligente:** Gráficos intuitivos para visualização de gastos vs. ganhos.
- **Autenticação:** Suporte a Login por E-mail e Google.
- **Limites de Gastos:** Limites por categoria. A partir de 50% do limite, cada nova despesa na categoria gera um alerta com o % exato usado e quanto falta (no app e via push notification).
- **IA Coach (Em desenvolvimento):** Insights personalizados sobre sua saúde financeira utilizando a Gemini API.

## 🛠️ Tecnologias Utilizadas

- **Frontend:** Flutter
- **Backend:** Firebase (Authentication, Cloud Firestore, Cloud Messaging, Cloud Functions)
- **IA:** Google Gemini API
- **Gráficos:** fl_chart

## 📂 Estrutura do Projeto

O projeto segue uma arquitetura baseada em funcionalidades (`features`) e um núcleo compartilhado (`core`), visando escalabilidade e manutenção.

- `lib/core/`: Componentes transversais, utilitários, temas e navegação.
- `lib/features/`: Módulos específicos da aplicação (Auth, Dashboard, Transactions, Profile).
- `lib/shared/`: Modelos e componentes reutilizáveis entre features.
- `functions/`: Cloud Functions do Firebase (TypeScript) — envio de push notifications de alertas de limite.

## 🏁 Como Começar

### Pré-requisitos

- **Flutter SDK 3.35 ou superior** (o projeto exige Dart `^3.9.0`).
- **Android Studio** com o Android SDK e o **Android SDK Command-line Tools** (SDK Manager → SDK Tools).
- **JDK 17 a 23.** O Android Studio recente vem com Java 25, que o Gradle do projeto não suporta. Se o build falhar com erro de incompatibilidade Java/Gradle, instale um JDK 17 (ex.: `winget install Microsoft.OpenJDK.17`) e aponte o Flutter para ele:
  ```bash
  flutter config --jdk-dir="C:\Program Files\Microsoft\jdk-17.x.x-hotspot"
  ```

Confira o ambiente com:
```bash
flutter doctor
flutter doctor --android-licenses
```

### Rodando o app

```bash
flutter pub get
flutter run
```

O `pubspec.lock` é versionado: o `flutter pub get` instala exatamente as mesmas versões de dependências para todo o time.

### Login com Google (Android)

Cada máquina gera seu próprio certificado de debug, e o Firebase precisa conhecê-lo para o login com Google funcionar.

1. Descubra o SHA-1 e o SHA-256 da sua máquina:
   ```bash
   cd android
   ./gradlew signingReport
   ```
   O `gradlew` só existe depois do primeiro `flutter run`/`flutter build`, e precisa da variável `JAVA_HOME` apontando para o JDK 17. Alternativa direta, usando o `keytool` da pasta `bin` do JDK:
   ```bash
   keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android
   ```
2. No [Firebase Console](https://console.firebase.google.com/), projeto **poupai-db** → ⚙️ Configurações do projeto → app Android `com.example.poupai` → **Adicionar impressão digital** (SHA-1 e SHA-256).
3. Baixe o `google-services.json` atualizado, substitua em `android/app/` e faça commit — assim o time recebe o novo SHA-1.
4. `flutter clean` e `flutter run`.

### Cloud Functions (opcional)

**Não é necessário para rodar o app.** Só precisa disto quem for alterar ou publicar as funções em `functions/`.

As dependências do Node (`functions/node_modules/`) e o JavaScript compilado (`functions/lib/`) **não são versionados** — são gerados localmente:

```bash
cd functions
npm install       # recria node_modules a partir do package-lock.json
npm run build     # compila src/ (TypeScript) para lib/
```

Para publicar (requer [Node.js 20](https://nodejs.org/), Firebase CLI e o projeto no plano Blaze):
```bash
npm install -g firebase-tools
firebase login
firebase deploy --only functions
```
O `firebase deploy` já roda o `npm run build` automaticamente (configurado no `firebase.json`).
