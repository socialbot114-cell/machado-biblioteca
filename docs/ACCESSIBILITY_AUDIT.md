# Auditoria de acessibilidade e contraste: app iOS

Aplicativo: Machado de Assis | Biblioteca (SwiftUI, iOS 17+)

- Data da auditoria: 2026-12-24
- Versão auditada: 1.5.0, build 25 (`iosApp/project.yml:75-76`)
- Referência de código: commit `3ed870b`, branch `design/ios-screenshots-polish`
- Escopo: `iosApp/Sources/ContentView.swift`, `LibraryViewModel.swift`, `SpeechReader.swift`, `MachadoBibliotecaApp.swift`, `iosApp/Info.plist`, `iosApp/project.yml` e as imagens `iosApp/Resources/Images/hero_*`.

**Natureza da auditoria.** Análise estática: leitura do código e cálculo de contraste. Não foi executada no simulador, porque o ambiente de auditoria é Linux e não tem Xcode. Os achados marcados como "inferido do código" devem ser confirmados no simulador (Aparência escura, Dynamic Type, VoiceOver, Accessibility Inspector) antes de corrigir.

---

## 1. Resumo: cinco achados mais graves

1. **O modo escuro do sistema torna o texto ilegível.** Os fundos são creme fixos (`ContentView.swift:22-23`), mas o código não força esquema claro (não há `preferredColorScheme` nem `UIUserInterfaceStyle`; ver `ContentView.swift:8-16` e `iosApp/Info.plist`). Textos sem cor explícita herdam o primário, que é branco no escuro: 1,09:1 sobre o canvas (C09) e 1,24:1 sobre os cartões (P05). Inferido do código.
2. **Dourado em texto pequeno sobre creme.** `MachadoStyle.gold` (`ContentView.swift:21`) é usado em rótulos, números de capítulo, anos da linha do tempo e títulos de seção. Razão 2,71:1 (C02, C03): falha em qualquer nível de texto.
3. **Controles do leitor sem rótulo para VoiceOver.** O projeto inteiro não tem nenhum `accessibilityLabel`. "A−" e "A+" (`ContentView.swift:323-324`), os menus de tema e narração (`:325-333`), a barra de progresso (`:319`) e o índice (`:340`) são anunciados sem contexto.
4. **Temas do leitor com contraste insuficiente.** No tema Escuro, o título do capítulo verde tem 1,45:1 (`ContentView.swift:296`, R10) e o tint verde dos controles tem 1,45:1 (R13). No tema Claro com sistema escuro, a tinta fica sobre preto: 1,45:1 (`:278-279`, R02).
5. **Título do herói ilegível nos pixels mais claros.** Medido nas imagens reais, o título branco sobre o gradiente (`ContentView.swift:114`) tem pior pixel de 2,84:1 (`hero_bras_cubas.jpg`); nessa mesma imagem, o pior 5% dos pixels já fica em 4,36:1. O gradiente proposto na seção 3.3 leva o pior pixel a 7,8:1.

---

## 2. Método de contraste

- Fórmula WCAG 2.1: luminância relativa sRGB linearizada; razão `(L_maior + 0,05) / (L_menor + 0,05)`.
- Limiares: texto normal 4,5:1 (AA) e 7:1 (AAA). Texto grande (18 pt regular ou 14 pt negrito) e ícones/componentes gráficos: 3:1 (AA) e 4,5:1 (AAA para texto grande).
- Classificação pelo estilo usado: `.headline` (17 pt negrito) e `.title3.bold()` são texto grande; `.caption`, `.caption.bold()`, `.subheadline` e `.footnote` são texto normal.
- Cores semânticas do sistema são aproximações (não são os valores exatos do iOS):
  - `.secondary`: `#6C6C70` no claro e `#8E8E93` no escuro.
  - `.tertiary`: 30% de `(60,60,67)` no claro e 30% de `(235,235,245)` no escuro, sobre o fundo real.
  - `.orange`: `#FF9500` no claro e `#FF9F0A` no escuro.
  - Primário: preto no claro e branco no escuro.
  - Aba não selecionada: aproximada por `#8E8E93`.
- Fundos do leitor: Claro = `Color(.systemBackground)` (`ContentView.swift:278`; branco no claro e preto no escuro); Sépia = `(0.94, 0.89, 0.80)`; Escuro = `(0.10, 0.09, 0.08)`.
- Cálculo feito com Python 3 (script auxiliar fora do repositório). Núcleo reproduzível:

```python
def lin(c): return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
def lum(rgb): r, g, b = map(lin, rgb); return 0.2126 * r + 0.7152 * g + 0.0722 * b
def ratio(fg, bg):
    a, b = sorted([lum(fg), lum(bg)], reverse=True)
    return (a + 0.05) / (b + 0.05)
```

---

## 3. Contraste (tarefa a)

### 3.1 Combinações texto/fundo realmente usadas

