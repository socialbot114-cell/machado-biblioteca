# Machado Biblioteca - Estado do Projeto

Ultima atualizacao: 2026-12-26

## Objetivo

Publicar a versao iOS do aplicativo Biblioteca Machado de Assis na App Store. As versoes 1.0, 1.1, 1.5.0 e 1.6.0 (build 26) estao publicadas (`READY_FOR_SALE`). A 1.6.0 foi aprovada e entrou no ar em 2026-12-26 (confirmado em itunes.apple.com/lookup, pais br). O Android permanece no mesmo repositorio.

## Repositorio e site

- Repositorio: https://github.com/socialbot114-cell/machado-biblioteca
- Visibilidade: publico, para nao gastar creditos de GitHub Actions.
- Site publico: https://socialbot114-cell.github.io/machado-biblioteca-site/ (não verificado)
- Branch principal: `main`.

## App Store Connect correto

- App correto: `Biblioteca Machado Assis`
- App ID correto: `6810760794`
- Bundle ID correto: `br.com.machadodeassis.biblioteca`
- Versoes:
  - `1.0`, `1.1`, `1.5.0` e `1.6.0`: `READY_FOR_SALE`.
  - `1.6.0` (build `26`): enviada para revisão e aprovada; no ar desde 2026-12-26.
- App Store version ID `208f4bd0-92bf-4c36-a87a-1b377e4c2446`: era o ID da versao 1.5.0 quando este arquivo foi escrito; estado atual e ID da 1.6.0 não verificados.
- Localizacao: `pt-BR`
- Localizacao ID: `50053ba3-a928-469d-932b-77cda8f7f1e4` (não verificado nesta atualizacao)
- Declaracao de criptografia: `ITSAppUsesNonExemptEncryption` = `false` em `iosApp/Info.plist`.

Existe uma segunda app incorreta, criada durante os testes:

- App ID: `6810766838`
- Bundle ID: `br.com.machadodeassis.biblioteca.ios`
- Nao usar para o envio final. Situacao atual na conta: não verificado.

## Build iOS

- Build publicado: `1.6.0 (26)` na app `6810760794`.
- Build da 1.5.0 publicada: `25` (commit `3ed870b`). A tentativa de enviar a 1.5.0 com build `26` foi recusada pela Apple (erros 90186/90062: a versão 1.5.0 já estava publicada), por isso o build `26` passou a ser da 1.6.0.
- Versao e build ficam em `iosApp/project.yml` (`MARKETING_VERSION` = `1.6.0`, `CURRENT_PROJECT_VERSION` = `26`) e em `env` de `.github/workflows/ios-release.yml` (`APP_VERSION`, `APP_BUILD`). Mantenha os dois iguais e aumente o build a cada envio.
- O workflow `ios-release.yml` roda os testes XCTest, gera archive assinado, exporta IPA, confere versao e build no app e envia ao TestFlight.
- Build ID `12324d89-89e4-4025-9596-4c6de3b0b8da`: associado a `App Store version 1.0` (não verificado para builds posteriores).
- Workflow de referencia `34540409036`: https://github.com/socialbot114-cell/machado-biblioteca/actions/runs/34540409036 (versao a que se refere: não verificada).
- O app e universal iPhone + iPad (`TARGETED_DEVICE_FAMILY=1,2`).

## CI/CD (GitHub Actions)

- `android.yml`: roda em push na `main` e em pull request.
- `android-release.yml`: workflow_dispatch (uso não verificado nesta atualizacao).
- `ios.yml`: build de simulador (workflow_dispatch).
- `ios-release.yml`: archive, exportacao e upload para o TestFlight (workflow_dispatch).
- `ios-screenshots.yml`: capturas de tela (workflow_dispatch).
- `app-store-review.yml`: operacoes `inspect`, `prepare` e `submit` via `tools/app_store_connect.py` (workflow_dispatch). A operacao `submit` exige a confirmacao exata `SUBMIT <versao> (<build>)`.
- Runners macOS as vezes falham por falta de capacidade: tentar uma vez de novo, sem loop.

