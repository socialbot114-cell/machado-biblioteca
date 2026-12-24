import Foundation

/// Relação entre dois personagens (campo `relations` de characters_*.json).
struct CharacterRelation: Codable, Hashable {
    let characterID: String
    let label: String
}

/// Guia de leitura de uma obra (work_guides.json).
struct WorkGuide: Decodable, Hashable, Identifiable {
    let workID: String
    let synopsis: String
    let themes: [String]
    let narrator: String
    let setting: String
    let whyRead: String
    let readingTip: String
    let difficulty: String

    var id: String { workID }
}

/// Percurso de leitura com obras ordenadas (reading_paths.json).
struct ReadingPath: Decodable, Hashable, Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let description: String
    let workIDs: [String]
    let audience: String
}

/// Lugar citado nas obras (world.json, campo `places`).
struct WorldPlace: Decodable, Hashable, Identifiable {
    let id: String
    let name: String
    let description: String
    let workIDs: [String]
}

/// Conceito do glossário (world.json, campo `themes`).
struct WorldTheme: Decodable, Hashable, Identifiable {
    let id: String
    let term: String
    let definition: String
    let workIDs: [String]
}

/// Conteúdo de world.json. A linha do tempo usa `TimelineEvent`, que já corresponde ao formato.
struct WorldContent: Decodable {
    let timeline: [TimelineEvent]
    let places: [WorldPlace]
    let themes: [WorldTheme]
}

/// Carrega o conteúdo da aba Universo de Resources/Universe.
/// Nunca falha: um arquivo ausente ou inválido resulta em lista vazia,
/// e o LibraryViewModel usa então o conteúdo padrão embutido.
struct UniverseContent {
    var characters: [CharacterInfo] = []
    var guides: [WorkGuide] = []
    var readingPaths: [ReadingPath] = []
    var timeline: [TimelineEvent] = []
    var places: [WorldPlace] = []
    var themes: [WorldTheme] = []

    static func load() -> UniverseContent {
        var content = UniverseContent()

        let romances = decode([CharacterInfo].self, from: "characters_romances") ?? []
        let contos = decode([CharacterInfo].self, from: "characters_contos") ?? []
        var seenIDs = Set<String>()
        content.characters = (romances + contos).filter { seenIDs.insert($0.id).inserted }

        content.guides = decode([WorkGuide].self, from: "work_guides") ?? []
        content.readingPaths = decode([ReadingPath].self, from: "reading_paths") ?? []

        if let world = decode(WorldContent.self, from: "world") {
            content.timeline = world.timeline
            content.places = world.places
            content.themes = world.themes
        }
        return content
    }

    private static func decode<T: Decodable>(_ type: T.Type, from name: String) -> T? {
        guard let data = try? BundleResource.data(named: name, fileExtension: "json", subdirectory: "Universe") else {
            return nil
        }
        return try? JSONDecoder().decode(type, from: data)
    }
}