Legenda: "Sim" = passa; "NÃO" = falha. Das 36 combinações, 21 falham AA.

| ID | Combinação | Razão | Tipo | AA | AAA | Origem (arquivo:linha) |
|---|---|---|---|---|---|---|
| C01 | Verde sobre canvas (títulos, captions) | 11,28:1 | texto normal | Sim | Sim | ContentView.swift:38,184,251,601 |
| C02 | Dourado sobre canvas (caption bold / labels) | 2,71:1 | texto normal | NÃO | NÃO | ContentView.swift:243,359,369,390,626,647,673 |
| C03 | Dourado sobre canvas (headline bold, anos da linha do tempo) | 2,71:1 | texto grande | NÃO | NÃO | ContentView.swift:369 |
| C04 | Cinza secundário claro sobre canvas | 4,78:1 | texto normal | Sim | NÃO | ContentView.swift:39,149,177,220,361,413,425,553 |
| C05 | Cinza secundário escuro sobre canvas (sistema escuro) | 2,98:1 | texto normal | NÃO | NÃO | mesmos usos de `.secondary` com sistema escuro |
| C06 | Laranja (`.orange`) sobre canvas, modo claro | 2,01:1 | texto normal | NÃO | NÃO | ContentView.swift:392 |
| C07 | Laranja (`.orange`) sobre canvas, modo escuro | 1,88:1 | texto normal | NÃO | NÃO | ContentView.swift:392 |
| C08 | Primário preto sobre canvas | 19,21:1 | texto normal | Sim | Sim | ContentView.swift:218,443,450,552 (sem `foregroundStyle`) |
| C09 | Primário BRANCO (sistema escuro) sobre canvas | 1,09:1 | texto normal | NÃO | NÃO | ContentView.swift:218,443,450,552 (sem `foregroundStyle`) |
| C11 | Chevron terciário claro sobre canvas (ícone decorativo) | 1,71:1 | não-texto | NÃO | NÃO | ContentView.swift:557 |
| C12 | Chevron terciário escuro sobre canvas (ícone decorativo) | 1,02:1 | não-texto | NÃO | NÃO | ContentView.swift:557 |
| C13 | Aba não selecionada (aproximação) sobre canvas | 2,98:1 | não-texto | NÃO | NÃO | ContentView.swift:8-15 |
| P01 | Verde sobre paper (chip não selecionado, subheadline bold) | 9,94:1 | texto grande | Sim | Sim | ContentView.swift:615-616 |
| P02 | Cinza secundário claro sobre paper (WorkRow) | 4,22:1 | texto normal | NÃO | NÃO | ContentView.swift:487 |
| P03 | Cinza secundário escuro sobre paper (sistema escuro) | 2,63:1 | texto normal | NÃO | NÃO | ContentView.swift:487 |
| P04 | Primário preto sobre paper (título WorkRow, busca) | 16,93:1 | texto grande | Sim | Sim | ContentView.swift:47,486 |
| P05 | Primário BRANCO (sistema escuro) sobre paper | 1,24:1 | texto grande | NÃO | NÃO | ContentView.swift:47,486 |
| P06 | Dourado sobre paper (barra de progresso) | 2,39:1 | não-texto | NÃO | NÃO | ContentView.swift:488 |
| B01 | Branco sobre verde (chip selecionado, botão prominente) | 12,33:1 | texto normal | Sim | Sim | ContentView.swift:68-71,224-226,570,615-616 |
| R00 | Cinza secundário claro sobre Claro (sistema claro) | 5,23:1 | texto normal | Sim | NÃO | ContentView.swift:321 |
| R01 | Tinta sobre Claro (sistema claro) | 14,51:1 | texto normal | Sim | Sim | ContentView.swift:278-279,299 |
| R02 | Tinta sobre Claro com sistema ESCURO (fundo preto) | 1,45:1 | texto normal | NÃO | NÃO | ContentView.swift:278-279,299 |
| R03 | Verde (título do capítulo) sobre Claro, sistema claro | 12,33:1 | texto normal | Sim | Sim | ContentView.swift:296 |
| R04 | Verde (título do capítulo) sobre Claro com sistema ESCURO | 1,70:1 | texto normal | NÃO | NÃO | ContentView.swift:296 |
| R05 | Tinta sobre Sépia | 11,44:1 | texto normal | Sim | Sim | ContentView.swift:279,299 |
| R06 | Verde (título do capítulo) sobre Sépia | 9,72:1 | texto normal | Sim | Sim | ContentView.swift:296 |
| R07 | Cinza secundário claro sobre Sépia ("Página x de y") | 4,12:1 | texto normal | NÃO | NÃO | ContentView.swift:321 |
| R08 | Primário BRANCO (sistema escuro) sobre Sépia ("Texto indisponível") | 1,27:1 | texto normal | NÃO | NÃO | ContentView.swift:288 |
| R09 | Branco 90% sobre Escuro (texto do leitor) | 14,56:1 | texto normal | Sim | Sim | ContentView.swift:279 |
| R10 | Verde (título do capítulo) sobre Escuro | 1,45:1 | texto normal | NÃO | NÃO | ContentView.swift:296 |
| R11 | Cinza secundário claro sobre Escuro (sistema claro) | 3,42:1 | texto normal | NÃO | NÃO | ContentView.swift:321 |
| R12 | Cinza secundário escuro sobre Escuro (sistema escuro) | 5,48:1 | texto normal | Sim | NÃO | ContentView.swift:321 |
| R13 | Tint verde (A−/A+, ícones de menu) sobre Escuro | 1,45:1 | não-texto | NÃO | NÃO | ContentView.swift:323-327,333 |
| R14 | Dourado (barra de progresso) sobre Escuro | 6,03:1 | não-texto | Sim | Sim | ContentView.swift:319 |
| R15 | Tint verde ("Fechar", índice) sobre barra escura (sistema escuro) | 1,70:1 | não-texto | NÃO | NÃO | ContentView.swift:340 |
| R16 | Tint verde (Anterior/Próximo) sobre Sépia | 9,72:1 | não-texto | Sim | Sim | ContentView.swift:309 |

