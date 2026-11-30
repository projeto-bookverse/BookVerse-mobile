# BookVerse-mobile

App mobile do **BookVerse**, feito em Flutter, para o **leitor**: entrar na conta, explorar o catálogo, montar a estante e avaliar os livros que leu. A administração do catálogo fica na aplicação Web.

## Onde está cada coisa

| Pasta | O que tem |
|---|---|
| [`mobile/`](mobile/) | Código do app Flutter (Android e Chrome) |

As instruções completas estão em [`mobile/README.md`](mobile/README.md): telas, configuração do endereço da API, como rodar, endpoints usados, testes e pendências do backend.

## Como o app se conecta

```
App mobile  →  API REST (BookVerse-api)  →  Banco PostgreSQL
```

O app nunca acessa o banco diretamente e não guarda credencial de banco. O banco é configurado só na API. No app, a única configuração é o endereço da API.

## Começo rápido

```powershell
cd mobile
flutter pub get

# Sem API, com dados de exemplo em memória
flutter run --dart-define=DADOS_SIMULADOS=true

# Com a API real (troque pelo IP do computador onde a API está rodando)
flutter run --dart-define=API_URL=http://192.168.0.15:8080
```