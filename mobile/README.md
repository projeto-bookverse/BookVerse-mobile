# BookVerse Mobile

App do **leitor** do BookVerse, feito em Flutter. A administração do catálogo fica na aplicação Web. No app, o leitor consulta os livros, organiza a própria estante e avalia o que leu.

## Telas

| Tela | O que faz |
|---|---|
| **Login** e **Cadastro** | Entra com e-mail e senha. O cadastro cria sempre uma conta de leitor |
| **Início** | Resumo da estante, "Continue lendo" e as vitrines "Na sua estante" e "Mais bem avaliados" |
| **Explorar** | Catálogo com busca por título, autor ou gênero e filtro por gênero |
| **Detalhe do livro** | Capa, sinopse, média de notas e resenhas. Adiciona o livro à estante ou mostra o status dele, com as opções Alterar e Remover |
| **Minha estante** | CRUD principal: adicionar, listar com filtro por status, alterar status e datas, remover |
| **Avaliar** | Nota de 1 a 5, resenha opcional e marcação de spoiler. Cria, edita ou exclui a avaliação |

A navegação principal usa a barra inferior, com as abas Início, Explorar e Estante.

## Como o app se conecta

```
App mobile  →  API REST (BookVerse-api)  →  Banco PostgreSQL
```

O app **nunca** acessa o banco diretamente e não guarda nenhuma credencial de banco. Endereço, usuário e senha do banco são configurados na **API**, por variáveis de ambiente (veja o README do `BookVerse-api`). No app, a única configuração é o **endereço da API**.

## Configuração

Tudo fica em [`lib/config.dart`](lib/config.dart), e os valores podem ser trocados na hora de rodar ou gerar o app, sem editar código:

| Opção | Padrão | Para que serve |
|---|---|---|
| `API_URL` | `http://10.0.2.2:8080` | Endereço da API |
| `DADOS_SIMULADOS` | `false` | `true` faz o app usar dados em memória, sem chamar a API |

O endereço da API depende de onde o app roda:

| Onde o app roda | Valor de `API_URL` |
|---|---|
| Emulador Android, com a API no mesmo computador | `http://10.0.2.2:8080` (o padrão) |
| Celular Android | `http://IP_DO_COMPUTADOR_DA_API:8080`, por exemplo `http://192.168.0.15:8080`. O celular precisa estar no mesmo Wi-Fi, e o firewall do computador da API precisa liberar a porta 8080 |
| Chrome, com a API no mesmo computador | `http://localhost:8080`. Rode o app na porta 8000, que é a origem liberada no CORS da API |

## Como rodar

Pré-requisitos: Flutter 3.50 ou mais recente e o SDK do Android. O Android Studio é opcional: basta instalar o SDK pelas ferramentas de linha de comando.

```powershell
flutter pub get

# Emulador ou celular conectado, usando a API real
flutter run --dart-define=API_URL=http://192.168.0.15:8080

# Chrome, usando a API real no mesmo computador
flutter run -d chrome --web-port 8000 --dart-define=API_URL=http://localhost:8080

# Gerar o .apk para instalar no celular
flutter build apk --release --dart-define=API_URL=http://192.168.0.15:8080
```

O `.apk` gerado fica em `build/app/outputs/flutter-apk/app-release.apk`. O endereço da API fica gravado no arquivo, então se o IP do computador da API mudar, é preciso gerar o `.apk` de novo.

## Dados simulados

Para ver o app sem a API no ar, acrescente `--dart-define=DADOS_SIMULADOS=true` a qualquer comando acima. O app passa a usar uma API em memória ([`lib/services/dados_simulados.dart`](lib/services/dados_simulados.dart)), com as mesmas regras e mensagens de erro da real. Nada é gravado, e tudo volta ao início quando o app é fechado.

Conta de teste do modo simulado: `leitor@bookverse.com` / `12345678`.

Para voltar a usar a API real, basta tirar a opção: o padrão é `false`.

## Endpoints usados

Todas as rotas exigem o token do login (`Authorization: Bearer ...`), exceto o login e o cadastro. O token vale 2 horas. Quando a API responde 401 com alguém logado, o app encerra a sessão e volta para a tela de login.

| Método | Rota | Usado em |
|---|---|---|
| `POST` | `/autenticacao/login` | Login |
| `POST` | `/usuarios` | Cadastro |
| `GET` | `/livros?page=&size=` | Início, Explorar, Estante |
| `GET` | `/livros/{id}` | Detalhe do livro |
| `GET` | `/livros/{id}/avaliacoes` | Detalhe do livro |
| `GET` | `/usuarios/{id}/avaliacoes` | Início |
| `POST` | `/avaliacoes` | Avaliar |
| `PUT` | `/avaliacoes/{id}` | Avaliar |
| `DELETE` | `/avaliacoes/{id}` | Avaliar |
| `GET` | `/usuarios/{id}/estante` | Início, Estante, Detalhe |
| `POST` | `/estantes` | Adicionar à estante |
| `PUT` | `/estantes/{id}` | Alterar status e datas |
| `DELETE` | `/estantes/{id}` | Remover da estante |

Os erros da API seguem o formato Problem Details, e o app mostra o campo `detail` numa mensagem na parte de baixo da tela.

## Estrutura do código

```
lib/
  config.dart     endereço da API e modo simulado
  main.dart       início do app e tema
  models/         Livro, ItemEstante, Avaliacao, Usuario
  screens/        uma tela por arquivo
  services/       api_service.dart (todo o HTTP), sessão e dados simulados
  utils/          datas, textos e validações de formulário
  widgets/        componentes reaproveitados entre as telas
test/             testes de widget, de serviço e de validação
```

O estado das telas usa apenas `StatefulWidget` e `setState`, a navegação usa `Navigator`, e as chamadas à API usam o pacote `http`.

## Testes

```powershell
flutter test
```

Os testes não dependem da API no ar: as respostas HTTP são simuladas nos próprios testes.

## Pendências do backend

Pontos em que a API ainda não oferece o que o app precisa. Por enquanto, o app resolve cada um do próprio lado:

| Pedido à API | Como o app resolve hoje |
|---|---|
| Incluir `capaUrl` e `autorLivro` na resposta da estante (`EstanteResponse` traz só `tituloLivro`) | Completa os dados cruzando com o catálogo |
| Busca e filtro por gênero em `GET /livros` | Carrega o catálogo inteiro e filtra no aparelho |
| Filtro `?status=` em `GET /usuarios/{id}/estante` | Filtra a estante no aparelho |
| Endpoint de resumo da estante (quantos lidos, lendo, etc.) | Calcula o resumo a partir da estante |