Observações sobre a tabela:

- As linhas C05, C11, C12 e C13 dependem das aproximações de `.secondary`, `.tertiary` e aba não selecionada. Confirmar no simulador.
- P01 e P04 são classificadas como texto grande porque usam negrito igual ou superior a 14 pt.
- Os fundos do leitor dependem do esquema do sistema, porque `Color(.systemBackground)` muda com ele (R02 e R04).

### 3.2 Cores substitutas (verificadas com o mesmo cálculo)

A identidade é mantida: o verde e o dourado conservam a tonalidade (matiz ~168° para o verde, ~40° para o dourado). Os valores abaixo são os que devem entrar no Swift, com duas casas decimais, e os números já são os calculados com essas casas.

| Código | Uso | Atual | Substituta (Swift) | Razão medida | Onde aplicar |
|---|---|---|---|---|---|
| G1 | Dourado para texto e barras de progresso | `gold` (2,71:1 sobre canvas) | `Color(red: 0.48, green: 0.39, blue: 0.21)` | 5,21:1 canvas; 4,59:1 paper | `ContentView.swift:21` e usos em 243, 319, 359, 369, 390, 488, 626, 647, 673 |
| G2 | Laranja de alerta | `.orange` (2,01:1) | `Color(red: 0.62, green: 0.36, blue: 0.00)` | 4,83:1 canvas | `ContentView.swift:392` |
| G3 | Verde claro para título e tint no tema Escuro | verde (1,45:1) | `Color(red: 0.50, green: 0.60, blue: 0.58)` | 5,87:1 sobre fundo Escuro; 6,89:1 sobre preto | `ContentView.swift:296`, 309, 323-327, 333, 340 (quando `theme == .dark`) |
| G4 | Texto secundário ("Página x de y") no Escuro | `.secondary` claro (3,42:1) | `Color(red: 0.60, green: 0.60, blue: 0.60)` | 6,27:1 sobre Escuro | `ContentView.swift:321` |
| G5 | Texto secundário no Sépia | `.secondary` claro (4,12:1) | `Color(red: 0.40, green: 0.36, blue: 0.32)` | 5,16:1 sobre Sépia | `ContentView.swift:321` |
| G6 | Texto secundário em cartões (paper) | `.secondary` claro (4,22:1) | `Color(red: 0.40, green: 0.40, blue: 0.42)` | 4,60:1 paper; 5,22:1 canvas | `ContentView.swift:487` (WorkRow, sobre paper) |
| G14 | Capa com #B39255 (texto branco) | 2,93:1 | `#8C7242` = `Color(red: 0.55, green: 0.45, blue: 0.26)` | 4,53:1 com texto branco | `LibraryViewModel.swift:58` (paleta de capa) |

Substitutas para um modo escuro do app (só se o time decidir suportar o escuro; ver backlog A1 e B9):

| Código | Uso | Substituta | Razão medida |
|---|---|---|---|
| G7 | Canvas escuro | `Color(red: 0.11, green: 0.10, blue: 0.09)` | base |
| G8 | Cartão escuro (paper) | `Color(red: 0.19, green: 0.17, blue: 0.15)` | base |
| G9 | Verde para texto no escuro | `Color(red: 0.50, green: 0.60, blue: 0.58)` | 5,72:1 canvas escuro; 4,57:1 cartão escuro |
| G10 | Dourado para texto no escuro | `gold` original | 5,88:1 canvas escuro; 4,70:1 cartão escuro |
| G11 | Texto secundário no escuro | `Color(red: 0.72, green: 0.72, blue: 0.72)` | 8,75:1 canvas escuro; 6,99:1 cartão escuro |
| G12 | Texto primário no escuro | branco | 17,42:1 canvas escuro; 13,94:1 cartão escuro |

