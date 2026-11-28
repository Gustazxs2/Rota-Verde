# 🌱 Rota Verde
Trabalho desenvolvido por Estudantes de Cîencia da computação
- Gustavo Brioso
- Arthur Vieira
- David Moraes

Trabalho supervisionado pelo professor:
- Wilson Cosmos

**Mobilidade urbana mais acessível, consciente e segura para ciclistas e pedestres.**

O **Rota Verde** é uma aplicação de mobilidade urbana desenvolvida para auxiliar pedestres e ciclistas a encontrarem caminhos mais adequados para seus deslocamentos.

O sistema utiliza dados geográficos do OpenStreetMap, técnicas de geoprocessamento e algoritmos de roteamento para calcular trajetos considerando características da infraestrutura urbana e restrições de circulação.

O projeto tem como área inicial de desenvolvimento e testes a cidade de **Belém, Pará, Brasil**.

---

## 📌 Objetivos

- Calcular rotas para ciclistas e pedestres.
- Considerar características da infraestrutura urbana.
- Identificar ciclovias, calçadas, travessias e recursos de acessibilidade.
- Considerar restrições e sentidos de circulação.
- Disponibilizar informações sobre ocorrências urbanas.
- Incentivar formas de deslocamento mais sustentáveis.

---

## 🚀 Funcionalidades

### Aplicativo mobile

- [x] Cadastro de usuários.
- [x] Login com autenticação JWT.
- [x] Persistência da sessão do usuário.
- [x] Renovação automática do token de acesso.
- [x] Consulta e visualização do perfil.
- [x] Mapa interativo.
- [x] Identificação da localização atual por GPS.
- [x] Busca de destinos e sugestões de localização.
- [x] Cálculo de rotas para ciclistas e pedestres.
- [x] Histórico de destinos recentes.
- [x] Cadastro de relatos de ocorrências urbanas.
- [x] Visualização de relatos no mapa.
- [x] Histórico de relatos do usuário.
- [x] Exclusão dos próprios relatos.

### Backend

- [x] API REST desenvolvida com Django REST Framework.
- [x] Autenticação baseada em JWT.
- [x] Gerenciamento de usuários.
- [x] Cadastro, consulta e exclusão de relatos.
- [x] Consulta de relatos para exibição no mapa.
- [x] Cálculo de rotas com pgRouting.
- [x] Perfis de deslocamento para ciclistas e pedestres.
- [x] Processamento de dados geográficos.
- [x] Gerenciamento de infraestrutura urbana.
- [x] Integração com serviços de busca de destinos.

### Em evolução

- [ ] Aprimoramento dos critérios de segurança das rotas.
- [ ] Ampliação das informações de acessibilidade.
- [ ] Expansão da cobertura geográfica.
- [ ] Melhorias na apresentação de alternativas de trajetos.
- [ ] Aprimoramento das informações sobre iluminação pública.

---

## 🏗️ Arquitetura do projeto

O Rota Verde possui dois componentes principais: um backend responsável pela lógica de negócio e processamento geográfico e um aplicativo mobile responsável pela interação com os usuários.

```text
Rota-Verde/
│
├── backend/
│   ├── config/
│   ├── infraestrutura/
│   ├── relatos/
│   ├── rotas/
│   ├── usuarios/
│   ├── manage.py
│   ├── requirements.txt
│   └── ...
│
├── frontend/
│   ├── android/
│   ├── assets/
│   │   └── images/
│   ├── lib/
│   │   ├── main.dart
│   │   └── services/
│   │       └── api_service.dart
│   ├── test/
│   ├── pubspec.yaml
│   └── pubspec.lock
│
├── .env.example
├── .gitignore
├── Dockerfile
└── README.md
```

### Responsabilidades do backend

| Aplicação | Responsabilidade |
|---|---|
| `config` | Configurações gerais do Django e rotas principais. |
| `rotas` | Cálculo de caminhos e lógica de roteamento. |
| `infraestrutura` | Gerenciamento dos elementos de infraestrutura urbana. |
| `usuarios` | Cadastro, autenticação e gerenciamento de usuários. |
| `relatos` | Registro, consulta e exclusão de ocorrências urbanas. |

### Responsabilidades do frontend

