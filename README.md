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

Setup inicial (Flutter Web, Docker/Compose, CI/CD) e telas de **empresas** e **usuários** concluídos.
As telas de obrigações e anexos são implementadas nas próximas etapas, conforme o quadro do Trello.

## Funcionalidades

Empresas (`/empresas`) e usuários (`/usuarios`), consumindo a API REST do backend:

- **Listagem** paginada com indicação de situação (Ativo/Inativo) e filtros combináveis, enviados à API como
  parâmetros separados:
  - sempre visíveis: busca rápida (razão social em empresas, nome em usuários) e situação (Todos/Ativos/Inativos);
  - painel recolhível **Filtros** (com contador de filtros ativos, **Limpar** e **Aplicar**): CNPJ (com máscara,
    só em empresas), e-mail e período de cadastro (`criadoEmDe`/`criadoEmAte`, seletor de data em pt-BR). Período
    invertido é bloqueado no front antes de chamar a API.
- **Cadastro e edição** em modal sobre a listagem (um único componente por entidade, usado para cadastrar e para atualizar), com validação local espelhando as regras do backend (obrigatoriedade,
  tamanho, e-mail, CNPJ com dígitos verificadores e máscara).
- **Ativar e inativar** com confirmação. Registros inativos continuam listados e editáveis para consulta e histórico.
- **Mensagens de erro da API** exibidas ao usuário: erros de validação por campo aparecem no próprio campo e os
  demais (conflito, regra de negócio, servidor fora do ar) em avisos na tela.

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

Pré-requisito: Docker com Compose. O backend deve estar rodando e publicado em `localhost:8080`
(veja o README do `obrigacoes-backend`).

```bash
docker compose up -d --build
```

- Front-end: http://localhost:8081

Para parar: `docker compose down`.

### Local

Pré-requisitos: Flutter 3.50 (stable) com Chrome e o backend em `localhost:8080`.

```bash
flutter pub get
flutter run -d chrome
```

O `web_dev_config.yaml` encaminha as chamadas `/api` do app para `http://localhost:8080`.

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
| `WEB_PORT` | `8081` | Porta exposta no host pelo container nginx |
| `API_UPSTREAM` | `http://host.docker.internal:8080` | Backend para onde o nginx encaminha `/api` (em tempo de execução) |
| `API_BASE_URL` | _(vazio)_ | URL absoluta da API, injetada em build via `--dart-define`. Vazio = mesma origem (`/api`) |

O app chama `/api/...` na própria origem e um proxy encaminha para o backend: o nginx no Docker
(`nginx/default.conf.template`) e o `web_dev_config.yaml` no `flutter run`. Assim o navegador nunca faz requisição
cross-origin e o backend não precisa habilitar CORS. Se o backend estiver em outra rede do Docker, ajuste
`API_UPSTREAM` (ex.: `http://obrigacoes-api:8080`).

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
│   ├── core/
│   │   ├── config/           # env.dart (--dart-define)
│   │   ├── http/             # cliente Dio e ApiException (erros da API)
│   │   ├── models/           # Pagina, Situacao
│   │   ├── router/           # go_router (rotas e shell de navegação)
│   │   ├── theme/            # paleta (AppCores) e ThemeData (AppTheme)
│   │   └── utils/            # validadores e máscara de CNPJ
│   ├── features/
│   │   ├── empresa/          # data/ (modelo e repositório) e presentation/ (listagem e modal de formulário)
│   │   └── usuario/          # idem
│   ├── shared/widgets/       # FormularioDialog (casca dos modais), chip de situação, FiltroPainel/PeriodoField (filtros), paginação, erro, feedback
│   ├── app.dart
│   └── main.dart
├── test/                     # testes unitários, de repositório (Dio fake) e de widget (mocktail)
├── nginx/                    # template do nginx (SPA + proxy /api)
├── web/                      # index.html, manifest e ícones
├── web_dev_config.yaml       # proxy /api no flutter run
├── analysis_options.yaml     # very_good_analysis
├── Dockerfile                # build Flutter Web + nginx
├── docker-compose.yml
└── pubspec.yaml
```

Próximas funcionalidades seguem o mesmo padrão: `lib/features/{obrigacao,anexo}` com `data` e `presentation`.

## Decisões arquiteturais

- **Somente Web**: o público é um escritório de contabilidade usando o sistema no navegador; o build estático é
  servido por nginx no Docker, junto ao backend.
- **Proxy `/api` em vez de CORS**: o app usa a mesma origem e o nginx (ou o servidor de desenvolvimento do
  Flutter) encaminha para o backend. `API_BASE_URL` via `--dart-define` continua disponível para apontar para outra URL.
- **Repositório + `ApiException`**: os repositórios isolam o Dio e convertem erros HTTP (ProblemDetail do backend,
  incluindo o mapa `erros` por campo) em uma exceção única, exibida de forma consistente nas telas.
- **Tema centralizado**: `lib/core/theme` concentra a paleta da Player Contabilidade (azul-marinho `#1A2B5C`/`#0A1F44`
  e laranja `#FFAA00`/`#F88805`, extraídos do CSS do site) e a fonte Inter, empacotada em `assets/fonts` (licença OFL)
  para não depender de rede.
- **Riverpod**: estado reativo e injeção de dependências testáveis sem depender do `BuildContext`; nos testes os
  repositórios são substituídos por mocks.
- **Erros da API tratados na tela**: erros por campo viram `errorText` do campo (e somem ao editar); os demais vão
  para SnackBar. Sem retentativas automáticas, o usuário decide tentar de novo.
- **go_router**: rotas declarativas com URLs reais (deep links e botão voltar do navegador).
- **Pacotes por funcionalidade**: cada parte do domínio fica coesa, espelhando a organização do backend.
- **Regras de negócio no backend**: o front-end reflete o fluxo de status das obrigações, mas a validação final é da API.
- **very_good_analysis**: conjunto de lints rigoroso, verificado no CI junto com formatação e testes.

## Melhorias futuras

- Autenticação e controle de acesso.
- Testes de integração (`integration_test`) e golden tests.
- Internacionalização completa.
- Ordenação configurável nas listagens.
- Debounce na busca em vez de buscar ao pressionar Enter.