## Screenshots

- Capturas da loja: ainda sao as da 1.5.0. As capturas novas da 1.6.0 estao em `prints/v1.6.0/` e não foram enviadas.
- Capturas corrigidas geradas em `1242 x 2688 px`:
  - `refs/photo_4981107340111188027_y_1242x2688.jpg`
  - `refs/photo_4981107340111188028_y_1242x2688.jpg`
  - `refs/photo_4981107340111188029_y_1242x2688.jpg`
- Foram enviadas via App Store Connect API para a app correta, no conjunto `APP_IPHONE_65`:
  - Screenshot set ID: `ec9a9089-0a01-4b47-bd1d-f6f2b6c8144a`
  - Estado `COMPLETE` dos tres itens (não verificado nesta atualizacao).

## Assinatura Apple

Os dados de assinatura Apple ficam somente nos secrets do GitHub Actions e nos
arquivos locais ignorados pelo Git. Identificadores, caminhos de chaves,
certificados e UUIDs não devem ser documentados neste arquivo.

Consulte `docs/GITHUB_ACTIONS.md` para os nomes dos secrets necessários.

## Arquivos importantes

- `.github/workflows/android.yml`: workflow Android (push na `main` e pull request).
- `.github/workflows/android-release.yml`: workflow Android de release (workflow_dispatch).
- `.github/workflows/ios.yml`: build de simulador.
- `.github/workflows/ios-release.yml`: archive, exportacao e upload TestFlight.
- `.github/workflows/ios-screenshots.yml`: capturas de tela.
- `.github/workflows/app-store-review.yml`: inspect, prepare e submit na App Store Connect.
- `tools/app_store_connect.py`: operacoes da App Store Connect API usadas por `app-store-review.yml`.
- `iosApp/project.yml`: XcodeGen, bundle ID, recursos e assinatura.
- `iosApp/ExportOptions.plist`: exportacao App Store manual.
- `iosApp/Info.plist`: metadata declarada do app.
- `iosApp/Resources/Assets.xcassets/AppIcon.appiconset/`: icones do app.
- `iosApp/Resources/`: catalogo, textos, imagens e PrivacyInfo.
- `iosApp/Resources/Universe/`: conteudo JSON do Universo Machado, carregado por `UniverseContent.load()`.
- `docs/APP_STORE_METADATA_PTBR.md`: metadados pt-BR da loja.
- `docs/ACCESSIBILITY_AUDIT.md`: auditoria de contraste e acessibilidade.
- `docs/UNIVERSE_REVIEW_NOTES.md`: notas de revisao do Universo Machado.
- `store/whats_new_1.6.0_pt-BR.txt`: texto de novidades da 1.6.0.

## Solucoes aplicadas no workflow

- Criacao de certificado iOS Distribution via App Store Connect API: não verificado. O workflow atual decodifica o certificado da variavel `APPLE_DISTRIBUTION_CERT` (base64).
- Criacao de provisioning profile App Store via API: não verificado.
- Keychain temporario no runner macOS (`security create-keychain`).
- Importacao separada de certificado `.cer` e chave privada (`security import`).
- Assinatura manual com `Apple Distribution`.
- Compilacao explicita do `Assets.xcassets` com `actool` (em `iosApp/project.yml`).
- Script `Prepare App Store icon metadata` (em `iosApp/project.yml`) para garantir `CFBundleIconName`, `CFBundleIcons` e icon 120x120.
- Launch screen e orientacoes configuradas para iPhone e iPad (`iosApp/Info.plist`).

## Pendencias de App Store Connect

> Itens herdados da versao 1.0; não confirmados no App Store Connect nesta atualizacao.

