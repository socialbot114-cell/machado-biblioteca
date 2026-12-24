import Foundation
import SwiftUI

struct UniverseView: View {
    @ObservedObject var library: LibraryViewModel
    @State private var section: UniverseSection = .characters
    @State private var searchText = ""

    init(library: LibraryViewModel) {
        self.library = library
    }

    private enum UniverseSection: String, CaseIterable {
        case characters, paths, world, timeline

        var title: String {
            switch self {
            case .characters: return "Personagens"
            case .paths: return "Percursos"
            case .world: return "Mundo"
            case .timeline: return "Linha do tempo"
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    sectionChips
                    content
                }
                .padding()
            }
            .background(MachadoStyle.canvas)
            .navigationTitle("Universo")
        }
        .toolbarBackground(MachadoStyle.canvas, for: .navigationBar)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            BundledImage(name: "hero_universo")
                .scaledToFill()
                .frame(height: 180)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 20))
            Text("UNIVERSO MACHADO")
                .font(.caption.bold())
                .tracking(2)
                .foregroundStyle(MachadoStyle.green)
            Text("Vidas, vozes e destinos")
                .font(.largeTitle.bold())
                .foregroundStyle(MachadoStyle.green)
            Text("Entre nos livros por quem os habita e pelo tempo que formou seu autor.")
                .foregroundStyle(.secondary)
        }
    }

    private var sectionChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                ForEach(UniverseSection.allCases, id: \.self) { item in
                    FilterChip(title: item.title, selected: section == item) { section = item }
                        .accessibilityAddTraits(section == item ? .isSelected : [])
                }
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch section {
        case .characters: charactersContent
        case .paths: pathsContent
        case .world: worldContent
        case .timeline: timelineContent
        }
    }

    // MARK: Personagens

    private var charactersContent: some View {
        let results = filteredCharacters
        return LazyVStack(alignment: .leading, spacing: 12) {
            Text(countLabel(results.count))
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if results.isEmpty {
                Text("Nenhum personagem encontrado.")
                    .foregroundStyle(.secondary)
            }
            ForEach(results) { character in
                NavigationLink(destination: CharacterDetailView(character: character, library: library)) {
                    CharacterRow(character: character)
                }
                .buttonStyle(.plain)
            }
        }
        .searchable(text: $searchText, prompt: "Buscar personagem ou obra")
    }

    private var filteredCharacters: [CharacterInfo] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return library.characters }
        return library.characters.filter {
            $0.name.localizedCaseInsensitiveContains(query) || $0.work.localizedCaseInsensitiveContains(query)
        }
    }

    private func countLabel(_ count: Int) -> String {
        count == 1 ? "1 personagem" : "\(count) personagens"
    }

    // MARK: Percursos

    private var pathsContent: some View {
        LazyVStack(alignment: .leading, spacing: 12) {
            Text("Sequências de obras para escolher por onde começar.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if library.readingPaths.isEmpty {
                Text("Nenhum percurso disponível.")
                    .foregroundStyle(.secondary)
            }
            ForEach(library.readingPaths) { path in
                NavigationLink(destination: ReadingPathView(path: path, library: library)) {
                    ReadingPathCard(path: path)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: Mundo

    private var worldContent: some View {
        LazyVStack(alignment: .leading, spacing: 14) {
            UniverseLabel(text: "Lugares")
            ForEach(sortedPlaces) { place in
                WorldCard(title: place.name, text: place.description, works: workTitles(place.workIDs))
            }
            UniverseLabel(text: "Conceitos")
            ForEach(sortedThemes) { theme in
                WorldCard(title: theme.term, text: theme.definition, works: workTitles(theme.workIDs))
            }
        }
    }

    private var sortedPlaces: [WorldPlace] {
        library.places.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
    }

    private var sortedThemes: [WorldTheme] {
        library.themes.sorted { $0.term.localizedCompare($1.term) == .orderedAscending }
    }

    private func workTitles(_ ids: [String]) -> String {
        let titles = ids.compactMap { id in library.works.first(where: { $0.id == id })?.title }
        return titles.joined(separator: ", ")
    }

    // MARK: Linha do tempo

    private var timelineContent: some View {
        LazyVStack(alignment: .leading, spacing: 16) {
            ForEach(library.timeline) { event in
                TimelineRow(event: event)
            }
        }
    }
}

private struct CharacterDetailView: View {
    let character: CharacterInfo
    @ObservedObject var library: LibraryViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                CharacterImage(character: character)
                    .frame(maxWidth: .infinity)
                    .frame(height: 260)
                Text(character.name)
                    .font(.largeTitle.bold())
                    .foregroundStyle(MachadoStyle.green)
                Text(character.work.uppercased())
                    .font(.caption.bold())
                    .tracking(1)
                    .foregroundStyle(MachadoStyle.green)
                if let role = character.role, !role.isEmpty {
                    Text(role)
                        .font(.headline)
                        .foregroundStyle(MachadoStyle.ink)
                }
                DetailSection(title: "Resumo", text: character.summary, titleColor: MachadoStyle.green)
                if character.hasSpoilers {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(.orange)
                        Text("Contém revelações da obra")
                            .font(.caption.bold())
                            .foregroundStyle(MachadoStyle.ink)
                    }
                    .accessibilityElement(children: .combine)
                }
                DetailSection(title: "História completa", text: character.story, titleColor: MachadoStyle.green)
                if !character.traits.isEmpty {
                    UniverseLabel(text: "Traços")
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 8, alignment: .leading)], alignment: .leading, spacing: 8) {
                        ForEach(character.traits, id: \.self) { trait in
                            Text(trait)
                                .font(.subheadline)
                                .foregroundStyle(MachadoStyle.ink)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(MachadoStyle.paper, in: Capsule())
                        }
                    }
                }
                if !character.relations.isEmpty {
                    UniverseLabel(text: "Relações")
                    ForEach(character.relations, id: \.characterID) { relation in
                        relationRow(relation)
                    }
                }
                Button { library.toggleCharacterFavorite(character.id) } label: {
                    Label(library.favoriteCharacters.contains(character.id) ? "Remover favorito" : "Adicionar favorito",
                          systemImage: library.favoriteCharacters.contains(character.id) ? "star.fill" : "star")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                if let work = library.works.first(where: { $0.id == character.workID }) {
                    NavigationLink("Ler obra relacionada", destination: WorkDetailView(work: work, library: library))
                        .buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
        .background(MachadoStyle.canvas)
        .navigationTitle(character.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private func relationRow(_ relation: CharacterRelation) -> some View {
        if let target = library.characters.first(where: { $0.id == relation.characterID }) {
            NavigationLink(destination: CharacterDetailView(character: target, library: library)) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(target.name)
                        .font(.headline)
                        .foregroundStyle(MachadoStyle.green)
                    Text(relation.label)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(MachadoStyle.paper, in: RoundedRectangle(cornerRadius: 14))
                .accessibilityElement(children: .combine)
            }
            .buttonStyle(.plain)
        } else {
            Text(relation.label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}

private struct ReadingPathCard: View {
    let path: ReadingPath

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text(path.title)
                    .font(.title3.bold())
                    .foregroundStyle(MachadoStyle.green)
                Text(path.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(MachadoStyle.ink)
                Text("\(path.audience) • \(path.workIDs.count) obras")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(16)
        .background(MachadoStyle.paper, in: RoundedRectangle(cornerRadius: 18))
        .accessibilityElement(children: .combine)
    }
}

private struct ReadingPathView: View {
    let path: ReadingPath
    @ObservedObject var library: LibraryViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(path.subtitle)
                    .font(.title3.bold())
                    .foregroundStyle(MachadoStyle.green)
                Text(path.audience)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                DetailSection(title: "Sobre o percurso", text: path.description, titleColor: MachadoStyle.green)
                UniverseLabel(text: "Ordem de leitura")
                ForEach(Array(path.workIDs.enumerated()), id: \.offset) { offset, workID in
                    if let work = library.works.first(where: { $0.id == workID }) {
                        NavigationLink(destination: WorkDetailView(work: work, library: library)) {
                            PathStepRow(number: offset + 1, work: work)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .background(MachadoStyle.canvas)
        .navigationTitle(path.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct PathStepRow: View {
    let number: Int
    let work: WorkSummary

    var body: some View {
        HStack(alignment: .center, spacing: 14) {
            Text("\(number)")
                .font(.headline)
                .foregroundStyle(MachadoStyle.green)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 3) {
                Text(work.title)
                    .font(.headline)
                Text("\(String(work.year)) • \(work.category)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(12)
        .background(MachadoStyle.paper, in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .combine)
    }
}

private struct WorldCard: View {
    let title: String
    let text: String
    let works: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundStyle(MachadoStyle.green)
            Text(text)
                .font(.subheadline)
                .foregroundStyle(MachadoStyle.ink)
            if !works.isEmpty {
                Text("Obras relacionadas: \(works)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(MachadoStyle.paper, in: RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
    }
}

private struct TimelineRow: View {
    let event: TimelineEvent

    var body: some View {
        let style = TimelineRow.style(for: event.kind)
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 6) {
                Image(systemName: style.symbol)
                    .font(.headline)
                    .foregroundStyle(style.color)
                    .frame(width: 32, height: 32)
                    .background(style.color.opacity(0.12), in: Circle())
                    .accessibilityHidden(true)
                Text(String(event.year))
                    .font(.caption.bold())
                    .foregroundStyle(MachadoStyle.green)
            }
            .frame(width: 60)
            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.headline)
                Text(event.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(style.label.uppercased())
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    // Ícone e cor por tipo de evento. A cor só decora o ícone; o texto usa cores de contraste seguro.
    private static func style(for kind: String) -> (symbol: String, color: Color, label: String) {
        switch kind.uppercased() {
        case "VIDA":
            return ("person.fill", MachadoStyle.green, "Vida")
        case "OBRA":
            return ("book.fill", Color(red: 0.55, green: 0.40, blue: 0.14), "Obra")
        case "BRASIL":
            return ("flag.fill", Color(red: 0.16, green: 0.38, blue: 0.56), "Brasil")
        case "MUNDO":
            return ("globe.americas.fill", Color(red: 0.50, green: 0.27, blue: 0.42), "Mundo")
        default:
            return ("circle.fill", MachadoStyle.ink, kind)
        }
    }
}

private struct UniverseLabel: View {
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(.caption.bold())
            .tracking(1)
            .foregroundStyle(MachadoStyle.green)
            .padding(.top, 6)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Seção "Guia de leitura" exibida na tela de detalhe da obra, quando há guia para ela.
struct ReadingGuideSection: View {
    let guide: WorkGuide

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("GUIA DE LEITURA")
                .font(.caption.bold())
                .tracking(1)
                .foregroundStyle(MachadoStyle.green)
                .accessibilityAddTraits(.isHeader)
            guideRow("Sinopse", guide.synopsis)
            guideRow("Temas", guide.themes.joined(separator: " • "))
            guideRow("Narrador", guide.narrator)
            guideRow("Ambientação", guide.setting)
            guideRow("Por que ler", guide.whyRead)
            guideRow("Dica de leitura", guide.readingTip)
            guideRow("Dificuldade", guide.difficulty)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(MachadoStyle.paper, in: RoundedRectangle(cornerRadius: 16))
    }

    @ViewBuilder
    private func guideRow(_ title: String, _ text: String) -> some View {
        if !text.isEmpty {
            DetailSection(title: title, text: text, titleColor: MachadoStyle.green)
        }
    }
}
