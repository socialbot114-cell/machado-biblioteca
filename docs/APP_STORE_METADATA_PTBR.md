# Metadados para App Store Connect (pt-BR): rascunho

Aplicativo: Machado de Assis | Biblioteca (iOS, bundle `br.com.machadodeassis.biblioteca`)
Versão de referência: 1.5.0, build 25 (`iosApp/project.yml:75-76`)
Data do rascunho: 2026-12-24

**Estado deste documento.** Rascunho para revisão. Não foi possível verificar a página atual do app na App Store nem o que está publicado hoje; por isso nenhum texto abaixo afirma o conteúdo atual da loja. Este arquivo não contém IDs, e-mails, segredos nem dados pessoais.

**Fontes usadas.** Código em `iosApp/Sources` (recursos realmente implementados), `iosApp/Resources/catalog.json` (30 obras: 10 romances e 20 contos), `iosApp/Resources/PrivacyInfo.xcprivacy`, `iosApp/Info.plist`, `README.md` (escopo, que diz "não inclui poesia, teatro, crítica e crônicas"), `iosApp/README.md`, `PROJECT_STATUS.md`, `docs/PRIVACY_POLICY.md` e as páginas em `site/`. O `README.md` da raiz descreve principalmente a versão Android; cada recurso citado abaixo foi conferido no código iOS.

**Limites usados.** Nome 30 caracteres, subtítulo 30, texto promocional 170, palavras-chave 100 (incluindo vírgulas). Contagens feitas com `len()` em Python; conferir no contador do App Store Connect antes de salvar.

---

## 1. Nome e subtítulo

| Campo | Texto recomendado | Caracteres | Limite | Alternativa | Caracteres |
|---|---|---|---|---|---|
| Nome | Machado de Assis: Biblioteca | 28 | 30 | Biblioteca Machado de Assis | 27 |
| Subtítulo | Romances e contos offline | 25 | 30 | Obras integrais offline | 23 |

Notas:

- O nome usa dois-pontos e evita "|" e outros símbolos, que podem ser recusados pela App Store.
- O nome de exibição no aparelho é "Machado de Assis" (`iosApp/Info.plist`, `CFBundleDisplayName`). `PROJECT_STATUS.md` registra o nome "Biblioteca Machado Assis" no App Store Connect em 2026-10-01. Escolher um nome e mantê-lo igual nos dois lugares.
- O subtítulo "Romances e contos offline" descreve o conteúdo real (10 romances e 20 contos).

## 2. Texto promocional (170 caracteres)

```text
30 obras integrais de Machado de Assis para ler sem conexão, com busca no texto, citações e narração em português do Brasil. Sem conta e sem anúncios.
```

Contagem: 150 de 170.

## 3. Palavras-chave (100 caracteres, com vírgulas)

```text
dom casmurro,brás cubas,quincas borba,clássicos,literatura,narração,português,favoritos,citações
```

Contagem: 96 de 100.

Notas:

- Não repetem palavras do nome nem do subtítulo ("machado", "assis", "biblioteca", "romances", "contos", "offline"), para não gastar espaço.
- Não incluir "audiolivro": a narração usa a voz do próprio aparelho, não é um audiolivro.
- Não incluir "poesia", "teatro" ou "crônicas": o app não as tem.

## 4. Descrição completa (pt-BR)

Cada recurso abaixo foi conferido no código. Nada aqui promete funções que não existem (por exemplo, não há sincronização entre aparelhos, nem métrica de tempo de leitura funcionando).

```text
Leia Machado de Assis sem conexão.

O aplicativo reúne 30 obras integrais do autor: 10 romances e 20 contos, como Dom Casmurro, Memórias Póstumas de Brás Cubas, Quincas Borba, Esaú e Jacó, O Alienista e A Cartomante. Os textos ficam dentro do aplicativo, então a leitura funciona sem internet.

LEITOR
• Páginas com ajuste do tamanho da letra
• Três temas de leitura: Claro, Sépia e Escuro
• Índice de capítulos e navegação entre capítulos
• O progresso de cada obra é salvo enquanto você lê

BIBLIOTECA E BUSCA
• Lista de obras por categoria, com filtro por título, descrição e personagens
• Busca no texto integral das obras, por palavra ou trecho (a partir de 3 letras)
• Obras favoritas e personagens favoritos

CITAÇÕES
• Toque e segure um parágrafo para salvar uma citação, com a obra, o capítulo e a posição do parágrafo
• As citações ficam reunidas em Minha biblioteca

UNIVERSO MACHADO
• Personagens com resumo e história completa (com aviso quando o texto revela o enredo)
• Linha do tempo da vida e da obra do autor, de 1839 a 1908

NARRAÇÃO EM VOZ
• Ouça um capítulo ou um trecho em português do Brasil
• Pause, continue e avance ou volte parágrafos
• Usa as vozes instaladas no aparelho: é preciso ter uma voz em português do Brasil disponível

PRIVACIDADE
• Sem conta, sem anúncios e sem rastreamento
• Progresso, favoritos e citações ficam somente neste aparelho

SOBRE O CONTEÚDO
Os textos são transcrições do Wikisource em português, em domínio público (Machado de Assis faleceu em 1908). Cada obra indica sua fonte e a licença dentro do aplicativo. O catálogo cobre romances e contos; não inclui poesia, teatro, crônicas nem crítica do autor.

Requer iOS 17 ou posterior. Compatível com iPhone e iPad.
```

Notas sobre a descrição:

