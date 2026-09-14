# Cognix

Aplicativo Flutter de preparação para o ENEM. Permite estudar questões reais do ENEM com acompanhamento de desempenho, treinos configuráveis e watchlist de disciplinas.

## Pré-requisitos

- [Flutter SDK](https://docs.flutter.dev/get-started/install) **≥ 3.9.2**
- [Dart SDK](https://dart.dev/get-dart) (já incluído no Flutter)
- [Android Studio](https://developer.android.com/studio) ou [VS Code](https://code.visualstudio.com/) com a extensão Flutter
- Um emulador Android/iOS ou dispositivo físico conectado
- Conta no [Firebase](https://firebase.google.com/) com projeto configurado

## Configuração do Firebase

1. Acesse o [Firebase Console](https://console.firebase.google.com/) e crie um projeto.
2. Habilite **Authentication** → métodos **E-mail/Senha** e **Google**.
3. Baixe o arquivo de configuração e coloque na pasta correta:
   - Android → `android/app/google-services.json`
   - iOS → `ios/Runner/GoogleService-Info.plist`
4. O `lib/firebase_options.dart` já está configurado para o projeto original. Para usar um projeto próprio, rode:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

## Instalação

```bash
# 1. Clone o repositório
git clone https://github.com/Asafe-Escobar/cognix-app.git
cd cognix-app

# 2. Instale as dependências
flutter pub get

# 3. Verifique se o ambiente está configurado corretamente
flutter doctor
```

## Rodando o app

```bash
# Listar dispositivos disponíveis
flutter devices

# Rodar no dispositivo/emulador padrão
flutter run

# Rodar em um dispositivo específico
flutter run -d <device-id>

# Rodar apontando para a API própria (necessário para o contador de tokens)
flutter run --dart-define=API_BASE_URL=https://sua-api.exemplo.com

# Build de release para Android
flutter build apk --release --dart-define=API_BASE_URL=https://sua-api.exemplo.com
```

## Estrutura do projeto

```
lib/
├── main.dart                              # Inicialização do app e Firebase
├── routes.dart                            # Definição das rotas nomeadas
├── models/
│   └── enem_question.dart                 # Modelo das questões do ENEM
├── services/
│   ├── enem_service.dart                  # Consumo da API pública do ENEM
│   ├── avatar_service.dart                # Persistência do avatar (SharedPreferences)
│   └── training_preferences_service.dart  # Preferências do treino (SharedPreferences)
├── pages/
│   ├── auth/                              # Login, cadastro e recuperação de senha
│   ├── home/                              # Dashboard principal com navegação por abas
│   ├── subjects/                          # Lista de matérias
│   ├── training/                          # Tela de treino com questões do ENEM
│   │   └── results/                       # Tela de resultados da sessão
│   └── profile/                           # Perfil do usuário
└── widgets/                               # Design system — componentes reutilizáveis
```

## API utilizada

O app consome a **[API pública do ENEM](https://api.enem.dev)** — gratuita, sem necessidade de cadastro ou chave de API.

```
GET https://api.enem.dev/v1/exams/2023/questions
```

Retorna as questões do ENEM 2023 com contexto, alternativas e disciplina.

## Funcionalidades

- Autenticação com e-mail/senha e Google via Firebase Auth
- Questões reais do ENEM carregadas via API com indicador de carregamento e tratamento de erros (sem conexão, limite de requisições)
- **Slider** para configurar a quantidade de questões por sessão (5, 10, 15 ou 20)
- **Switch** para ativar/desativar dicas durante o treino
- Preferências e histórico de disciplinas salvos localmente com **SharedPreferences**
- Avatar personalizável com persistência local
- Tela de resultados ao final de cada sessão de treino

## Dependências principais

| Pacote | Uso |
|---|---|
| `firebase_core` + `firebase_auth` | Autenticação |
| `google_sign_in` | Login com Google |
| `http` | Consumo da API do ENEM |
| `shared_preferences` | Armazenamento local |
| `google_fonts` | Tipografia (Manrope, Inter, Plus Jakarta Sans) |
| `random_avatar` | Avatares de perfil gerados dinamicamente |
