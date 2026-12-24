import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var library = LibraryViewModel()

    var body: some View {
        TabView {
            HomeView(library: library).tabItem { Label("Início", systemImage: "house.fill") }
            LibraryView(library: library).tabItem { Label("Biblioteca", systemImage: "books.vertical.fill") }
            UniverseView(library: library).tabItem { Label("Universo", systemImage: "person.3.fill") }
            MyLibraryView(library: library).tabItem { Label("Minha biblioteca", systemImage: "bookmark.fill") }
        }
        .tint(MachadoStyle.green)
        .toolbarBackground(MachadoStyle.canvas, for: .tabBar)
        // Os fundos do app são creme fixos e o texto sem cor explícita herda o primário,
        // que fica branco no modo escuro do sistema. Por isso o app fica sempre no esquema claro.
        // O leitor define o próprio esquema conforme o tema escolhido (ver ReaderView).
        .preferredColorScheme(.light)
    }
}

enum MachadoStyle {
    static let green = Color(red: 0.09, green: 0.23, blue: 0.20)
    /// Dourado decorativo (ícones sobre capas escuras, fundos). Não usar em texto pequeno sobre creme.
    static let gold = Color(red: 0.70, green: 0.57, blue: 0.30)
    /// Dourado para texto e barras de progresso sobre creme/branco (5,21:1 no canvas).
    static let goldText = Color(red: 0.48, green: 0.39, blue: 0.21)
    static let canvas = Color(red: 0.975, green: 0.958, blue: 0.928)
    static let paper = Color(red: 0.94, green: 0.90, blue: 0.84)
    static let ink = Color(red: 0.23, green: 0.14, blue: 0.10)
    /// Texto secundário sobre cartões creme (4,60:1 no paper).
    static let paperSecondary = Color(red: 0.40, green: 0.40, blue: 0.42)
    /// Verde claro para título e controles sobre o fundo escuro do leitor (5,87:1).
    static let readerDarkAccent = Color(red: 0.50, green: 0.60, blue: 0.58)
    /// Texto secundário do leitor no tema Escuro (6,27:1).
    static let readerDarkSecondary = Color(red: 0.60, green: 0.60, blue: 0.60)
    /// Texto secundário do leitor nos temas Claro e Sépia (6,54:1 e 5,16:1).
    static let readerLightSecondary = Color(red: 0.40, green: 0.36, blue: 0.32)
}

private struct HomeView: View {
    @ObservedObject var library: LibraryViewModel
    @State private var showingSearch = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    HStack(spacing: 12) {
                        BundledImage(name: "logo_machado").frame(width: 48, height: 48).clipShape(RoundedRectangle(cornerRadius: 12))
                        VStack(alignment: .leading) {
                            Text("Machado de Assis").font(.title2.bold()).foregroundStyle(MachadoStyle.green)
                            Text("Biblioteca, voz e universo").font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                    .accessibilityElement(children: .combine)

                    HeroCarousel(library: library)

                    Button { showingSearch = true } label: {
                        Label("Buscar obra, personagem ou trecho…", systemImage: "magnifyingglass")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(15)
                            .background(MachadoStyle.paper, in: RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)

                    let active = library.works.filter { library.workProgress($0.id) > 0 && library.workProgress($0.id) < 100 }
                    if !active.isEmpty {
                        SectionHeader(title: "Continue lendo")
                        WorkCarousel(works: Array(active.prefix(6)), library: library)
                    }

                    SectionHeader(title: "Explore a biblioteca", detail: "30 obras offline")
                    ForEach(Array(library.works.map(\.category).uniqued()), id: \.self) { category in
                        WorkSection(title: category, works: library.works.filter { $0.category == category }.prefix(6), library: library)
                    }

                    NavigationLink(destination: LibraryView(library: library)) {
                        Label("Ver toda a biblioteca", systemImage: "arrow.right")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(18)
                            .background(MachadoStyle.green, in: RoundedRectangle(cornerRadius: 18))
                    }
                    .buttonStyle(.plain)
                }
                .padding()
            }
            .background(MachadoStyle.canvas)
            .navigationTitle("Início")
            .sheet(isPresented: $showingSearch) { SearchView(library: library) }
            .overlay { if let error = library.loadError { ResourceErrorView(message: error) } }
        }
        .toolbarBackground(MachadoStyle.canvas, for: .navigationBar)
    }
}