Substitutas para um tema de alto contraste (ver seção 6.4):

| Código | Par | Razão |
|---|---|---|
| G15 | Preto sobre branco | 21,00:1 |
| G16 | Verde `(0.09, 0.23, 0.20)` sobre branco | 12,33:1 |
| G17 | Branco sobre preto | 21,00:1 |
| G18 | Dourado claro `Color(red: 1.00, green: 0.85, blue: 0.45)` sobre preto | 15,40:1 |

Exemplo de aplicação (dourado de texto):

```swift
// Dourado para texto sobre creme (AA: 5,21:1 canvas; 4,59:1 paper)
static let goldText = Color(red: 0.48, green: 0.39, blue: 0.21)
```

### 3.3 Título do herói (texto branco sobre gradiente)

Medição feita sobre os pixels reais de `iosApp/Resources/Images/hero_*.jpg` (1280×720), escalados para preencher o cartão de 361×205 pt (`scaledToFill`). As coordenadas do texto (título entre 138 e 163 pt; subtítulo entre 167 e 187 pt; margem de 18 pt) foram estimadas a partir do layout do código, não medidas num aparelho. Foi usado o percentil 5 (o pior 5% dos pixels) e o pior pixel.

| Imagem | Faixa | Gradiente atual: p5 / pior pixel | Gradiente proposto: p5 / pior pixel |
|---|---|---|---|
| hero_dom | Título branco (texto grande) | 4,67 / 2,88 | 10,75 / 7,92 |
| hero_quincas | Título branco | 6,93 / 3,19 | 13,27 / 8,49 |
| hero_bras_cubas | Título branco | 4,36 / 2,84 | 10,33 / 7,84 |
| hero_literatura | Título único | 8,74 / 3,66 | 14,92 / 9,33 |
| hero_dom | Subtítulo (branco 85%) | 7,35 / 4,90 | 11,44 / 6,28 |
| hero_quincas | Subtítulo (branco 85%) | 6,49 / 4,45 | 10,84 / 6,69 |
| hero_bras_cubas | Subtítulo (branco 85%) | 9,07 / 4,24 | 12,43 / 6,22 |

Leitura dos números: o gradiente atual (`ContentView.swift:114`, `.clear` no centro até `.black.opacity(0.8)` na base) tem, no título, p5 entre 4,36 e 8,74 (passa em 3:1 para 95% dos pixels), mas o pior pixel fica entre 2,84 e 3,66 nas quatro imagens, abaixo de 3:1. No subtítulo, o p5 passa em 4,5:1 nas três imagens, mas o pior pixel fica abaixo de 4,5:1 em duas delas (4,45 e 4,24). A proposta passa com folga em todas as imagens e nos dois casos.

Correção proposta (gradiente e subtítulo):

```swift
LinearGradient(stops: [
    .init(color: .clear, location: 0.40),
    .init(color: .black.opacity(0.55), location: 0.60),
    .init(color: .black.opacity(0.90), location: 1.00)
], startPoint: .top, endPoint: .bottom)
```

Além disso, `ContentView.swift:117` usa `.white.opacity(0.85)`; com o gradiente proposto, `.white` pleno é recomendado. O subtítulo com 85% já passa com mínimo de 6,22:1.

### 3.4 Capas (texto branco sobre paletas)

As capas são decorativas e estão ocultas para VoiceOver (`ContentView.swift:531`), mas o texto (monograma, título e categoria, `:508-523`) é visível. Razão mínima entre as duas pontas de cada paleta, texto branco (`:502`, `WorkSummary.coverPalettes` em `LibraryViewModel.swift:54-59`):

| Paleta | Razão mínima | Situação |
|---|---|---|
| #173B32 / #315E50 | 7,37:1 | Passa |
| #3A2921 / #704B37 | 7,63:1 | Passa |
| #5B3C56 / #8A5D78 | 5,36:1 | Passa |
| #8A642E / #B39255 | 2,93:1 | Falha na ponta #B39255 (G14 corrige) |

### 3.5 Causa principal do modo escuro

- O app não força esquema claro. Não há `preferredColorScheme`, `colorScheme` nem `UIUserInterfaceStyle` no código (`ContentView.swift:8-16`, `iosApp/Info.plist`).
- Os fundos são fixos: `MachadoStyle.canvas` e `paper` (`ContentView.swift:22-23`), aplicados em `background` e `toolbarBackground` (por exemplo `:77`, `:82`, `:158`, `:162`, `:193`, `:199`, `:374`, `:377`, `:398`, `:428`, `:432`).
- Textos sem `foregroundStyle` herdam o primário, que vira branco no modo escuro. Exemplos: `ContentView.swift:218`, `:443`, `:450`, `:486`, `:552`, e os títulos de navegação das telas sobre canvas (`:78`, `:160`, `:196`, `:375`, `:430`).
- Resultado (inferido do código): texto branco sobre creme e sobre cartão creme. Os cálculos estão em C09, P05 e nas linhas de títulos de navegação.

