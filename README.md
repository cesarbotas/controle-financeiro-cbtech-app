# Controle Financeiro — CBTech

App Flutter de organização financeira pessoal: contas bancárias, receitas e
despesas, cartões de crédito com faturas e parcelamento, relatórios e backup
local criptografado. Dados 100% no dispositivo (SQLite + Drift), sem servidor.

## Plataformas

| Alvo | Situação |
|---|---|
| Web (GitHub Pages) | Publicado a cada push na `main` |
| Android (Play Store) | Pipeline pronto; requer configuração de secrets |
| iOS (App Store) | Pipeline pronto; requer conta Apple Developer e Xcode local |
| macOS / Windows / Linux | Código preparado; builds dependem do Xcode/SDK locais |

## Como rodar

```bash
flutter pub get
flutter run -d chrome        # web
flutter run -d <deviceId>    # Android / desktop
flutter test                 # testes
```

## Estrutura

```
lib/
  core/           # banco, router, tema, segurança, utilitários
  features/
    accounts/     # contas bancárias e transferências
    transactions/ # receitas e despesas
    credit_cards/ # cartões, faturas, compras e parcelas
    categories/   # categorias
    dashboard/    # tela Início
    reports/      # relatórios e indicadores
    backup/       # exportação/restauração
    settings/     # configurações
    authentication/ # perfil, PIN e biometria
terraform/infra/  # rulesets de proteção do repositório
.github/workflows/ # CI/CD (web, release, terraform, lojas)
docs/             # documentação de referência
```

## Documentação

- [Contexto do projeto](docs/contexto/ContextoProjeto.md)
- [Arquitetura e modelo de dados](docs/referencia/Arquitetura.md)
- [CI/CD e secrets](docs/cicd/README.md)
- [Publicação Android (Play Store)](docs/lojas/PLAY_STORE.md)
- [Publicação iOS (App Store)](docs/lojas/APP_STORE.md)
- [Processo de release](docs/cicd/RELEASE.md)

## Regras do repositório

As branches `main` e tags `v*` são protegidas por rulesets gerenciados em
Terraform (veja `terraform/infra/`). PR exige 1 aprovação e o check
"Terraform Plan" verde antes do merge.