| Arquivo | Responsabilidade |
|---|---|
| `main.dart` | Interface principal, telas e funcionalidades do aplicativo. |
| `services/api_service.dart` | Comunicação com a API, autenticação e operações do sistema. |
| `assets/images/` | Recursos visuais e identidade do aplicativo. |

---

## 🛠️ Tecnologias utilizadas

### Backend

| Tecnologia | Utilização |
|---|---|
| Python | Linguagem de programação |
| Django | Framework web |
| Django REST Framework | Desenvolvimento da API REST |
| Django REST Framework Simple JWT | Autenticação JWT |
| PostgreSQL | Banco de dados relacional |
| PostGIS | Armazenamento e processamento geográfico |
| pgRouting | Algoritmos de roteamento |
| GeoDjango | Recursos geoespaciais |
| PyOsmium | Processamento de dados OpenStreetMap |
| Gunicorn | Servidor WSGI |
| WhiteNoise | Gerenciamento de arquivos estáticos |

### Frontend

| Tecnologia | Utilização |
|---|---|
| Flutter | Desenvolvimento do aplicativo mobile |
| Dart | Linguagem de programação |
| flutter_map | Exibição de mapas |
| latlong2 | Manipulação de coordenadas geográficas |
| Geolocator | Localização por GPS |
| HTTP | Comunicação com a API |
| Flutter Secure Storage | Armazenamento seguro dos tokens |
| Shared Preferences | Persistência de dados locais |
| OpenStreetMap | Dados cartográficos |

### Infraestrutura e serviços

- Git e GitHub: versionamento do projeto.
- Render: hospedagem do backend.
- Supabase: banco de dados PostgreSQL na nuvem.
- OpenStreetMap: fonte de dados geográficos.
- Google Places: suporte à busca e sugestões de destinos, integrado pelo backend.

---

## 🗺️ Banco de dados e geoprocessamento

O projeto utiliza PostgreSQL com as extensões PostGIS e pgRouting.

O banco de dados organiza informações em dois schemas principais.

### Schema `public`

Armazena informações relacionadas às entidades da aplicação.

| Tabela | Descrição |
|---|---|
| `infraestrutura_ciclovia` | Ciclovias e ciclofaixas. |
| `infraestrutura_calcada` | Calçadas. |
| `infraestrutura_travessia` | Travessias. |
| `infraestrutura_recursoacessibilidade` | Recursos de acessibilidade. |
| `rotas_pontoiluminacao` | Pontos de iluminação pública. |

### Schema `roteamento`

Armazena a estrutura geográfica utilizada pelo mecanismo de cálculo de rotas.

| Tabela | Descrição |
|---|---|
| `osm_nodes` | Nós provenientes do OpenStreetMap. |
| `osm_ways` | Vias e suas respectivas tags. |
| `osm_relations` | Relações do OpenStreetMap. |
| `rv_ways` | Arestas da rede de roteamento. |
| `rv_ways_vertices_pgr` | Vértices utilizados pelo pgRouting. |
| `rv_pointsofinterest` | Pontos de interesse. |

O sistema utiliza geometrias com referência espacial SRID 4326 para representar coordenadas geográficas.

---

## 🧠 Algoritmo de cálculo de rotas

O mecanismo de roteamento utiliza o algoritmo **Dijkstra**, disponibilizado pelo pgRouting.

A rede viária é representada como um grafo composto por vértices e arestas.

O sistema não considera apenas a menor distância: os custos são ponderados de acordo com características das vias e o perfil de deslocamento selecionado.

### Perfil ciclista 🚴

Entre os critérios considerados estão:

- Tipo de via.
- Presença de ciclovias e ciclofaixas.
- Tipo de superfície.
- Condições de circulação.
- Permissões específicas para bicicletas.
- Sentido de circulação.
- Informações de `oneway` e `oneway:bicycle`.

### Perfil pedestre 🚶

Entre os critérios considerados estão:

- Tipo de via.
- Presença de calçadas.
- Tipo de superfície.
- Condições de circulação.
- Permissões específicas para pedestres.
- Sentido de circulação.

### Etapas do cálculo