private struct HeroCarousel: View {
    @ObservedObject var library: LibraryViewModel
    // Altura base de 205 pt, que cresce com o Dynamic Type para o texto não ser cortado.
    @ScaledMetric(relativeTo: .title3) private var heroHeight: CGFloat = 205
    private let heroes: [(String, String, String)] = [
        ("hero_dom", "Dom Casmurro", "A dúvida que nunca termina"),
        ("hero_quincas", "Quincas Borba", "A filosofia dos vencedores"),
        ("hero_bras_cubas", "Memórias Póstumas de Brás Cubas", "Memórias de além-túmulo"),
        ("hero_literatura", "", "Entre na literatura de Machado")
    ]

    var body: some View {
        TabView {
            ForEach(heroes, id: \.0) { hero in
                let work = library.works.first { $0.title == hero.1 }
                Group {
                    if let work {
                        NavigationLink(destination: WorkDetailView(work: work, library: library)) { heroCard(hero) }
                    } else { heroCard(hero) }
                }
                .buttonStyle(.plain)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .automatic))
        .frame(height: heroHeight)
    }

    private func heroCard(_ hero: (String, String, String)) -> some View {
        ZStack(alignment: .bottomLeading) {
            BundledImage(name: hero.0).scaledToFill()
            // Gradiente escuro por baixo do texto: o pior pixel do título fica acima de 7:1 nas imagens do herói.
            LinearGradient(stops: [
                .init(color: .clear, location: 0.40),
                .init(color: .black.opacity(0.55), location: 0.60),
                .init(color: .black.opacity(0.90), location: 1.00)
            ], startPoint: .top, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 4) {
                Text(hero.2).font(.title3.bold()).foregroundStyle(.white)
                if !hero.1.isEmpty { Text(hero.1).font(.subheadline).foregroundStyle(.white) }
            }.padding(18)
        }
        .accessibilityElement(children: .combine)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .shadow(color: .black.opacity(0.15), radius: 10, y: 5)
    }
}

private struct LibraryView: View {
    @ObservedObject var library: LibraryViewModel
    @State private var query = ""
    @State private var category = "Todos"

    private var filtered: [WorkSummary] {
        library.works.filter {
            (category == "Todos" || $0.category == category) &&
            (query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) || $0.description.localizedCaseInsensitiveContains(query) || $0.characters.joined().localizedCaseInsensitiveContains(query))
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            FilterChip(title: "Todos", selected: category == "Todos") { category = "Todos" }
                            ForEach(Array(library.works.map(\.category).uniqued()), id: \.self) { item in
                                FilterChip(title: item, selected: category == item) { category = item }
                            }
                        }
                    }
                    Text("\(filtered.count) obras encontradas").font(.subheadline).foregroundStyle(.secondary)
                    ForEach(filtered) { work in
                        NavigationLink(destination: WorkDetailView(work: work, library: library)) {
                            WorkRow(work: work, progress: library.workProgress(work.id))
                        }.buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .background(MachadoStyle.canvas)
            .searchable(text: $query, prompt: "Filtrar obras")
            .navigationTitle("Biblioteca")
        }
        .toolbarBackground(MachadoStyle.canvas, for: .navigationBar)
    }
}