1. Classificacao etaria: não confirmada. O primeiro PATCH falhou porque `gambling` e `healthOrWellnessTopics` sao booleanos e `kidsAgeBand` aceita apenas faixas infantis.
2. Categoria primaria: não confirmada. Categoria planejada: `BOOKS`.
3. URL da politica de privacidade da localizacao `pt-BR`: não confirmada (aparecia como nula na API). Usar o site publico de privacidade.
4. Conformidade de exportacao: não confirmada. A chave `ITSAppUsesNonExemptEncryption` = `false` ja esta no `iosApp/Info.plist`.

## Pendencias abertas (2026-12-26)

1. Capturas de tela da loja: ainda sao as da 1.5.0. As da 1.6.0 estao em `prints/v1.6.0/` e não foram enviadas.
2. Repositorio sem arquivo `LICENSE` (decisao do dono).
3. Universo Machado ampliado (1.6.0) ainda não portado para o Android, que mantem o Universo antigo.
4. Android: uma branch esta sendo ajustada para reimportar os textos corrigidos em instalacoes existentes (flag `seeded_v2` -> versao de conteudo). Em andamento.
5. Aviso do SDK iOS 27 em abril de 2027.
6. Sugestoes de retencao ainda não feitas: sequencias de leitura, compartilhar citacao como imagem, canal de feedback, filtros de busca, modo estudo, tema de alto contraste, fonte para dislexia.
7. Fatos de baixa certeza do Universo a revisar em `docs/UNIVERSE_REVIEW_NOTES.md` (datas 1855/1856/1873/1904, Itaguai, Barbacena, entre outros).

## Atualização 1.1

- Versao publicada (`READY_FOR_SALE`).
- Paridade iOS com o produto Android: Home editorial, capas, busca integral, progresso, favoritos, citações, temas, leitor paginado e Universo Machado. Verificado no codigo: busca, favoritos, citações e Universo; os demais itens não verificados.
- Build planejado: `1.1 (22)`. Build publicado: não verificado.
- O workflow de release executa XCTest e envia ao TestFlight. Validacao de recursos visuais no IPA: não verificado.

## Atualização 1.6.0

- Versao 1.6.0 (build 26) aprovada e publicada em 2026-12-26.
- Universo Machado ampliado: 107 personagens (58 de romances e 49 de contos), guias de 30 obras, 8 percursos de leitura e mundo machadiano com 30 eventos de linha do tempo, 12 lugares e 15 temas.
- Conteudo do Universo em JSON data-driven em `iosApp/Resources/Universe/`, carregado por `UniverseContent.load()`.
- Correcao do capitulo "Indice" duplicado e da ordem de capitulos em 9 obras.
- Ajuste da velocidade da narracao.
- Melhorias de contraste e acessibilidade (ver `docs/ACCESSIBILITY_AUDIT.md`).

## Conteudo do app

- Aplicativo offline: não verificado.
- 30 obras integrais de Machado de Assis (`iosApp/Resources/catalog.json` tem 30 entradas).
- Busca textual, favoritos, citações, Universo Machado e narracao local em pt-BR (`iosApp/Sources/SpeechReader.swift`). Leitor paginado: não verificado.
- Sem tracking (`NSPrivacyTracking` = `false`). Nenhum SDK de anuncios, login ou sincronizacao foi encontrado no codigo iOS.
- Fontes documentadas no app: Wikisource PT.

## Historico recente de commits

Ultimos 6 commits em 2026-12-26:

- `9f122cb` Merge pull request #3 from socialbot114-cell/fix/app-store-encryption-declaration
- `08d304d` Declare encryption on build and reuse draft review submission
- `e19ae1b` Merge pull request #1 from socialbot114-cell/feature/universo-machadiano-acessibilidade
- `856980e` Add App Store Connect review workflow and 1.6.0 release notes
- `377d4d8` Release iOS as 1.6.0 (26)
- `081a558` Bump iOS build to 1.5.0 (26)