Duas saídas, em ordem de esforço:

1. **Correção rápida (P0, esforço P):** forçar o esquema claro no app inteiro e, no leitor, depender do tema. Exemplo:

```swift
// ContentView.swift, após .toolbarBackground(...) em body
.preferredColorScheme(.light)

// ReaderView, na raiz (NavigationStack)
.preferredColorScheme(library.theme == .dark ? .dark : .light)
```

   Com o esquema claro forçado, `.secondary` volta ao valor claro (4,22:1 no cartão). Por isso G6 continua necessário. Verificar no simulador que `preferredColorScheme` alcança o `fullScreenCover` do leitor.

2. **Suporte real ao escuro (P1, esforço M):** usar as cores G7 a G12 e aplicá-las por esquema, em vez de fixar o creme.

---

## 4. Dynamic Type (tarefa b)

Pontos positivos: a maioria dos textos usa estilos semânticos (`.body`, `.headline`, `.caption`, `.subheadline`), que escalam (por exemplo `ContentView.swift:39`, `:149`, `:218`, `:627`, `:640`). A busca de conteúdo do leitor usa `.system(.body, design: .serif)` (`:627`, `:640`).

Achados com tamanho fixo ou altura fixa:

| Arquivo:linha | Achado | Correção sugerida |
|---|---|---|
| `ContentView.swift:300` | `.font(.system(size: library.fontSize, design: .serif))`: tamanho fixo ajustado por A−/A+ (faixa 14 a 30 pt, `LibraryViewModel.swift:187`). Não acompanha o Dynamic Type do sistema. | `@ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1` e `.font(.system(size: library.fontSize * scale, design: .serif))` |
| `ContentView.swift:108` | `.frame(height: 205)` no carrossel do herói. Título `title3.bold` e subtítulo sem altura livre. Em tamanhos de acessibilidade, o texto deve estourar ou ser cortado (inferido). | `.frame(minHeight: 205)` e deixar o cartão crescer |
| `ContentView.swift:369` | `Text(String(event.year)).frame(width: 48)`: ano em fonte grande pode quebrar ou cortar. | Remover o `frame(width:)` fixo ou usar `minWidth` com `.fixedSize(horizontal: true, vertical: false)` |
| `ContentView.swift:449-450` | Capa 126×176 e título com `lineLimit(2)`. Em tamanhos grandes o título pode ser truncado. | Aumentar a altura mínima ou remover o limite de linhas no cartão |
| `ContentView.swift:554` | Resumo do personagem com `lineLimit(2)`. O texto completo aparece no detalhe (`:391`). | Aceitável; considerar limite maior em tamanhos grandes |
| `ContentView.swift:185` | Trecho da busca com `lineLimit(3)` | Aceitável: o trecho completo abre no leitor |
| `ContentView.swift:215`, `:484`, `:506-523` | Capas com fontes fixas (`.system(size: 7/8/10/16/23)`) e altura fixa. São decorativas e ocultas (`:531`). | Baixo impacto; não corrigir antes do restante |
| `ContentView.swift:36` | Logo 48×48 fixo ao lado de texto que cresce | Aceitável: é imagem |
| `ContentView.swift:358`, `:388`, `:550`, `:568` | Imagens com altura ou largura fixas e sem texto sobreposto | Aceitável |

---

## 5. VoiceOver (tarefa c)

Contagem no código: `accessibilityLabel` = 0 ocorrências; `accessibilityHint` = 0; `accessibilityElement(children:)` = 1 (`ContentView.swift:42`); `accessibilityHidden(true)` = 1 (`:531`); `accessibilityAddTraits` = 0; `accessibilityValue` = 0.

Pontos positivos: as abas usam `Label` (`ContentView.swift:9-12`), a busca na Home usa `Label` (`:46-51`), e as capas estão ocultas (`:531`).