1. Recebimento das coordenadas de origem e destino.
2. Identificação dos vértices mais próximos na rede viária.
3. Construção dinâmica dos custos das arestas.
4. Aplicação das restrições de circulação.
5. Execução do algoritmo Dijkstra.
6. Organização dos segmentos encontrados.
7. Construção da geometria da rota.
8. Retorno do resultado em formato GeoJSON.

**Importante:** os critérios de ponderação representam preferências definidas pelo algoritmo. Eles não constituem garantia absoluta de segurança ou acessibilidade dos trajetos.

---

## 🔌 API REST

O backend disponibiliza endpoints para comunicação com o aplicativo mobile.

### Endereço da API

```text
https://rota-verde-9gk6.onrender.com
```

### Autenticação e usuários

| Método | Endpoint | Descrição |
|---|---|---|
| POST | `/api/usuarios/cadastro/` | Cadastro de usuário. |
| POST | `/api/usuarios/login/` | Autenticação. |
| POST | `/api/usuarios/token/refresh/` | Renovação do token. |
| GET | `/api/usuarios/me/` | Consulta do usuário autenticado. |

### Relatos

| Método | Endpoint | Descrição |
|---|---|---|
| GET | `/api/relatos/` | Listagem de relatos do usuário. |
| POST | `/api/relatos/` | Cadastro de ocorrência. |
| DELETE | `/api/relatos/{id}/` | Exclusão de relato autorizado. |
| GET | `/api/relatos/mapa/` | Consulta de relatos para exibição no mapa. |

### Rotas e destinos

| Método | Endpoint | Descrição |
|---|---|---|
| POST | `/api/rotas/calcular/` | Cálculo de rota. |
| POST | `/api/rotas/buscar-destino/` | Busca de coordenadas de um destino. |
| POST | `/api/rotas/sugestoes-destino/` | Sugestões de destinos. |

### Infraestrutura urbana

| Recurso | Endpoint |
|---|---|
| Ciclovias | `/api/ciclovias/` |
| Calçadas | `/api/calcadas/` |
| Travessias | `/api/travessias/` |
| Recursos de acessibilidade | `/api/recursos-acessibilidade/` |

### Exemplo de requisição para cálculo de rota

```json
{
  "origem_latitude": -1.4732767,
  "origem_longitude": -48.4533129,
  "destino_latitude": -1.4727514,
  "destino_longitude": -48.455965,
  "perfil": "ciclista"
}
```

O campo `perfil` aceita:

- `ciclista`
- `pedestre`

A resposta utiliza o formato GeoJSON, contendo a geometria do trajeto e propriedades relacionadas ao cálculo.

---

## 🔐 Autenticação e segurança

A autenticação utiliza JSON Web Tokens (JWT).

O aplicativo:

1. Envia as credenciais para o backend.
2. Recebe os tokens de acesso e renovação.
3. Armazena os tokens utilizando Flutter Secure Storage.
4. Envia o token de acesso nas requisições autenticadas.
5. Tenta renovar automaticamente o token quando recebe uma resposta HTTP 401.
6. Remove os tokens ao encerrar a sessão.

As operações de gerenciamento de relatos respeitam a autenticação e as permissões definidas no backend.

**Nunca publique senhas, tokens, chaves privadas ou arquivos de credenciais no repositório.**

---

## 💻 Instalação e execução

### Pré-requisitos

Para executar o projeto, é necessário possuir:

**Backend**
- Python compatível com as dependências do projeto.
- PostgreSQL.
- PostGIS.
- pgRouting.
- Git.

**Frontend**
- Flutter SDK.
- Dart SDK compatível com o `pubspec.yaml`.
- Android SDK.
- Dispositivo Android ou emulador.

### 1. Clonar o repositório

```bash
git clone https://github.com/Gustazxs2/Rota-Verde.git
```

```bash
cd Rota-Verde
```

### 2. Configurar o backend

Entre na pasta:

```bash
cd backend
```

Crie o ambiente virtual:

```bash
python -m venv .venv
```

Ative o ambiente virtual no Linux:

```bash
source .venv/bin/activate
```

Instale as dependências:

```bash
pip install -r requirements.txt
```

Configure as variáveis de ambiente necessárias utilizando o arquivo `.env.example` como referência.

As principais variáveis são:

