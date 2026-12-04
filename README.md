# obrigacoes-frontend

[![CI](https://github.com/ragirfernando/obrigacoes-frontend/actions/workflows/ci.yml/badge.svg)](https://github.com/ragirfernando/obrigacoes-frontend/actions/workflows/ci.yml)
[![CD](https://github.com/ragirfernando/obrigacoes-frontend/actions/workflows/cd.yml/badge.svg)](https://github.com/ragirfernando/obrigacoes-frontend/actions/workflows/cd.yml)

Front-end em Flutter (Web) para gerenciamento de obrigações contábeis: empresas, usuários, obrigações e anexos,
consumindo a API REST do backend.

> Projeto do desafio técnico "Sistema de Gerenciamento de Obrigações".

| Recurso | Link |
|---|---|
| Quadro no Trello | _a preencher (link público)_ |
| Repositório backend (Spring Boot) | _a preencher_ |

## Status

Setup inicial concluído: projeto Flutter Web, dependências base, análise estática, Docker/Compose e CI/CD configurados.
As telas de domínio (empresas, usuários, obrigações e anexos) são implementadas nas próximas etapas, conforme o
quadro do Trello.

## Tecnologias utilizadas

- Flutter 3.50 (stable) / Dart 3.14, plataforma Web
- flutter_riverpod (estado e injeção de dependências)
- go_router (navegação com URLs)
- dio (cliente HTTP)
- file_picker (seleção de arquivos para anexos)
- intl (formatação de datas)
- very_good_analysis (lints) e mocktail (mocks em testes)
- Docker (build multi-stage + nginx) e Docker Compose
- GitHub Actions (CI/CD)

## Instruções de execução

### Com Docker Compose

Pré-requisito: Docker com Compose. O backend deve estar rodando (veja o README do `obrigacoes-backend`).

```bash
docker compose up -d --build
```

- Front-end: http://localhost:8081

Para parar: `docker compose down`.

### Local

Pré-requisito: Flutter 3.50 (stable) com Chrome.

```bash
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080
```

### Testes e validação

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test --coverage
```

## Configuração do ambiente

Copie `.env.example` para `.env` se quiser alterar algum valor (todos têm default).

| Variável | Default | Descrição |
|---|---|---|
| `API_BASE_URL` | `http://localhost:8080` | URL da API REST, injetada em tempo de build via `--dart-define` |
| `WEB_PORT` | `8081` | Porta exposta no host pelo container nginx |

Como o app roda no navegador, `API_BASE_URL` precisa ser um endereço acessível pela máquina do usuário (não o nome
do serviço na rede do Docker). O backend precisa liberar CORS para a origem do front-end.

## CI/CD (GitHub Actions)

| Workflow | Quando roda | O que faz |
|---|---|---|
| `ci.yml` | a cada push (exceto `main`) e a cada pull request | **build-and-test**: Flutter 3.50.1, `dart format`, `flutter analyze`, `flutter test --coverage` e `flutter build web --release` (cobertura publicada como artefato). **docker-build**: valida o build da imagem (Flutter + nginx) |
| `cd.yml` | a cada push na `main` | reaproveita o `ci.yml` e, se estiver verde, publica a imagem em `ghcr.io/ragirfernando/obrigacoes-frontend` (tags `latest` e `sha`) |

O Dockerfile instala o Flutter pela tag oficial (`FLUTTER_VERSION`, a mesma do CI) em vez de usar uma imagem de
terceiros, que não publica todas as versões. Execuções antigas da mesma branch são canceladas quando chega um push novo.

## Estrutura do projeto

```
.
├── .github/workflows/        # ci.yml (format/analyze/test/build) e cd.yml (publicação da imagem)
├── lib/
│   ├── core/config/env.dart  # configurações via --dart-define
│   └── main.dart
├── test/                     # testes de widget e unitários
├── web/                      # index.html, manifest e ícones
├── analysis_options.yaml     # very_good_analysis
├── Dockerfile                # build Flutter Web + nginx
├── docker-compose.yml
├── nginx.conf                # fallback de SPA e cache
└── pubspec.yaml
```

Organização planejada do código: `lib/core` (config, cliente HTTP, rotas, tema, tratamento de erros),
`lib/features/{empresa,usuario,obrigacao,anexo}` (cada uma com `data`, `domain` e `presentation`) e `lib/shared`
(widgets reutilizáveis).

## Decisões arquiteturais

- **Somente Web**: o público é um escritório de contabilidade usando o sistema no navegador; o build estático é
  servido por nginx no Docker, junto ao backend.
- **Configuração via `--dart-define`**: a URL da API é definida em tempo de build, sem arquivos de configuração
  embutidos no bundle.
- **Riverpod**: estado reativo e injeção de dependências testáveis sem depender do `BuildContext`.
- **go_router**: rotas declarativas com URLs reais (deep links e botão voltar do navegador).
- **Pacotes por funcionalidade**: cada parte do domínio fica coesa, espelhando a organização do backend.
- **Regras de negócio no backend**: o front-end reflete o fluxo de status das obrigações, mas a validação final é da API.
- **very_good_analysis**: conjunto de lints rigoroso, verificado no CI junto com formatação e testes.

## Melhorias futuras

- Autenticação e controle de acesso.
- Testes de integração (`integration_test`) e golden tests.
- Internacionalização completa.
- Paginação e filtros avançados nas listagens.
- Configuração da URL da API em tempo de execução (sem rebuild da imagem).