| # | Arquivo:linha | Achado | Correção sugerida |
|---|---|---|---|
| 1 | `ContentView.swift:323-324` | "A−" e "A+" são lidos como "A menos" e "A mais", sem contexto | `Button { ... } label: { Text("A−") }.accessibilityLabel("Diminuir fonte")` (e "Aumentar fonte") |
| 2 | `ContentView.swift:325-327` | Menu de tema só com `Image(systemName: "textformat")` | `Image(systemName: "textformat").accessibilityLabel("Tema de leitura")` |
| 3 | `ContentView.swift:328-333` | Menu de narração troca o ícone (alto-falante ou pausa) sem rótulo | `.accessibilityLabel(speech.isSpeaking ? "Narração em andamento" : "Narração")` |
| 4 | `ContentView.swift:319` | `ProgressView` sem rótulo nem valor | `.accessibilityLabel("Progresso da leitura").accessibilityValue("Página \(pageIndex + 1) de \(pages.count)")` |
| 5 | `ContentView.swift:309` | "‹ Anterior" e "Próximo ›" são lidos com os símbolos | `.accessibilityLabel("Capítulo anterior")` e `.accessibilityLabel("Próximo capítulo")` |
| 6 | `ContentView.swift:340` | Ícone `list.bullet` do índice sem rótulo | `Image(systemName: "list.bullet").accessibilityLabel("Índice de capítulos")` |
| 7 | `ContentView.swift:111-122` (`heroCard`) | Imagem e textos são elementos separados; o cartão não é anunciado como botão | `.accessibilityElement(children: .combine).accessibilityAddTraits(.isButton)` no `heroCard`, com `BundledImage` oculta (item 8) |
| 8 | `ContentView.swift:576-594` (`BundledImage`) | Imagens decorativas sem `accessibilityHidden`. Usadas em `:36`, `:113`, `:358`, `:568` | `Image(uiImage: image).resizable().accessibilityHidden(true)` |
| 9 | `ContentView.swift:388`, `:568` | Foto do personagem sem rótulo. O nome aparece logo abaixo (`:389`), então é repetido | `.accessibilityHidden(true)` na foto |
| 10 | `ContentView.swift:369` | Linha do tempo: ano, título, descrição e tipo são quatro elementos | `HStack { ... }.accessibilityElement(children: .combine)` |
| 11 | `ContentView.swift:653-660` (`Metric`) | Valor e rótulo ("2" e "concluídas") são lidos separadamente | `VStack { ... }.accessibilityElement(children: .combine)` |
| 12 | `ContentView.swift:545-560` (`CharacterRow`) | Imagem, nome, obra, resumo e chevron são elementos separados. O chevron (`:557`) é decorativo | `.accessibilityElement(children: .combine)` na linha; `.accessibilityHidden(true)` no chevron |
| 13 | `ContentView.swift:486-488` (`WorkRow`) | Barra de progresso sem rótulo nem valor | `.accessibilityLabel("Progresso").accessibilityValue("\(Int(progress)) por cento")` |
| 14 | `ContentView.swift:611-616` (`FilterChip`) | Estado selecionado não é anunciado | `.accessibilityAddTraits(selected ? .isSelected : [])` |
| 15 | `ContentView.swift:56`, `:601` (`SectionHeader`) | "Ver todos" é só `Text`. Não faz nada, mas parece um botão para quem usa VoiceOver e para quem vê | Remover o texto, ou transformar em `Button` com ação real |
| 16 | `ContentView.swift:296`, `:443`, `:596-603`, `:626` | Títulos de seção não têm traço de cabeçalho, então não aparecem na navegação por cabeçalhos do rotor | `.accessibilityAddTraits(.isHeader)` |
| 17 | `ContentView.swift:450-451` (`WorkSection`) | Título e subtítulo do cartão são elementos separados | `.accessibilityElement(children: .combine)` no cartão |
| 18 | `ContentView.swift:218` | Ano isolado ("1899") sem contexto | `.accessibilityLabel("Ano de publicação \(work.year)")` |
| 19 | `ContentView.swift:36` | Logo dentro de `HStack` combinado (`:42`) | Coberto pelo item 8 |

Verificar também no VoiceOver: a ação de excluir citação (`ContentView.swift:421`, `swipeActions`) deve aparecer no rotor de ações; o menu de contexto do parágrafo (`:304-307`) não é descoberto facilmente por quem usa VoiceOver. Ambos os pontos são inferidos do código e devem ser testados no aparelho.

---

## 6. Outros itens (tarefa d)

### 6.1 Reduzir movimento (Reduce Motion)

- `ContentView.swift:248`: `withAnimation(.easeInOut(duration: 0.2))` ao mostrar ou esconder capítulos. Não respeita Reduce Motion. Impacto baixo (0,2 s).
- Não há `accessibilityReduceMotion` no projeto (zero ocorrências).
- Ponto positivo: o carrossel do herói (`ContentView.swift:96-107`) não tem autoplay (sem timer), então não há movimento automático.
- Correção: `@Environment(\.accessibilityReduceMotion) private var reduceMotion` e `withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { ... }`.

### 6.2 Negrito de texto (Bold Text)

- Não há `@Environment(\.legibilityWeight)` no código. Textos com `.bold()` explícito (`:38`, `:116`) já ficam em negrito.
- Fontes fixas (`:300`, `:506-523`) podem não responder à configuração de Negrito do sistema. Verificar no simulador.
- Sugestão: ler `legibilityWeight` no leitor e aplicar `.weight(.semibold)` ao corpo quando o valor for `.bold`.

### 6.3 Alvo de toque mínimo de 44 pt

Estimativas pelo código (fonte mais padding). Medir com o Accessibility Inspector antes de corrigir.