private struct SearchView: View {
    @ObservedObject var library: LibraryViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    var body: some View {
        NavigationStack {
            List {
                if query.trimmingCharacters(in: .whitespacesAndNewlines).count < 3 {
                    Text("Digite ao menos 3 letras para pesquisar no texto integral.").foregroundStyle(.secondary)
                } else if library.searchResults.isEmpty {
                    Text("Nenhum trecho encontrado.").foregroundStyle(.secondary)
                } else {
                    Section("\(library.searchResults.count) ocorrências") {
                        ForEach(library.searchResults) { hit in
                            NavigationLink(destination: WorkDetailView(work: hit.work, library: library)) {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(hit.work.title).font(.headline)
                                    Text(hit.chapterTitle).font(.subheadline).foregroundStyle(MachadoStyle.green)
                                    Text(hit.snippet).font(.callout).lineLimit(3)
                                }.padding(.vertical, 4)
                            }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(MachadoStyle.canvas)
            .searchable(text: $query, prompt: "Buscar palavra ou trecho")
            .onChange(of: query) { _, value in library.searchChanged(value) }
            .navigationTitle("Busca integral")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fechar") { dismiss() } } }
        }
        .toolbarBackground(MachadoStyle.canvas, for: .navigationBar)
    }
}

struct WorkDetailView: View {
    let work: WorkSummary
    @ObservedObject var library: LibraryViewModel
    @State private var document: WorkDocument?
    @State private var showReader = false
    @State private var chapterIndex = 0
    @State private var showingAllChapters = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(work: WorkSummary, library: LibraryViewModel) {
        self.work = work
        self.library = library
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top, spacing: 16) {
                    CoverView(work: work).frame(width: 112, height: 162)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Machado de Assis").font(.headline).foregroundStyle(MachadoStyle.green)
                        Text(String(work.year)).font(.title3).accessibilityLabel("Ano de publicação \(String(work.year))")
                        Text("\(work.category.uppercased()) • \(work.chapters) capítulos").font(.subheadline).foregroundStyle(.secondary)
                        Text("\(work.words.formatted(.number.locale(Locale(identifier: "pt_BR")))) palavras").font(.subheadline).foregroundStyle(.secondary)
                    }
                }
                Button { showReader = true } label: {
                    Label(library.workProgress(work.id) > 0 ? "Continuar leitura" : "Começar a ler", systemImage: "book.fill")
                        .frame(maxWidth: .infinity).padding(14)
                }.buttonStyle(.borderedProminent)
                Button { library.toggleFavorite(work.id) } label: {
                    Label(library.favorites.contains(work.id) ? "Remover dos favoritos" : "Adicionar aos favoritos", systemImage: library.favorites.contains(work.id) ? "star.fill" : "star")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
                .accessibilityHint("Guarda ou retira esta obra dos seus favoritos")

                DetailSection(title: "Sobre a obra", text: work.description)
                if !work.context.isEmpty {
                    ExpandableDetailSection(title: "Contexto", text: work.context)
                }
                if !work.characters.isEmpty {
                    ExpandableDetailSection(title: "Personagens", text: work.characters.joined(separator: " • "))
                }
                if let document {
                    Text("CAPÍTULOS • \(document.chapters.count)").sectionLabel()
                    ForEach(Array(document.chapters.enumerated().prefix(showingAllChapters ? document.chapters.count : 5)), id: \.offset) { index, chapter in
                        Button { chapterIndex = index; showReader = true } label: {
                            HStack {
                                Text("\(index + 1).").foregroundStyle(MachadoStyle.goldText)
                                Text(chapter.title).foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: "chevron.right").foregroundStyle(.secondary).accessibilityHidden(true)
                            }
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                        }.buttonStyle(.plain)
                    }
                    if document.chapters.count > 5 {
                        Button(showingAllChapters ? "Mostrar menos capítulos" : "Ver todos os capítulos") {
                            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { showingAllChapters.toggle() }
                        }
                        .font(.subheadline.bold())
                        .foregroundStyle(MachadoStyle.green)
                        .frame(minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                }
                if let guide = library.guides[work.id] {
                    ReadingGuideSection(guide: guide)
                }
                ExpandableDetailSection(title: "Fonte", text: "Domínio público • Transcrição Wikisource PT (CC BY-SA).")
            }.padding()
        }
        .background(MachadoStyle.canvas)
        .navigationTitle(work.title).navigationBarTitleDisplayMode(.inline)
        .task { document = library.document(for: work) }
        .fullScreenCover(isPresented: $showReader) { ReaderView(work: work, library: library, initialChapter: chapterIndex) }
        .toolbar(.hidden, for: .tabBar)
    }
}

private struct ReaderView: View {
    let work: WorkSummary
    @ObservedObject var library: LibraryViewModel
    let initialChapter: Int
    @Environment(\.dismiss) private var dismiss
    @StateObject private var speech = SpeechReader()
    @State private var document: WorkDocument?
    @State private var chapterIndex = 0
    @State private var pageIndex = 0
    @Environment(\.legibilityWeight) private var legibilityWeight
    // O tamanho escolhido com A−/A+ continua sendo a base; o Dynamic Type do sistema multiplica por cima.
    @ScaledMetric(relativeTo: .body) private var textScale: CGFloat = 1

