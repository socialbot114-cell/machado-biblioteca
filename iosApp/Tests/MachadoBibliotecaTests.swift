import XCTest
@testable import MachadoBiblioteca

final class MachadoBibliotecaTests: XCTestCase {
    func testCatalogContainsThirtyIntegralWorks() throws {
        let bundles = [Bundle(for: Self.self)] + Bundle.allBundles + Bundle.allFrameworks
        let url = try XCTUnwrap(bundles.compactMap { $0.url(forResource: "catalog", withExtension: "json") }.first)
        let data = try Data(contentsOf: url)
        let entries = try JSONDecoder().decode([CatalogFixture].self, from: data)
        XCTAssertEqual(entries.count, 30)
        XCTAssertEqual(entries.filter { $0.status == "integral" }.count, 30)
        XCTAssertEqual(Set(entries.map(\.id)).count, 30)
    }

    func testOfflineQuoteRoundTripPreservesOrigin() throws {
        let quote = Quote(id: "dom-0-2", workID: "dom", workTitle: "Dom Casmurro", chapterTitle: "Capítulo II", paragraphIndex: 2, text: "Uma citação de teste.")
        let data = try JSONEncoder().encode(quote)
        let decoded = try JSONDecoder().decode(Quote.self, from: data)
        XCTAssertEqual(decoded, quote)
        XCTAssertEqual(decoded.chapterTitle, "Capítulo II")
        XCTAssertEqual(decoded.paragraphIndex, 2)
    }

    func testUniverseHasCharactersAndTimeline() {
        XCTAssertGreaterThanOrEqual(LibraryViewModel.defaultCharacters.count, 6)
        XCTAssertEqual(LibraryViewModel.defaultTimeline.first?.year, 1839)
        XCTAssertEqual(LibraryViewModel.defaultTimeline.last?.year, 1908)
    }

    func testReaderThemesArePersistable() throws {
        for theme in ReaderTheme.allCases {
            let data = try JSONEncoder().encode(theme)
            XCTAssertEqual(try JSONDecoder().decode(ReaderTheme.self, from: data), theme)
        }
    }

    func testUniverseFilesDecode() throws {
        let characters = try loadAllCharacters()
        let guides = try loadUniverse([WorkGuide].self, "work_guides.json")
        let paths = try loadUniverse([ReadingPath].self, "reading_paths.json")
        let world = try loadUniverse(WorldContent.self, "world.json")
        XCTAssertGreaterThan(characters.count, 0)
        XCTAssertGreaterThan(guides.count, 0)
        XCTAssertGreaterThan(paths.count, 0)
        XCTAssertGreaterThan(world.timeline.count, 0)
        XCTAssertGreaterThan(world.places.count, 0)
        XCTAssertGreaterThan(world.themes.count, 0)
    }

    func testUniverseCharacterIDsAreUnique() throws {
        let ids = try loadAllCharacters().map(\.id)
        let duplicated = Dictionary(grouping: ids, by: { $0 }).filter { $0.value.count > 1 }.keys.sorted()
        XCTAssertEqual(duplicated, [], "ids de personagens duplicados")
    }

    func testUniverseRelationsPointToExistingCharacters() throws {
        let characters = try loadAllCharacters()
        let ids = Set(characters.map(\.id))
        var broken: [String] = []
        for character in characters {
            for relation in character.relations where !ids.contains(relation.characterID) {
                broken.append("\(character.id) -> \(relation.characterID)")
            }
        }
        XCTAssertEqual(broken, [], "relações apontando para personagens inexistentes")
    }

    func testUniverseWorkIDsExistInCatalog() throws {
        let catalogIDs = Set(try loadCatalogEntries().map(\.id))
        let characters = try loadAllCharacters()
        let guides = try loadUniverse([WorkGuide].self, "work_guides.json")
        let paths = try loadUniverse([ReadingPath].self, "reading_paths.json")
        let world = try loadUniverse(WorldContent.self, "world.json")

        var missing: [String] = []
        for character in characters where !catalogIDs.contains(character.workID) {
            missing.append("personagem \(character.id): \(character.workID)")
        }
        for guide in guides where !catalogIDs.contains(guide.workID) {
            missing.append("guia \(guide.workID)")
        }
        for path in paths {
            for workID in path.workIDs where !catalogIDs.contains(workID) {
                missing.append("percurso \(path.id): \(workID)")
            }
        }
        for place in world.places {
            for workID in place.workIDs where !catalogIDs.contains(workID) {
                missing.append("lugar \(place.id): \(workID)")
            }
        }
        for theme in world.themes {
            for workID in theme.workIDs where !catalogIDs.contains(workID) {
                missing.append("conceito \(theme.id): \(workID)")
            }
        }
        XCTAssertEqual(missing, [], "workIDs ausentes em catalog.json")
    }

    func testLegacyCharacterIDsRemainAvailable() throws {
        let ids = Set(try loadAllCharacters().map(\.id))
        for legacyID in ["capitu", "bentinho", "brascubas", "rubiao", "bacamarte", "aires"] {
            XCTAssertTrue(ids.contains(legacyID), "id legado ausente: \(legacyID)")
        }
    }

    func testCharacterInfoDecodesPayloadWithoutNewFields() throws {
        let json = #"{"id":"capitu","name":"Capitu","work":"Dom Casmurro","summary":"Resumo","story":"História","workID":"dom"}"#
        let character = try JSONDecoder().decode(CharacterInfo.self, from: Data(json.utf8))
        XCTAssertEqual(character.id, "capitu")
        XCTAssertNil(character.role)
        XCTAssertTrue(character.traits.isEmpty)
        XCTAssertTrue(character.relations.isEmpty)
        XCTAssertFalse(character.hasSpoilers)
    }

    func testTimelineKindsAreKnown() throws {
        let world = try loadUniverse(WorldContent.self, "world.json")
        let known: Set<String> = ["VIDA", "OBRA", "BRASIL", "MUNDO"]
        let unknown = world.timeline.map(\.kind).filter { !known.contains($0) }
        XCTAssertEqual(unknown, [])
    }

    private func loadUniverse<T: Decodable>(_ type: T.Type, _ fileName: String) throws -> T {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent() // iosApp/Tests
            .deletingLastPathComponent() // iosApp
            .appendingPathComponent("Resources")
            .appendingPathComponent("Universe")
            .appendingPathComponent(fileName)
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(type, from: data)
    }

    private func loadAllCharacters() throws -> [CharacterInfo] {
        let romances = try loadUniverse([CharacterInfo].self, "characters_romances.json")
        let contos = try loadUniverse([CharacterInfo].self, "characters_contos.json")
        return romances + contos
    }

    private func loadCatalogEntries() throws -> [CatalogFixture] {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent() // iosApp/Tests
            .deletingLastPathComponent() // iosApp
            .appendingPathComponent("Resources")
            .appendingPathComponent("catalog.json")
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode([CatalogFixture].self, from: data)
    }
}

private struct CatalogFixture: Decodable {
    let id: String
    let status: String
}