| Arquivo:linha | Elemento | Altura estimada | Correção |
|---|---|---|---|
| `ContentView.swift:611-616` | `FilterChip` (subheadline bold + padding vertical 8) | ~34 pt | `.frame(minHeight: 44).contentShape(Rectangle())` |
| `ContentView.swift:242-244` | Linha de capítulo (padding vertical 4) | ~30 pt | `.frame(minHeight: 44, alignment: .leading).contentShape(Rectangle())` |
| `ContentView.swift:247-252` | "Ver todos os capítulos" (padding 4) | ~28 pt | `.frame(minHeight: 44)` |
| `ContentView.swift:323-324` | "A−" e "A+" (só texto) | ~22 pt de altura | `.frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())` |
| `ContentView.swift:325-333` | Menus de tema e narração (ícone de 22 a 24 pt) | ~24 pt | `.frame(width: 44, height: 44).contentShape(Rectangle())` no rótulo |
| `ContentView.swift:309` | "‹ Anterior" e "Próximo ›" (`.bordered`) | ~32 pt | `.controlSize(.large)` |
| `ContentView.swift:225-226` | Botão "Começar/Continuar leitura" (padding 14) | ~50 pt | OK |
| `ContentView.swift:229-230` | Botão de favorito (`.bordered`, sem padding explícito) | não estimado | Verificar no simulador |
| `ContentView.swift:340` | Itens da barra do leitor (`toolbar`) | 44 pt (padrão do sistema) | OK |

### 6.4 Tema de alto contraste

Hoje há três temas (`LibraryViewModel.swift:263-267`: `Claro`, `Sépia`, `Escuro`). Sugestão de implementação (não aplicada):

```swift
enum ReaderTheme: String, CaseIterable, Codable {
    case light = "Claro"
    case sepia = "Sépia"
    case dark = "Escuro"
    case highContrast = "Alto contraste"   // fundo #FFFFFF, texto #000000 (21:1)
}
```

- A persistência usa `rawValue` (`LibraryViewModel.swift:103` e `:183`), então os valores antigos continuam válidos.
- É preciso tratar o novo caso em `readerBackground` e `readerForeground` (`ContentView.swift:278-279`). Os menus que percorrem `allCases` (`:326` e `:424`) o incluem sozinhos.
- Cores verificadas: G15 (preto sobre branco, 21:1), G16 (verde sobre branco, 12,33:1), G17 e G18 para a variante escura.
- Complemento: ler `@Environment(\.colorSchemeContrast)` e usar a cor mais forte quando o valor for `.increased`.

### 6.5 Fonte para dislexia (sugestões, não implementadas)

- Oferecer família de fonte no leitor: a atual é `.serif` (`ContentView.swift:300`). Incluir `.default` e `.rounded` não exige licença nova.
- Espaçamento configurável: `lineSpacing(6)` (`:302`) pode ir para 8 a 10 pt; adicionar `tracking(0.3)` ao corpo.
- Manter alinhamento à esquerda (já é assim, `:294`) e evitar texto justificado (não há justificado no código).
- Fonte dedicada (por exemplo OpenDyslexic): empacotar com `Font.custom(_:size:relativeTo:)` para preservar o Dynamic Type. Verificar a licença antes de incluir; isso não foi verificado nesta auditoria.

### 6.6 Narração: velocidade e voz sem controle na interface

- `SpeechReader.swift:11` expõe `rate` e `SpeechReader.swift:55` expõe `chooseVoice`, mas nenhum desses dois é usado em `ContentView.swift` (busca no código). O usuário não consegue mudar velocidade nem voz.
- Sugestão: um `Slider` de velocidade, com limites `AVSpeechUtteranceMinimumSpeechRate` e `AVSpeechUtteranceMaximumSpeechRate`, e um `Picker` com as vozes pt-BR de `voices` (`SpeechReader.swift:21`).

### 6.7 Cores da barra de abas

- O tint verde (`ContentView.swift:14`) cobre a aba selecionada. A aba não selecionada usa a cor padrão do sistema, aproximada em C13 (2,98:1 sobre canvas). Baixa prioridade: o contraste de ícone de navegação do sistema costuma ser aceito, mas confirmar no simulador.

---

## 7. Backlog priorizado (tarefa e)

Legenda de esforço: P = pequeno (até 1 dia), M = médio (2 a 4 dias), G = grande (mais de uma semana).

### P0: bloqueia leitura ou falha de contraste grave