    private var chapter: DocumentChapter? { document?.chapters[safe: chapterIndex] }
    private var pages: [[String]] { chapter?.paragraphs.chunked(into: 4) ?? [] }

    // Cada tema define fundo e cores de texto fixos, para não depender do modo escuro do sistema.
    private var readerBackground: Color {
        switch library.theme {
        case .light: return .white
        case .sepia: return Color(red: 0.94, green: 0.89, blue: 0.80)
        case .dark: return Color(red: 0.10, green: 0.09, blue: 0.08)
        }
    }
    private var readerForeground: Color { library.theme == .dark ? .white.opacity(0.9) : MachadoStyle.ink }
    private var readerSecondary: Color { library.theme == .dark ? MachadoStyle.readerDarkSecondary : MachadoStyle.readerLightSecondary }
    private var readerAccent: Color { library.theme == .dark ? MachadoStyle.readerDarkAccent : MachadoStyle.green }
    private var readerProgress: Color { library.theme == .dark ? MachadoStyle.gold : MachadoStyle.goldText }
    private var readerScheme: ColorScheme { library.theme == .dark ? .dark : .light }
    private var bodyWeight: Font.Weight { legibilityWeight == .bold ? .semibold : .regular }

    var body: some View {
        NavigationStack {
            ZStack {
                readerBackground.ignoresSafeArea()
                if document == nil {
                    ProgressView("Carregando texto offline…")
                } else if pages.isEmpty {
                    Text("Texto indisponível.").foregroundStyle(readerForeground)
                } else {
                    VStack(spacing: 0) {
                        TabView(selection: $pageIndex) {
                            ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                                ScrollView {
                                    VStack(alignment: .leading, spacing: 18) {
                                        Text(work.title).font(.title.bold()).foregroundStyle(readerForeground)
                                        Text(chapter?.title ?? "").font(.title3.bold()).foregroundStyle(readerAccent).accessibilityAddTraits(.isHeader)
                                        ForEach(Array(page.enumerated()), id: \.offset) { offset, paragraph in
                                            let globalIndex = index * 4 + offset
                                            Text(paragraph)
                                                .font(.system(size: CGFloat(library.fontSize) * textScale, weight: bodyWeight, design: .serif))
                                                .foregroundStyle(readerForeground)
                                                .lineSpacing(6)
                                                .textSelection(.enabled)
                                                .contextMenu {
                                                    Button { saveQuote(paragraph, index: globalIndex) } label: { Label("Salvar citação", systemImage: "quote.opening") }
                                                        .accessibilityHint("Guarda este parágrafo em Minha biblioteca")
                                                    Button { speech.speak([paragraph], startAt: 0) } label: { Label("Ouvir trecho", systemImage: "speaker.wave.2") }
                                                        .accessibilityHint("Narra somente este parágrafo")
                                                }
                                        }
                                        HStack {
                                            Button("‹ Anterior") { moveChapter(-1) }
                                                .disabled(chapterIndex == 0)
                                                .accessibilityLabel("Capítulo anterior")
                                            Spacer()
                                            Button("Próximo ›") { moveChapter(1) }
                                                .disabled(chapterIndex >= (document?.chapters.count ?? 1) - 1)
                                                .accessibilityLabel("Próximo capítulo")
                                        }
                                        .buttonStyle(.bordered)
                                        .controlSize(.large)
                                    }
                                    .padding(.horizontal, 20).padding(.vertical, 24)
                                    .frame(maxWidth: 760, alignment: .leading)
                                    .frame(maxWidth: .infinity, alignment: .top)
                                }
                                .tag(index)
                            }
                        }
                        .tabViewStyle(.page(indexDisplayMode: .never))
                        ProgressView(value: Double(pageIndex + 1), total: Double(max(pages.count, 1)))
                            .tint(readerProgress)
                            .padding(.horizontal)
                            .accessibilityLabel("Progresso da leitura")
                            .accessibilityValue("Página \(pageIndex + 1) de \(pages.count)")
                        HStack {
                            Text("Página \(pageIndex + 1) de \(pages.count)").font(.caption).foregroundStyle(readerSecondary)
                            Spacer()
                            Button { library.setFontSize(library.fontSize - 1) } label: {
                                Text("A−").frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
                            }
                            .accessibilityLabel("Diminuir fonte")
                            .accessibilityHint("Reduz o tamanho do texto")
                            Button { library.setFontSize(library.fontSize + 1) } label: {
                                Text("A+").frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
                            }
                            .accessibilityLabel("Aumentar fonte")
                            .accessibilityHint("Aumenta o tamanho do texto")
                            Menu {
                                ForEach(ReaderTheme.allCases, id: \.self) { theme in Button(theme.rawValue) { library.setTheme(theme) } }
                            } label: {
                                Image(systemName: "textformat").frame(width: 44, height: 44).contentShape(Rectangle())
                            }
                            .accessibilityLabel("Tema de leitura")
                            .accessibilityHint("Escolhe o fundo do texto: Claro, Sépia ou Escuro")
                            Menu {
                                Button { speech.previous() } label: { Label("Parágrafo anterior", systemImage: "backward.fill") }
                                Button { speech.isSpeaking ? speech.pause() : speech.isPaused ? speech.resume() : speech.speak(chapter?.paragraphs ?? []) } label: { Label(speech.isSpeaking ? "Pausar" : "Ouvir capítulo", systemImage: speech.isSpeaking ? "pause.fill" : "play.fill") }
                                Button { speech.next() } label: { Label("Próximo parágrafo", systemImage: "forward.fill") }
                                Button { speech.stop() } label: { Label("Parar", systemImage: "stop.fill") }
                                Picker("Velocidade da narração", selection: Binding(get: { speech.rate }, set: { speech.setRate($0) })) {
                                    ForEach(SpeechReader.speeds) { speed in Text(speed.label).tag(speed.rate) }
                                }
                            } label: {
                                Image(systemName: speech.isSpeaking ? "pause.circle.fill" : "speaker.wave.2.fill").frame(width: 44, height: 44).contentShape(Rectangle())
                            }
                            .accessibilityLabel(speech.isSpeaking ? "Narração em andamento" : "Narração")
                            .accessibilityHint("Abre os controles de narração em voz alta")
                        }.padding(.horizontal, 20).padding(.vertical, 10)
                    }
                    .onChange(of: pageIndex) { _, value in library.saveProgress(workID: work.id, chapter: chapterIndex, page: value, pageCount: pages.count) }
                }
            }
            .navigationTitle(work.title).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fechar") { speech.stop(); dismiss() } }; ToolbarItem(placement: .topBarTrailing) { Menu { if let document { ForEach(Array(document.chapters.enumerated()), id: \.offset) { index, item in Button(item.title) { chapterIndex = index; pageIndex = 0; speech.stop() } } } } label: { Image(systemName: "list.bullet") }.accessibilityLabel("Índice de capítulos") } }
            .task { document = library.document(for: work); chapterIndex = min(initialChapter, max((document?.chapters.count ?? 1) - 1, 0)); pageIndex = 0 }
            .task {
                // Soma 1 minuto de leitura a cada 60 s enquanto o leitor estiver aberto.
                // O SwiftUI cancela esta tarefa quando o leitor fecha, então a contagem para sozinha.
                while !Task.isCancelled {
                    do { try await Task.sleep(for: .seconds(60)) } catch { break }
                    library.addReadingMinute()
                }
            }
            .onDisappear { speech.stop() }
        }
        // Esquema do leitor segue o tema: Escuro usa modo escuro; Claro e Sépia usam o claro.
        .preferredColorScheme(readerScheme)
        .tint(readerAccent)
    }