```env
DJANGO_SECRET_KEY=
DJANGO_DEBUG=False
DJANGO_ALLOWED_HOSTS=

DB_NAME=
DB_USER=
DB_PASSWORD=
DB_HOST=
DB_PORT=
```

Não utilize credenciais reais no arquivo de exemplo.

Configure o banco PostgreSQL com PostGIS e pgRouting, incluindo a estrutura geográfica necessária para o roteamento.

Execute as migrações:

```bash
python manage.py migrate
```

Inicie o servidor:

```bash
python manage.py runserver
```

O backend estará disponível localmente em:

```text
http://127.0.0.1:8000/
```

### 3. Configurar o frontend

Em outro terminal, entre na pasta:

```bash
cd Rota-Verde/frontend
```

Instale as dependências:

```bash
flutter pub get
```

Verifique a instalação:

```bash
flutter doctor
```

Execute o aplicativo:

```bash
flutter run
```

O aplicativo utiliza atualmente o endereço do backend hospedado no Render, configurado em `lib/services/api_service.dart`.

Para desenvolvimento com outro ambiente, ajuste o endereço-base da API conforme necessário.

---

## ☁️ Hospedagem

O backend está publicado no Render e utiliza um banco PostgreSQL hospedado no Supabase.

**API em produção:**

```text
https://rota-verde-9gk6.onrender.com
```

A disponibilidade da API depende do serviço de hospedagem e das condições do plano contratado.

O aplicativo Flutter realiza as requisições diretamente à API disponibilizada pelo backend.

---

## 🗺️ Dados geográficos

O projeto utiliza dados do OpenStreetMap para representar a infraestrutura urbana e construir a rede viária.

Entre os dados utilizados estão:

- Rede viária de Belém.
- Ciclovias e ciclofaixas.
- Calçadas.
- Travessias.
- Recursos de acessibilidade.
- Limites geográficos.
- Extratos regionais utilizados em análises.

Os dados são processados com ferramentas de geoprocessamento e utilizados na construção da estrutura de roteamento.

Os dados do OpenStreetMap são disponibilizados sob a licença Open Database License (ODbL). Consulte os termos de atribuição aplicáveis ao utilizar esses dados.

---

## 🔮 Próximos passos

- Aprimorar os critérios de segurança do roteamento.
- Ampliar a cobertura de informações sobre infraestrutura.
- Melhorar a identificação de rotas com ciclovias.
- Expandir as informações de acessibilidade.
- Ampliar a cobertura geográfica.
- Melhorar a apresentação de alternativas de trajetos.
- Evoluir os recursos de iluminação pública.
- Aprimorar os testes automatizados do aplicativo e do backend.

---

## 👥 Projeto acadêmico

O Rota Verde é um projeto acadêmico desenvolvido com foco em mobilidade urbana sustentável, geoprocessamento e desenvolvimento de software.

**Integrantes:**
- Gustavo Brioso
- David Moraes
- Arthur Vieira

---

## 📚 Licenças e atribuições

- Dados geográficos: OpenStreetMap, sob licença ODbL.
- Tecnologias e bibliotecas: conforme as respectivas licenças de cada dependência.
- Aplicação: projeto acadêmico Rota Verde.

---

**Rota Verde — Caminhos melhores para uma cidade melhor.** 🌱

---

## 📲 Aplicativo Android

O Rota Verde possui um aplicativo mobile desenvolvido em Flutter e Dart.

### Identificação

| Propriedade | Valor |
|---|---|
| Nome | Rota Verde |
| Application ID | `br.com.rotaverde.app` |
| Versão inicial | `1.0.0+1` |
| Framework | Flutter |
| Plataforma | Android |

### Gerar APK

Entre na pasta `frontend`:

```bash
cd frontend
```

Instale as dependências e gere a versão Release:

```bash
flutter pub get
flutter build apk --release
```

O APK será gerado em:

```text
build/app/outputs/flutter-apk/app-release.apk
```

### Assinatura de distribuição

O aplicativo utiliza um certificado próprio de assinatura Android.

A chave privada e as credenciais são armazenadas localmente e não fazem parte do repositório.

Para preservar a identidade de assinatura nas atualizações, é necessário utilizar o certificado original.

Nunca publique arquivos `.jks`, `key.properties` ou senhas no GitHub.

---