| ID | Item | Arquivo:linha | Esforço | Critério de aceite |
|---|---|---|---|---|
| A1 | Forçar esquema claro no app e no leitor pelo tema (seção 3.5, opção 1) | `ContentView.swift:8-16` e raiz do `ReaderView` (`:281-283`) | P | Com Aparência escura, nenhum texto abaixo de 4,5:1 no simulador |
| A2 | Trocar dourado de texto por G1 (também barras de progresso) | `ContentView.swift:21`, `:243`, `:319`, `:359`, `:369`, `:390`, `:488`, `:626`, `:647`, `:673` | P | C02, C03 e P06 passam |
| A3 | Rótulos de VoiceOver dos controles do leitor | `ContentView.swift:309`, `:319`, `:323-324`, `:325-327`, `:328-333`, `:340` | P | Itens 1 a 6 da seção 5 anunciados corretamente |
| A4 | Leitor: título Escuro (G3), Claro com fundo branco fixo, secundário de Sépia (G5) e de Escuro (G4) | `ContentView.swift:278-279`, `:296`, `:321`, `:323-333` | P | R02, R04, R07, R10, R11, R13 e R15 passam |
| A5 | Herói: gradiente proposto e subtítulo com `.white` pleno | `ContentView.swift:114`, `:117` | P | Pior pixel do título ≥ 7:1 nas 4 imagens |
| A6 | Laranja de alerta (G2) | `ContentView.swift:392` | P | C06 passa |

### P1: importante, próxima versão

| ID | Item | Arquivo:linha | Esforço | Critério de aceite |
|---|---|---|---|---|
| B1 | Texto do leitor acompanhar o Dynamic Type (`@ScaledMetric`) | `ContentView.swift:300` | P | Texto cresce com o tamanho de acessibilidade |
| B2 | Altura livre do carrossel do herói | `ContentView.swift:108` | P | Sem corte em AX5 |
| B3 | Alvos de toque de 44 pt | `ContentView.swift:242-252`, `:309`, `:323-333`, `:611-616` | M | Inspector sem alvo abaixo de 44 pt |
| B4 | Traços de cabeçalho nos títulos de seção | `ContentView.swift:296`, `:443`, `:596-603`, `:626` | P | Rotor lista as seções |
| B5 | Combinar elementos compostos (herói, linha do tempo, Metric, personagem, cartão) | `ContentView.swift:113`, `:369`, `:450-451`, `:545-560`, `:653-660` | P | Cada cartão é um só elemento |
| B6 | Estado selecionado do chip | `ContentView.swift:611-616` | P | VoiceOver anuncia "selecionado" |
| B7 | Progresso anunciado nas listas e no leitor | `ContentView.swift:319`, `:486-488` | P | Valor em porcentagem ou página |
| B8 | Cinza secundário em cartões (G6) | `ContentView.swift:487` | P | P02 passa |
| B9 | Suporte completo ao modo escuro (G7 a G12) | `ContentView.swift:21-24`, `:278-279` e uso de `MachadoStyle` | M | Fundos e textos escuros passam em todas as telas |
| B10 | "Ver todos" sem ação | `ContentView.swift:56`, `:601` | P | Ou some, ou vira botão real |
| B11 | Respeitar Reduce Motion | `ContentView.swift:248` | P | Sem animação com Reduce Motion ligado |
| B12 | Negrito do sistema no leitor (`legibilityWeight`) | `ContentView.swift:300`, `:506-523` | P | Verificado no simulador com Bold Text |

### P2: melhoria

| ID | Item | Arquivo:linha | Esforço | Critério de aceite |
|---|---|---|---|---|
| C1 | Tema de alto contraste | `LibraryViewModel.swift:263-267`, `ContentView.swift:278-279`, `:326` | M | Razão mínima 7:1 no tema |
| C2 | Opções de fonte e espaçamento para dislexia (seção 6.5) | `ContentView.swift:300-302`, `LibraryViewModel.swift:103-104` | M | Preferências persistidas |
| C3 | Controle de velocidade e de voz da narração (seção 6.6) | `SpeechReader.swift:11`, `:55`; `ContentView.swift:329-332` | M | Slider e Picker na UI |
| C4 | Ajuste da paleta de capas (G14) | `LibraryViewModel.swift:54-59` e `ContentView.swift:502` | P | Paletas passam com texto branco |
| C5 | Ocultar imagens decorativas (`BundledImage`) | `ContentView.swift:576-594` | P | Só imagens com função ficam visíveis ao VoiceOver |
| C6 | Contraste da aba não selecionada | `ContentView.swift:8-15` | P | Confirmado no simulador; sem mudança se o sistema já cumprir |

---

## 8. Verificação recomendada no Mac

1. Simulador com Aparência escura e com Aparência clara; conferir cada aba e o leitor nos três temas.
2. Accessibility Inspector: auditoria automática e contraste de cada tela (depois de A1 a A6).
3. VoiceOver: percorrer Home, Biblioteca, Leitor e Minha biblioteca; conferir itens 1 a 19 da seção 5.
4. Dynamic Type nos tamanhos xxxLarge e AX5 (Ajustes > Acessibilidade > Texto Maior).
5. Ajustes > Acessibilidade > Tela: Aumentar contraste, Reduzir movimento, Negrito de texto.
6. Repetir a medição do herói num screenshot real do aparelho, para confirmar as coordenadas estimadas.