    private func moveChapter(_ offset: Int) { guard let document else { return }; let next = chapterIndex + offset; guard document.chapters.indices.contains(next) else { return }; chapterIndex = next; pageIndex = 0; speech.stop() }
    private func saveQuote(_ text: String, index: Int) { let quote = Quote(id: "\(work.id)-\(chapterIndex)-\(index)", workID: work.id, workTitle: work.title, chapterTitle: chapter?.title ?? "", paragraphIndex: index, text: text); library.addQuote(quote) }
}

private struct MyLibraryView: View {
    @ObservedObject var library: LibraryViewModel
    private var active: [WorkSummary] { library.works.filter { let value = library.workProgress($0.id); return value > 0 && value < 100 } }
    private var completed: [WorkSummary] { library.works.filter { library.workProgress($0.id) >= 100 } }

    var body: some View {
        NavigationStack {
            List {
                Section { HStack { Metric(value: "\(completed.count)", label: "concluídas"); Metric(value: "\(active.count)", label: "em andamento"); Metric(value: "\(library.quotes.count)", label: "citações") }; HStack { Metric(value: "\(library.favorites.count)", label: "favoritos"); Metric(value: "\(library.readingMinutes)m", label: "lendo") } }
                Section("Continuar lendo") {
                    if active.isEmpty { Text("Você ainda não iniciou uma obra.").foregroundStyle(.secondary) }
                    ForEach(active.prefix(3)) { work in NavigationLink(work.title, destination: WorkDetailView(work: work, library: library)) }
                }
                Section("Favoritos") {
                    ForEach(library.works.filter { library.favorites.contains($0.id) }) { work in NavigationLink(work.title, destination: WorkDetailView(work: work, library: library)) }
                    if library.favorites.isEmpty { Text("Seus favoritos aparecerão aqui.").foregroundStyle(.secondary) }
                }
                Section("Citações salvas") {
                    ForEach(library.quotes) { quote in VStack(alignment: .leading) { Text("“\(quote.text)”").font(.system(.body, design: .serif)); Text("\(quote.workTitle) • \(quote.chapterTitle)").font(.caption).foregroundStyle(MachadoStyle.green) }.swipeActions { Button(role: .destructive) { library.removeQuote(quote) } label: { Label("Excluir", systemImage: "trash") } } }
                    if library.quotes.isEmpty { Text("Toque e segure um parágrafo no leitor para salvar uma citação.").foregroundStyle(.secondary) }
                }
                Section("Tema do leitor") { Picker("Tema", selection: Binding(get: { library.theme }, set: { library.setTheme($0) })) { ForEach(ReaderTheme.allCases, id: \.self) { Text($0.rawValue).tag($0) } }.pickerStyle(.segmented) }
                Section("Privacidade") { Text("Todo o progresso, favoritos e citações ficam somente neste aparelho. O app funciona sem conta, anúncios ou rastreamento.").font(.footnote).foregroundStyle(.secondary) }
            }
            .scrollContentBackground(.hidden)
            .background(MachadoStyle.canvas)
            .listRowBackground(MachadoStyle.canvas)
            .navigationTitle("Minha biblioteca")
        }
        .toolbarBackground(MachadoStyle.canvas, for: .navigationBar)
    }
}