- "Três temas de leitura" vale para o leitor do iOS (`ReaderTheme`, `LibraryViewModel.swift:263-267`).
- "Busca a partir de 3 letras" reflete `ContentView.swift:174`. A busca mostra até 40 trechos por consulta (`LibraryViewModel.swift:205`); não mencionar isso se não couber.
- "Filtro por personagens" vale para a aba Biblioteca (`ContentView.swift:133`). A busca de trechos não procura personagens.
- O app não tem login nem sincronização. Não dizer que o progresso acompanha o usuário entre aparelhos.
- Preço e modelo de cobrança não estão no repositório. Não usar "gratuito" até confirmar no App Store Connect.

## 5. "O que há de novo" para a próxima versão

Use somente os itens que estiverem na build enviada e testados. No código Swift atual (`iosApp/Sources`, `Tests`, `ScreenshotTests`) não há nenhuma ocorrência de "guia" nem de "percurso", e o Universo tem 6 personagens (`LibraryViewModel.swift:240-247`).

Há dados preparados, mas ainda não integrados ao app: a pasta `iosApp/Resources/Universe/` (não rastreada pelo git, criada em 2026-12-24) contém `characters_contos.json` (personagens ampliados), `work_guides.json` (guias de obra) e `reading_paths.json` (percursos de leitura). Nenhum código os carrega ainda. Esses itens só podem ser anunciados depois que forem carregados pelo app e estiverem na build.

```text
Nesta versão [1.5.1 ou 1.6.0, conforme o build]:
• Universo Machado com mais personagens [incluir somente se adicionados]
• Guias de obra com contexto e personagens de cada livro [incluir somente se implementados]
• Percursos de leitura, sequências sugeridas para começar pelo autor [incluir somente se implementados]
• Melhorias de contraste e legibilidade no leitor e nos controles [incluir somente após as correções P0 do documento docs/ACCESSIBILITY_AUDIT.md]
```

## 6. Resposta pública à avaliação (sobre design, cores e contraste)

Texto cordial, sem prazos. Não afirma correções já feitas.

```text
Olá! Obrigado por usar o aplicativo e por apontar pontos de design, cores e contraste. Levamos essa observação a sério. Estamos revisando a paleta e o contraste de textos e controles, com atenção especial ao leitor e ao modo escuro do aparelho, e isso já faz parte do nosso planejamento para as próximas versões.

Se puder, conte-nos qual tela ou situação ficou mais difícil de ler, por exemplo o modo escuro, o tema do leitor ou o tamanho da letra. Essa informação nos ajuda a priorizar as melhorias.

Agradecemos muito a sua contribuição. Equipe Biblioteca Machado de Assis
```

Nota: antes de publicar, confirmar que o texto corresponde ao que o time está de fato fazendo. Não citar datas.

## 7. Checklist antes do envio

- [ ] **Idioma primário pt-BR.** No App Store Connect, confirmar que o idioma principal do app é Português (Brasil). `PROJECT_STATUS.md` registra a localização pt-BR, mas não diz se ela é a principal. Não verificado nesta preparação.
- [ ] **URL da política de privacidade.** Usar a página publicada de `site/privacy.html`, com URL pública e estável. `docs/PRIVACY_POLICY.md` é um rascunho ("para revisão jurídica e publicação em uma URL pública"). Verificar:
  - a URL responde com a página (não verificado aqui);
  - o endereço é estável: um endereço de hospedagem ligado a conta ou nome de repositório quebra se algum deles mudar. Um domínio próprio é mais seguro;
  - o campo está preenchido na localização pt-BR. `PROJECT_STATUS.md` (pendência 3) registrava esse campo como nulo em 2026-10-01.
- [ ] **Textos de privacidade alinhados.** `docs/PRIVACY_POLICY.md` cita "preferências e métricas de leitura", que `site/privacy.html` não cita. Igualar os dois. Além disso, `site/privacy.html` diz que a data da última atualização será informada, mas não há data na página.
- [ ] **URL de suporte.** Usar `site/support.html`. Confirmar que a página está no ar. O contato está nas páginas do site; não foi copiado para este documento.
- [ ] **Rótulos de privacidade.** `iosApp/Resources/PrivacyInfo.xcprivacy` declara `NSPrivacyTracking` como falso e nenhum tipo de dado coletado. A ficha "Privacidade" do App Store Connect deve ser coerente com isso.
- [ ] **Exportação de criptografia.** `iosApp/Info.plist` já declara `ITSAppUsesNonExemptEncryption` como falso. Confirmar a resposta no App Store Connect.
- [ ] **Pendências herdadas.** Classificação etária, categoria primária (planejada: Livros) e demais perguntas finais estão registradas em `PROJECT_STATUS.md` como pendências da 1.0. Confirmar se ainda se aplicam.
- [ ] **Consistência do nome.** Escolher o nome final (seção 1) e alinhar com o App Store Connect e com `CFBundleDisplayName`.
- [ ] **Capturas de tela.** Se as correções de contraste (P0 em `docs/ACCESSIBILITY_AUDIT.md`) mudarem as cores, refazer as capturas antes do envio.

## 8. O que não dizer nos textos

- "Gratuito" ou qualquer preço, até confirmar o modelo de cobrança.
- "Obra completa de Machado de Assis": o catálogo tem romances e contos, sem poesia, teatro, crônicas nem crítica.
- "Sincronização entre aparelhos" ou "nuvem": não existe.
- "Tempo de leitura" como métrica: a métrica "lendo" da aba Minha biblioteca depende de `addReadingMinute()` (`LibraryViewModel.swift:191`), que não é chamado em nenhum lugar do código. Enquanto isso não for corrigido, não anunciar.
- "Busca por personagem" sem qualificação: a busca de trechos procura no texto; o filtro da Biblioteca procura em título, descrição e personagens listados.
- "Contraste melhorado" ou "modo escuro suportado": só depois que as correções forem feitas e verificadas no aparelho.
