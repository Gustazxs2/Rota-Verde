# 🌱 Rota Verde — Aplicativo Mobile

Aplicativo mobile do projeto Rota Verde, desenvolvido em Flutter e Dart, com foco na mobilidade urbana de pedestres e ciclistas.

O aplicativo se comunica com uma API REST desenvolvida em Django REST Framework e utiliza dados geográficos do OpenStreetMap.

## 📱 Identificação do aplicativo

| Propriedade | Valor |
|---|---|
| Nome | Rota Verde |
| Pacote Flutter | rota_verde |
| Application ID | br.com.rotaverde.app |
| Namespace Android | br.com.rotaverde.app |
| Versão inicial | 1.0.0+1 |
| Flutter utilizado nos testes | 3.50.0 |
| Dart utilizado nos testes | 3.14.0 |

## 🚀 Funcionalidades

- Cadastro e autenticação de usuários.
- Autenticação JWT.
- Persistência segura da sessão.
- Renovação automática de tokens.
- Consulta e gerenciamento do perfil.
- Mapa interativo com OpenStreetMap.
- Localização atual por GPS.
- Busca e sugestões de destinos.
- Cálculo de rotas para ciclistas e pedestres.
- Histórico de destinos recentes.
- Registro de ocorrências urbanas.
- Visualização de relatos no mapa.
- Gerenciamento dos próprios relatos.

## 🛠️ Tecnologias

- Flutter
- Dart
- flutter_map
- latlong2
- Geolocator
- HTTP
- Flutter Secure Storage
- Shared Preferences
- OpenStreetMap

## 📂 Estrutura

```text
frontend/
├── android/
│   ├── app/
│   │   ├── src/
│   │   └── build.gradle.kts
│   ├── gradle/
│   └── key.properties
├── assets/
│   └── images/
│       └── rota_verde_icon.png
├── lib/
│   ├── main.dart
│   └── services/
│       └── api_service.dart
├── test/
│   └── widget_test.dart
├── pubspec.yaml
└── pubspec.lock
```

## ⚙️ Configuração do ambiente

### Pré-requisitos

- Flutter SDK compatível com o projeto.
- Dart SDK 3.14.0 ou superior, respeitando as restrições do pubspec.yaml.
- Android SDK.
- Java e ferramentas do Android.
- Dispositivo Android ou emulador.

### Instalar dependências

Na pasta frontend:

```bash
flutter pub get
```

### Verificar o ambiente

```bash
flutter doctor
```

### Executar o aplicativo

```bash
flutter run
```

## 🔗 Integração com o backend

O aplicativo utiliza a API REST hospedada no Render.

Endereço:

```text
https://rota-verde-9gk6.onrender.com
```

A comunicação com o backend é centralizada principalmente em:

```text
lib/services/api_service.dart
```

Para utilizar outro ambiente, ajuste o endereço-base da API conforme a configuração desejada.

## 🧪 Testes e validação

Executar análise estática:

```bash
flutter analyze
```

Executar testes automatizados:

```bash
flutter test
```

## 📦 Gerar APK Release

Para gerar uma versão de distribuição:

```bash
flutter build apk --release
```

O arquivo será gerado em:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## 🔐 Assinatura Android

O aplicativo utiliza uma chave privada de assinatura Android.

As credenciais são configuradas localmente em:

```text
android/key.properties
```

O arquivo utiliza as seguintes propriedades:

```properties
storePassword=
keyPassword=
keyAlias=rota-verde
storeFile=/caminho/seguro/rota-verde-release.jks
```

A chave `.jks` deve ser armazenada em local seguro, fora do repositório.

**IMPORTANTE:**

- Nunca envie arquivos `.jks` ao GitHub.
- Nunca publique senhas ou credenciais.
- Não gere uma nova chave para atualizar uma versão já distribuída.
- Preserve o certificado original para garantir a continuidade das atualizações.

Para validar a assinatura de um APK, utilize:

```bash
apksigner verify --verbose --print-certs app-release.apk
```

## 🌎 Projeto

O Rota Verde é um projeto acadêmico desenvolvido por estudantes de Ciência da Computação, com área inicial de aplicação em Belém, Pará.

Para conhecer a arquitetura, o backend, o banco de dados e os algoritmos de roteamento, consulte o README principal na raiz do repositório.