private struct WorkSection: View {
    let title: String
    let works: ArraySlice<WorkSummary>
    @ObservedObject var library: LibraryViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.title3.bold()).accessibilityAddTraits(.isHeader)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(Array(works)) { work in
                        NavigationLink(destination: WorkDetailView(work: work, library: library)) {
                            VStack(alignment: .leading) {
                                CoverView(work: work).frame(width: 126, height: 176)
                                Text(work.title).font(.headline).lineLimit(2)
                                Text("\(String(work.year)) • \(work.category)").font(.caption).foregroundStyle(.secondary)
                            }
                            .accessibilityElement(children: .combine)
                        }.buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

private struct WorkCarousel: View {
    let works: [WorkSummary]
    @ObservedObject var library: LibraryViewModel

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(works) { work in
                    NavigationLink(destination: WorkDetailView(work: work, library: library)) {
                        WorkRow(work: work, progress: library.workProgress(work.id)).frame(width: 280)
                    }.buttonStyle(.plain)
                }
            }
        }
    }
}

private struct WorkRow: View {
    let work: WorkSummary
    let progress: Double

    var body: some View {
        HStack(spacing: 12) {
            CoverView(work: work, compact: true).frame(width: 54, height: 76)
            VStack(alignment: .leading, spacing: 5) {
                Text(work.title).font(.headline)
                Text("\(String(work.year)) • \(work.category)").font(.caption).foregroundStyle(MachadoStyle.paperSecondary)
                ProgressView(value: progress / 100)
                    .tint(MachadoStyle.goldText)
                    .accessibilityLabel("Progresso de leitura")
                    .accessibilityValue("\(Int(progress)) por cento")
            }
        }
        .padding(12)
        .background(MachadoStyle.paper, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }
}

private struct CoverView: View {
    let work: WorkSummary
    var compact = false

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            LinearGradient(colors: work.coverPalette.map(Color.init(hex:)), startPoint: .top, endPoint: .bottom)
            if compact {
                VStack(spacing: 7) {
                    Image(systemName: "book.closed.fill")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(MachadoStyle.gold)
                    Text(monogram)
                        .font(.system(size: 23, weight: .bold, design: .serif))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Capsule()
                        .fill(MachadoStyle.gold.opacity(0.9))
                        .frame(width: 18, height: 2)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .foregroundStyle(.white)
            } else {
                VStack(alignment: .leading) {
                    Text("MACHADO DE ASSIS").font(.system(size: 7, weight: .bold)).tracking(1)
                    Spacer()
                    Text(work.title).font(.system(size: 16, weight: .bold, design: .serif)).lineLimit(4)
                    Text(work.category.uppercased()).font(.system(size: 8, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(10)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(.white.opacity(0.18), lineWidth: 1))
        .accessibilityHidden(true)
    }

    private var monogram: String {
        let ignoredWords: Set<String> = ["a", "as", "o", "os", "de", "da", "do", "das", "dos", "e"]
        let initials = work.title
            .split(whereSeparator: { !$0.isLetter })
            .filter { !ignoredWords.contains(String($0).lowercased()) }
            .prefix(2)
            .compactMap { $0.first }
        return initials.isEmpty ? String(work.title.prefix(1)).uppercased() : String(initials).uppercased()
    }
}

struct CharacterRow: View {
    let character: CharacterInfo

    var body: some View {
        HStack(spacing: 14) {
            CharacterImage(character: character)
                .frame(width: 64, height: 64)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(character.name).font(.headline)
                Text(character.work).font(.caption).foregroundStyle(.secondary)
                Text(character.role ?? character.summary).font(.caption).foregroundStyle(.secondary).lineLimit(2)
            }
            Spacer()
            Image(systemName: "chevron.right").foregroundStyle(.tertiary).accessibilityHidden(true)
        }
        .padding(.vertical, 5)
        .accessibilityElement(children: .combine)
    }
}

struct CharacterImage: View {
    let character: CharacterInfo

    var body: some View {
        Group {
            if let imageName = character.imageName {
                BundledImage(name: imageName).scaledToFill()
            } else {
                ZStack { MachadoStyle.green; Text(String(character.name.prefix(1))).font(.largeTitle.bold()).foregroundStyle(.white) }
            }
        }
        .clipShape(Circle())
        // A foto é decorativa: o nome do personagem sempre aparece ao lado.
        .accessibilityHidden(true)
    }
}

struct BundledImage: View {
    let name: String

    var body: some View {
        // Imagens do acervo são decorativas em todas as telas em que são usadas.
        Group {
            if let image = Self.load(name) {
                Image(uiImage: image).resizable()
            } else {
                MachadoStyle.paper
            }
        }
        .accessibilityHidden(true)
    }

    private static func load(_ name: String) -> UIImage? {
        for ext in ["jpg", "png"] {
            if let path = Bundle.main.path(forResource: name, ofType: ext, inDirectory: "Images"), let image = UIImage(contentsOfFile: path) { return image }
            if let path = Bundle.main.path(forResource: name, ofType: ext), let image = UIImage(contentsOfFile: path) { return image }
        }
        return nil
    }
}

private struct SectionHeader: View {
    let title: String
    var detail: String? = nil

    var body: some View {
        HStack {
            Text(title).font(.title3.bold()).accessibilityAddTraits(.isHeader)
            Spacer()
            if let detail = detail {
                Text(detail).font(.caption).foregroundStyle(MachadoStyle.green)
            }
        }
    }
}

struct FilterChip: View {
    let title: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .font(.subheadline.bold())
            .padding(.horizontal, 13)
            .padding(.vertical, 8)
            .frame(minHeight: 44)
            .contentShape(Capsule())
            .foregroundStyle(selected ? .white : MachadoStyle.green)
            .background(selected ? MachadoStyle.green : MachadoStyle.paper, in: Capsule())
            .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct DetailSection: View {
    let title: String
    let text: String
    var titleColor: Color = MachadoStyle.goldText

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title.uppercased()).font(.caption.bold()).tracking(1).foregroundStyle(titleColor).accessibilityAddTraits(.isHeader)
            Text(text).font(.system(.body, design: .serif)).lineSpacing(4)
        }
    }
}

private struct ExpandableDetailSection: View {
    let title: String
    let text: String
    @State private var isExpanded = false

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            Text(text)
                .font(.system(.body, design: .serif))
                .lineSpacing(4)
                .padding(.top, 4)
        } label: {
            Text(title.uppercased())
                .font(.caption.bold())
                .tracking(1)
                .foregroundStyle(MachadoStyle.goldText)
        }
        .tint(MachadoStyle.green)
    }
}

