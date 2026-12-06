# Kinesis

Aplicativo de **gestão de clubes esportivos**: clubes, admins (técnicos, treinadores) e atletas
num só lugar — turmas, calendário e chamada, cobranças, feed de atividades, chat e ranking.

Este repositório contém **dois apps**:

| App | Pasta | Tecnologia | Backend |
|---|---|---|---|
| **App móvel** (principal) | `lib/`, `android/`, `web/` | Flutter (Dart) | Firebase (Auth + Firestore) |
| **App web** | `src/`, `index.html` | React + Vite (TypeScript) | Supabase Auth + Kinesis API (Spring Boot) |

> Os dois apps vieram de fontes diferentes e **não compartilham dados hoje**: o app Flutter grava
> no Firestore e o app web usa a API Spring Boot. Veja [Observações](#observações).

Design original: [Fluxo de Telas Kinesis (Figma)](https://www.figma.com/design/xi05zHmuDaDvPWNi9nHC7t/Fluxo-de-Telas-Kinesis).

---

## Sumário

- [Estrutura de pastas](#estrutura-de-pastas)
- [App móvel (Flutter)](#app-móvel-flutter)
  - [Arquitetura](#arquitetura)
  - [Banco de dados (Firestore)](#banco-de-dados-firestore)
  - [Como rodar](#como-rodar)
  - [Testes](#testes)
- [Distribuição](#distribuição)
- [App web (React + Vite)](#app-web-react--vite)
- [Observações](#observações)

---

## Estrutura de pastas

```
kinesis/
├── lib/                      # código do app Flutter (ver detalhe abaixo)
├── test/                     # testes automatizados do app Flutter
├── assets/
│   ├── icone/                # ícone do app (PNG 1024px + camada do ícone adaptativo)
│   └── logo/                 # logo usada dentro do app e na tela de abertura (splash)
├── android/                  # projeto Android nativo (gerado pelo Flutter)
│   └── app/
│       ├── google-services.json        # configuração do Firebase (Android)
│       └── src/main/res/               # ícones, splash e temas (values*/styles.xml)
├── web/                      # casca web do app Flutter (index.html, ícones, splash)
├── design/                   # referências exportadas do Figma
│
├── firebase.json             # configuração do Firebase CLI (regras, índices, apps)
├── .firebaserc               # projeto Firebase padrão (kinesis-4100b)
├── firestore.rules           # regras de segurança do banco
├── firestore.indexes.json    # índices do Firestore
├── pubspec.yaml              # dependências Flutter + config de ícone e splash
├── analysis_options.yaml     # regras de lint do Dart
│
├── src/                      # código do app web (React)
├── index.html                # entrada do app web (Vite)
├── package.json              # dependências do app web
├── vite.config.ts            # build do app web
├── vercel.json               # deploy do app web na Vercel (SPA)
├── .env.example              # variáveis de ambiente do app web
├── guidelines/               # diretrizes de design do app web
├── CLAUDE.md                 # regras para assistentes de código (app web)
└── contas_teste.md           # contas de teste (NÃO versionado — está no .gitignore)
```

### `lib/` — app Flutter em detalhe

```
lib/
├── main.dart                 # inicia Firebase, tema, rotas e a splash; modo DEMO
├── firebase_options.dart     # chaves públicas do Firebase (gerado pelo flutterfire)
│
├── dados/                    # MODELOS: classes simples, sem Firebase
│   ├── dados_app.dart        # tudo que as abas precisam (clube, turmas, atletas...) + dados de exemplo
│   ├── perfil.dart           # usuário logado e papel (clube | admin | atleta)
│   ├── turma.dart  atleta.dart  evento.dart  cobranca.dart  chamada.dart
│   ├── publicacao.dart  conversa.dart  mensagem.dart  notificacao.dart
│   └── opcoes.dart           # listas fixas: modalidades, categorias, posições, formas de pagamento
│
├── servicos/                 # ACESSO A DADOS: a única camada que conhece o Firebase
│   ├── repositorio.dart          # interface Repositorio + ProvedorRepositorio (injeção)
│   ├── repositorio_firestore.dart # implementação real (Auth + Firestore)
│   ├── repositorio_memoria.dart   # implementação em memória (testes e modo DEMO)
│   └── erros_firebase.dart        # erros do Firebase -> mensagens em português
│
├── telas/                    # TELAS (uma por arquivo)
│   ├── entrada_page.dart     # abertura animada + decide tour / login / área do usuário
│   ├── tour_page.dart  login_page.dart  criar_conta_page.dart
│   ├── cadastro_clube_page.dart  cadastro_admin_page.dart  cadastro_atleta_page.dart
│   ├── conectar_clube_page.dart  escanear_page.dart   # código do clube (PIN / QR Code)
│   ├── app_shell.dart        # barra de abas + carregamento dos dados
│   ├── inicio_page.dart  atividades_page.dart  calendario_page.dart  chamada_page.dart
│   ├── conversas_page.dart  mensagens_page.dart  ranking_page.dart  minha_turma_page.dart
│   ├── turmas_page.dart  atletas_page.dart  pagamentos_page.dart
│   ├── perfil_page.dart  perfil_aluno_page.dart  editar_perfil_page.dart
│   └── formularios/          # criar/editar: turma, atleta, cobrança, evento, publicação
│
├── widgets/                  # COMPONENTES REUTILIZÁVEIS (botões, campos, cards, calendário...)
│   ├── tela_aba.dart         # esqueleto das abas (título, rolagem, voltar) + cabeçalho escuro
│   ├── elementos.dart        # TituloSecao, CardNumero, Etiqueta, Grade, EstadoVazio...
│   ├── campo_texto.dart  campo_selecao.dart  campos_extras.dart (data, hora, dias, dinheiro)
│   └── ...                   # cards, diálogos, notificações, QR Code, menu inferior
│
├── tema/cores.dart           # cores, raio e estilos de título do Figma
└── utils/                    # validações (CPF, CNPJ, e-mail...), datas, moeda, avisos
```

---

## App móvel (Flutter)

### Arquitetura

```
 telas/  ──usam──▶  widgets/          (componentes visuais reaproveitados)
   │
   └──chamam──▶  Repositorio (interface)
                     ├── RepositorioFirestore  → Firebase Auth + Cloud Firestore
                     └── RepositorioMemoria    → dados de exemplo (testes / DEMO)
```

- **As telas não conhecem o Firebase.** Toda leitura/gravação passa pela interface `Repositorio`,
  disponibilizada por `ProvedorRepositorio` (acima do `MaterialApp`). Trocar o backend = trocar a
  implementação, sem mexer nas telas.
- **Navegação:** rotas nomeadas em `main.dart` (`/`, `/tour`, `/login`, `/cadastro`,
  `/conectar-clube`, `/clube`, `/aluno`...). Dentro do app, o `AppShell` mostra as abas (enum `Aba`).
- **Papéis:** `clube` (dono), `admin` (precisa ser aprovado pelo dono) e `atleta`.
- **Valores calculados:** frequência e presença vêm das **chamadas**; status de pagamento
  (em dia / pendente / atrasado) vem das **cobranças** de cada atleta.

**Fluxo de entrada:** abertura animada → (primeiro acesso) tour → login ou cadastro →
código do clube (PIN ou QR Code) → área do clube ou do atleta.

### Banco de dados (Firestore)

Projeto Firebase: **`kinesis-4100b`** (região `southamerica-east1`, plano Spark).

```
usuarios/{uid}            perfil, papel, clubeId, atletaId (ficha vinculada)
codigos/{123456}          { clubeId }  — código de 6 dígitos para entrar no clube
clubes/{clubeId}          dados do clube, dono, código, chave Pix
  ├─ admins/{uid}         pedidos de admin { aprovado }
  ├─ turmas/{id}
  ├─ atletas/{id}         ficha do atleta; uid = conta vinculada (null se ainda não entrou)
  ├─ eventos/{id}
  ├─ presencas/{eventoId} chamada do evento { chamados, presentes }
  ├─ cobrancas/{id}       atletaId = ficha do atleta (uma cobrança por atleta)
  ├─ publicacoes/{id}  └─ curtidas/{uid}  └─ comentarios/{id}
  ├─ conversas/{id}    └─ mensagens/{id}
  └─ notificacoes/{id}    para = 'clube' | 'atletas' | uid
```

As **regras de segurança** (`firestore.rules`) garantem que cada pessoa só lê o próprio clube,
que só o dono e admins aprovados alteram dados de gestão e que o atleta só vê as próprias
cobranças e os colegas da mesma turma. Para publicar alterações nas regras:

```bash
firebase deploy --only firestore:rules --project kinesis-4100b
```

### Como rodar

Pré-requisitos: Flutter (SDK Dart ^3.13), Android SDK e, para o Firebase, `firebase-tools` e
`flutterfire_cli`.

```bash
flutter pub get                       # instalar dependências
flutter devices                       # ver aparelhos conectados
flutter run -d <id-do-aparelho>       # rodar em modo debug (hot reload: r / R)
flutter run --release -d <id>         # rodar otimizado (para avaliar desempenho/animações)
flutter run -d chrome                 # rodar no navegador
```

**Modo demonstração** (sem Firebase, com dados de exemplo — bom para apresentar):

```bash
flutter run -d <id> --dart-define=DEMO=true
```

Reconfigurar o Firebase (gera `firebase_options.dart` e `google-services.json`):

```bash
flutterfire configure --project=kinesis-4100b --platforms=android,web --android-package-name=com.pdm.kinesis
```

### Testes

```bash
flutter analyze   # lint
flutter test      # testes de widgets, formulários, cálculos e validadores
```

---

## Distribuição

### APK Android

| Comando | Gera | Uso |
|---|---|---|
| `flutter build apk --release` | `build/app/outputs/flutter-apk/app-release.apk` (~78 MB) | universal, roda em qualquer Android |
| `flutter build apk --release --split-per-abi` | `app-arm64-v8a-release.apk` (~30 MB), `app-armeabi-v7a-release.apk`, `app-x86_64-release.apk` | menor; `arm64-v8a` serve para quase todos os celulares atuais |

**Instalar por cabo** (depuração USB ativada no aparelho):

```bash
flutter install --release -d <id-do-aparelho>
```

**Instalar sem cabo:** envie o `.apk` (WhatsApp como *documento*, Google Drive, Telegram) → abra
no celular → permita *instalar apps de fontes desconhecidas* → **Instalar**. Atualizações: instale
o APK novo por cima (os dados ficam no Firebase).

Problemas comuns:

| Erro | Causa / solução |
|---|---|
| `INSTALL_FAILED_VERIFICATION_FAILURE` (Xiaomi) | ativar *Opções do desenvolvedor → Instalar via USB* e confirmar no celular |
| `INSTALL_FAILED_INSUFFICIENT_STORAGE` | pouco espaço livre; liberar 1–2 GB ou usar o APK `arm64-v8a` |
| aparelho não aparece em `flutter devices` | ativar *Depuração USB*, aceitar "Permitir depuração USB" e usar cabo de dados |

> A versão release ainda é assinada com a chave de **debug** (ok para testes e distribuição
> direta). Para a **Play Store** é preciso uma chave própria e gerar `flutter build appbundle`.
> iPhone não instala APK (exige Mac + Xcode + conta Apple).

### Ícone e tela de abertura

| O que | Arquivos | Regerar |
|---|---|---|
| Ícone do app | `assets/icone/icone_kinesis.png`, `icone_frente.png` (adaptativo) | `dart run flutter_launcher_icons` |
| Splash nativa | `assets/logo/splash.png` | `dart run flutter_native_splash:create` |

> Depois de regerar a splash, confira `android/app/src/main/res/values*/styles.xml`: as barras
> brancas e o `forceDarkAllowed=false` foram ajustados à mão e o gerador sobrescreve esses arquivos.

### Web (Flutter)

```bash
flutter build web --release    # saída em build/web
```

---

## App web (React + Vite)

Code bundle do design *Kinesis (definitivo)* —
[Figma](https://www.figma.com/design/XFTCPyZCUiiB6bqNmCo0iT/Kinesis--definitivo-).

```bash
npm i          # instalar dependências
npm run dev    # servidor de desenvolvimento
npm run build  # build de produção (deploy na Vercel via vercel.json)
```

**Variáveis de ambiente:** copie `.env.example` para `.env` e preencha:

```
VITE_SUPABASE_URL=https://seu-projeto.supabase.co
VITE_SUPABASE_ANON_KEY=sua-anon-key-publica
VITE_API_BASE_URL=https://api-kinesis-production.up.railway.app
```

**Arquitetura:**

- **Autenticação:** Supabase Auth (`signInWithPassword` / `signUp`); o `access_token` (JWT) da
  sessão é a credencial usada na API.
- **Backend:** Kinesis API (Spring Boot) em `https://api-kinesis-production.up.railway.app`.
- **Serviços:** `src/lib/supabase.ts` (cliente Supabase) e `src/app/services/api.ts`
  (`api<T>(method, path, body?)`: injeta `Authorization: Bearer {token}`, trata `204` e lança
  `ApiError`).
- **Estado:** `clubStore` (Zustand + persist) com `currentUser`, `token`, `isAuthenticated`, `clubId`.

**Pastas (`src/`):**

```
src/
├── app/
│   ├── App.tsx               # raiz do app web
│   ├── screens/athlete/      # telas do atleta
│   ├── screens/club/         # telas do clube
│   ├── components/           # componentes (activities, chat, payments, layout, ui...)
│   ├── services/             # chamadas à API
│   ├── stores/  contexts/  hooks/  types/
│   └── *.md                  # guias do app web (arquitetura, responsividade, notificações...)
├── lib/                      # cliente Supabase
├── styles/  assets/
```

**Telas integradas com a API real:** Login, Registro (Supabase Auth + `POST /api/users`),
Calendário (`GET /api/clubs/{clubId}/events`), Configurações do atleta (`GET`/`PUT /api/users/{id}`),
Início do atleta e do clube. **Ainda em mock:** pagamentos, posts, ranking, frequência e notificações.

Regras para assistentes de código no app web: ver [`CLAUDE.md`](CLAUDE.md).

---

## Observações

- **Dois backends:** o app Flutter usa Firebase (Firestore) e o app web usa Supabase + API
  Spring Boot. Para que os dois mostrem os mesmos clubes e atletas, a equipe precisa escolher um
  backend único (ou integrar o app Flutter à API).
- **Não versionar segredos:** `contas_teste.md` e `.env` estão no `.gitignore`. As chaves em
  `firebase_options.dart` e `google-services.json` são públicas por natureza (a proteção está nas
  regras do Firestore).
- **Depende do plano Blaze (pago) no Firebase:** fotos (Storage), notificações push e validação
  de CNPJ (Cloud Functions).
