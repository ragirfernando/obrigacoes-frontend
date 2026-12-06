# Obrigações: frontend (Flutter Web)

[![CI](https://github.com/ragirfernando/obrigacoes-frontend/actions/workflows/ci.yml/badge.svg)](https://github.com/ragirfernando/obrigacoes-frontend/actions/workflows/ci.yml)
[![CD](https://github.com/ragirfernando/obrigacoes-frontend/actions/workflows/cd.yml/badge.svg)](https://github.com/ragirfernando/obrigacoes-frontend/actions/workflows/cd.yml)

Interface web do desafio técnico **"Sistema de Gerenciamento de Obrigações"**: empresas, usuários, obrigações (com
fluxo e histórico de status) e anexos, consumindo a API REST do backend.

| Recurso | Link |
|---|---|
| Quadro no Trello | https://trello.com/b/gOpszvDK/desafio-tecnico-gerenciamento-de-obrigacoes |
| Repositório backend (Spring Boot) | https://github.com/ragirfernando/obrigacoes-backend |
| Requisitos do desafio × implementação, modelo de dados, regras de negócio e roteiro de demonstração | [README do backend](https://github.com/ragirfernando/obrigacoes-backend#readme) |

## Sumário

- [Início rápido](#início-rápido)
- [Funcionalidades](#funcionalidades)
- [Arquitetura](#arquitetura)
- [Testes](#testes)
- [Tecnologias utilizadas](#tecnologias-utilizadas)
- [Instruções de execução](#instruções-de-execução)
- [Configuração do ambiente](#configuração-do-ambiente)
- [CI/CD](#cicd-github-actions)
- [Estrutura do projeto](#estrutura-do-projeto)
- [Decisões arquiteturais](#decisões-arquiteturais)
- [Melhorias futuras](#melhorias-futuras)

## Início rápido

O front depende da API, então suba o backend primeiro. Pré-requisito: Docker com Compose.

```bash
# 1. backend
git clone https://github.com/ragirfernando/obrigacoes-backend.git
cd obrigacoes-backend
cp .env.example .env
docker compose up -d --build
cd ..

# 2. frontend (este repositório)
git clone https://github.com/ragirfernando/obrigacoes-frontend.git
cd obrigacoes-frontend
docker compose up -d --build
```

Acesse http://localhost:8081.

## Funcionalidades

O app tem três áreas: obrigações (`/obrigacoes`), empresas (`/empresas`) e usuários (`/usuarios`).

### Empresas e usuários

- **Listagem em tabela**, paginada de 10 em 10, com situação (Ativo/Inativo). Os registros aparecem dos mais
  recentes para os mais antigos (ordem definida pela API).
- **Filtros combináveis**, sempre visíveis e enviados à API como parâmetros separados:
  - busca rápida (razão social em empresas, nome em usuários);
  - situação;
  - CNPJ, com máscara (só em empresas);
  - e-mail;
  - período de cadastro, com seletor de data em pt-BR.

  Há os botões **Limpar** e **Aplicar**. Período invertido é bloqueado no front antes de chamar a API.
- **Cadastro e edição** em modal sobre a listagem. Um único componente por entidade serve para cadastrar e para
  atualizar. A validação local espelha as regras do backend: obrigatoriedade, tamanho, e-mail e CNPJ com dígitos
  verificadores e máscara.
- **Ativar e inativar** com confirmação. Registros inativos continuam listados e editáveis, para consulta e histórico.
- **Erros da API** aparecem para o usuário. Erros de validação ficam no próprio campo. Os demais (conflito, regra de
  negócio, servidor fora do ar) viram um aviso no canto superior direito da tela.

### Obrigações

- **Listagem em tabela** com título, empresa, responsável, vencimento e status (Pendente, Em andamento, Concluída),
  das mais recentes para as mais antigas.
- **Filtros**: título, descrição, status, empresa, responsável, período de vencimento e período de cadastro. Empresa
  e responsável são buscados por nome e **incluem inativos**, marcados como "(inativo)", para consultar o histórico.
- **Cadastro e edição** em modal. Empresa e responsável são campos de **busca** (`Autocomplete`): o usuário digita
  parte do nome (a partir de 2 caracteres), o front consulta a API e mostra até 20 correspondências, **só ativas**.
  Editar o texto depois de escolher desfaz a escolha, então o campo nunca mostra um nome que não corresponde ao id
  enviado.
- **Edição de vínculo inativo**: o vínculo atual aparece preenchido mesmo que tenha ficado inativo, e o backend aceita
  mantê-lo. Só recusa **trocar** para um inativo.
- **Vencimento não pode ser anterior a hoje** no cadastro, nem ao trocar o vencimento na edição. O calendário não
  oferece dias passados. Uma obrigação já vencida pode ser editada mantendo o vencimento dela, para corrigir título,
  empresa, responsável ou descrição. A API aplica a mesma regra (400, no campo).
- **Obrigação concluída não pode ser editada** (botão desabilitado).
- **Avançar status** com confirmação, pela listagem ou pelo detalhe, sempre um passo por vez (Pendente → Em
  andamento → Concluída). Não há como voltar: a regra é garantida pelo backend e o front só oferece o próximo passo.

### Detalhe da obrigação e anexos

- **Detalhe** (`/obrigacoes/:id`) com dados, linha do fluxo de status e anexos.
- **Datas do fluxo**: embaixo de cada etapa já alcançada aparece a data e a hora em que ela aconteceu, vindas do
  histórico de status do backend. Se o histórico não carregar, o fluxo aparece normalmente, só sem as datas.
- **Upload** de um ou vários arquivos, até o limite do backend (10 MB cada).
- **Listagem e download** com o nome original. O download é feito pelo navegador direto na URL da API (mesma origem,
  pelo proxy `/api`).
- **Excluir anexo** com confirmação, na linha do anexo. A lista é recarregada após a exclusão, inclusive se a API
  responder erro.
- **Concluída é imutável também nos anexos**: os botões de enviar e de excluir ficam desabilitados (o backend recusa
  ambos com 422). Listar e baixar continuam funcionando.

## Arquitetura

```mermaid
flowchart LR
    W["Tela (Widget)"] --> P["Provider (Riverpod)"]
    P --> R["Repository"]
    R --> D["Dio"]
    D -- "/api (mesma origem)" --> N["nginx (Docker)<br/>ou web_dev_config.yaml"]
    N --> B["Backend Spring Boot<br/>:8080"]
```

- A **tela** só desenha e reage a eventos. Ela observa providers do Riverpod e não conhece HTTP.
- O **repository** isola o Dio e converte erros HTTP (ProblemDetail do backend, com o mapa `erros` por campo) em uma
  única `ApiException`, tratada de forma igual em todas as telas.
- O app chama `/api/...` na própria origem e um **proxy** encaminha para o backend. O navegador nunca faz requisição
  cross-origin, então o backend não precisa de CORS.
- As **regras de negócio ficam no backend**. O front as reflete (por exemplo, só oferece o próximo status), mas a
  validação final é da API.

## Testes

147 testes, com cobertura de **92,4% das linhas** (1744 de 1888). A cobertura fica em `coverage/`, que não é
versionada.

| Área | Arquivos de teste | Testes |
|---|---|---|
| Modelos, erros e utilitários | `api_exception`, `pagina`, `validadores`, `filtros`, `app_theme` | 35 |
| Repositórios (Dio fake) | `empresa_repository`, `obrigacao_repository`, `usuario_repository` | 28 |
| Telas (widget, com mocktail) | `empresa_pages`, `obrigacao_pages`, `usuario_pages` | 70 |
| Widgets compartilhados | `campo_busca`, `formulario_dialog` | 12 |
| Aplicação | `widget_test` | 2 |

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test --coverage
```

## Tecnologias utilizadas

- Flutter 3.50 (stable) / Dart 3.14, plataforma Web
- flutter_riverpod (estado e injeção de dependências)
- go_router (navegação com URLs)
- dio (cliente HTTP)
- file_picker (seleção de arquivos para anexos) e web (download de anexos no navegador)
- intl (formatação de datas)
- very_good_analysis (lints) e mocktail (mocks em testes)
- Docker (build multi-stage + nginx) e Docker Compose
- GitHub Actions (CI/CD)

## Instruções de execução

### Com Docker Compose

Pré-requisito: Docker com Compose. O backend deve estar rodando e publicado em `localhost:8080`
(veja o [README do backend](https://github.com/ragirfernando/obrigacoes-backend#readme)).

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

Copie `.env.example` para `.env` se quiser alterar algum valor. Todos têm padrão.

| Variável | Padrão | Descrição |
|---|---|---|
| `WEB_PORT` | `8081` | Porta exposta no host pelo container nginx |
| `API_UPSTREAM` | `http://host.docker.internal:8080` | Backend para onde o nginx encaminha `/api` (em tempo de execução) |
| `API_BASE_URL` | _(vazio)_ | URL absoluta da API, injetada em build via `--dart-define`. Vazio = mesma origem (`/api`) |

O proxy é o nginx no Docker (`nginx/default.conf.template`) ou o `web_dev_config.yaml` no `flutter run`. Se o
backend estiver em outra rede do Docker, ajuste `API_UPSTREAM` (ex.: `http://obrigacoes-api:8080`).

## CI/CD (GitHub Actions)

| Workflow | Quando roda | O que faz |
|---|---|---|
| `ci.yml` | A cada push (exceto na `main`) e a cada pull request | **build-and-test**: Flutter 3.50.1, `dart format`, `flutter analyze`, `flutter test --coverage` e `flutter build web --release` (cobertura publicada como artefato). **docker-build**: valida o build da imagem (Flutter + nginx) |
| `cd.yml` | A cada push na `main` | Reaproveita o `ci.yml` e, se estiver verde, publica a imagem em `ghcr.io/ragirfernando/obrigacoes-frontend` (tags `latest` e `sha`) |

O Dockerfile instala o Flutter pela tag oficial (`FLUTTER_VERSION`, a mesma do CI) em vez de usar uma imagem de
terceiros, que não publica todas as versões. Execuções antigas da mesma branch são canceladas quando chega um push
novo.

## Estrutura do projeto

```
.
├── .github/workflows/        # ci.yml (format, analyze, test, build) e cd.yml (publicação da imagem)
├── lib/
│   ├── core/
│   │   ├── config/           # env.dart (--dart-define)
│   │   ├── http/             # cliente Dio e ApiException (erros da API)
│   │   ├── models/           # Pagina, Situacao
│   │   ├── router/           # go_router (rotas e shell de navegação)
│   │   ├── theme/            # paleta (AppCores) e ThemeData (AppTheme)
│   │   └── utils/            # validadores, máscara de CNPJ, datas, escolha e download de arquivos
│   ├── features/
│   │   ├── obrigacao/        # data/ (obrigação, anexo, status, histórico de status e repositórios) e
│   │   │                     #   presentation/ (listagem, filtros, modal, detalhe com fluxo e anexos)
│   │   ├── empresa/          # data/ (modelo e repositório) e presentation/ (listagem e modal de formulário)
│   │   └── usuario/          # idem
│   ├── shared/widgets/       # FormularioDialog (casca dos modais), TabelaDados, CampoBusca (autocomplete), chip de
│   │                         #   situação, FiltroPainel/CampoData (filtros), paginação, erro e feedback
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

## Decisões arquiteturais

| Decisão | Motivo |
|---|---|
| Somente Web | O público é um escritório de contabilidade usando o sistema no navegador. O build estático é servido por nginx no Docker, junto ao backend |
| Proxy `/api` em vez de CORS | O app usa a mesma origem e o nginx (ou o servidor de desenvolvimento do Flutter) encaminha para o backend. `API_BASE_URL` via `--dart-define` continua disponível para apontar para outra URL |
| Campo de busca em vez de select com tudo carregado | A API limita a página a 100 registros, então um select carregado de uma vez esconderia, sem aviso, empresas e usuários a partir do 101º. O `CampoBusca` (`lib/shared/widgets/campo_busca.dart`) usa o `Autocomplete` do Flutter, só consulta com 2+ caracteres, espera 300 ms sem digitação antes de chamar a API e pede no máximo 20 resultados. Funciona com qualquer volume de dados |
| Repositório + `ApiException` | Os repositórios isolam o Dio e convertem erros HTTP em uma exceção única, exibida de forma consistente nas telas |
| Erros da API tratados na tela | Erros por campo viram `errorText` do campo (e somem ao editar). Os demais viram um aviso no canto superior direito. Sem retentativas automáticas: o usuário decide tentar de novo |
| Listagens recarregam ao entrar na tela | O estado da listagem (filtro e página) fica no provider entre as navegações, mas a busca é refeita toda vez que a tela é aberta. Assim o que mudou em outra tela, aba ou usuário aparece sem perder os filtros aplicados |
| Riverpod | Estado reativo e injeção de dependências testáveis sem depender do `BuildContext`. Nos testes, os repositórios são substituídos por mocks |
| go_router | Rotas declarativas com URLs reais (deep links e botão voltar do navegador) |
| Pacotes por funcionalidade | Cada parte do domínio fica coesa, espelhando a organização do backend |
| Regras de negócio no backend | O front reflete o fluxo de status, mas a validação final é da API |
| Tema centralizado | `lib/core/theme` concentra a paleta da Player Contabilidade (azul-marinho `#1A2B5C`/`#0A1F44` e laranja `#FFAA00`/`#F88805`, extraídos do CSS do site) e a fonte Inter, empacotada em `assets/fonts` (licença OFL) para não depender de rede |
| very_good_analysis | Conjunto de lints rigoroso, verificado no CI junto com formatação e testes |

## Melhorias futuras

- Autenticação e controle de acesso.
- Testes de integração (`integration_test`) e golden tests.
- Internacionalização completa.
- Ordenação configurável nas listagens.
- Arrastar e soltar arquivos, barra de progresso e pré-visualização dos anexos.
- Busca por título nas listagens enquanto se digita (com debounce, como o `CampoBusca`), em vez de só ao pressionar
  Enter.