private struct Metric: View {
    let value: String
    let label: String

    var body: some View {
        VStack { Text(value).font(.title2.bold()).foregroundStyle(MachadoStyle.green); Text(label).font(.caption).foregroundStyle(.secondary) }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
    }
}

private struct ResourceErrorView: View {
    let message: String

    var body: some View {
        VStack(spacing: 8) {
            Label("Não foi possível carregar a biblioteca", systemImage: "exclamationmark.triangle").font(.headline)
            Text(message).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }.padding()
    }
}

private extension View { func sectionLabel() -> some View { self.font(.caption.bold()).tracking(1).foregroundStyle(MachadoStyle.goldText).padding(.top, 8).accessibilityAddTraits(.isHeader) } }
private extension Array where Element == String { func chunked(into size: Int) -> [[String]] { stride(from: 0, to: count, by: size).map { Array(self[$0..<Swift.min($0 + size, count)]) } } }
private extension Array { subscript(safe index: Index) -> Element? { indices.contains(index) ? self[index] : nil } }
private extension Color { init(hex: String) { let value = UInt64(hex.dropFirst(), radix: 16) ?? 0; self.init(red: Double((value >> 16) & 0xff) / 255, green: Double((value >> 8) & 0xff) / 255, blue: Double(value & 0xff) / 255) } }
private extension Sequence where Element: Hashable { func uniqued() -> [Element] { var seen = Set<Element>(); return filter { seen.insert($0).inserted } } }
