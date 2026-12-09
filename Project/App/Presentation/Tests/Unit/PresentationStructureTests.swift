
import Testing
import Foundation

@Suite("Presentation 구조 규칙")
struct PresentationStructureTests {
    static let sourcesURL = URL(filePath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appending(path: "Sources")

    static var userInterfaceURL: URL {
        sourcesURL.appending(path: "UserInterface")
    }
}

extension PresentationStructureTests {

    @Test("Store는 PresentationFactory와 #Preview에서만 만든다")
    func storeCreationSite() throws {
        // given
        let files = try Self.swiftFiles(in: Self.sourcesURL)
        try #require(!files.isEmpty)

        // when
        let violations = try files
            .filter({ $0.lastPathComponent != "PresentationFactory.swift" })
            .filter({ file in
                let source = try String(contentsOf: file, encoding: .utf8)
                return Self.removingPreviewBlocks(from: source).contains("initialState:")
            })
            .map(Self.relativePath)

        // then
        #expect(
            violations.isEmpty,
            "Store를 PresentationFactory나 #Preview 밖에서 만든다: \(violations)"
        )
    }

    @Test("#Preview 블록만 검사에서 빼고 그 뒤의 코드와 주석 속 #Preview는 남긴다")
    func previewBlockRemoval() {
        // given
        let source = """
        struct Screen {}
        // #Preview 안내
        #Preview("기본") {
            Screen(store: .init(initialState: .init()) { Feature() })
        }
        let store = Store(initialState: .init()) { Feature() }
        """

        // when
        let result = Self.removingPreviewBlocks(from: source)

        // then
        #expect(!result.contains("Screen(store:"))
        #expect(result.contains("let store = Store(initialState:"))
        #expect(result.contains("// #Preview 안내"))
    }

    @Test("Feature 파일은 같은 폴더의 View 파일과 화면 폴더 이름을 따른다")
    func featureFilePlacement() throws {
        // given
        let suffix = ".Feature.swift"
        let featureFiles = try Self.swiftFiles(in: Self.userInterfaceURL)
            .filter({ $0.lastPathComponent.hasSuffix(suffix) })
        try #require(!featureFiles.isEmpty)

        // when
        let violations = featureFiles.compactMap({ file -> String? in
            let typeName = String(file.lastPathComponent.dropLast(suffix.count))
            let folder = file.deletingLastPathComponent()
            let viewFile = folder.appending(path: "\(typeName).swift")
            let screenName = typeName.split(separator: ".").first.map(String.init) ?? typeName
            let folderNames = folder.pathComponents
                .drop(while: { $0 != "UserInterface" })
                .dropFirst()

            if !FileManager.default.fileExists(atPath: viewFile.path(percentEncoded: false)) {
                return "\(Self.relativePath(file)): 같은 폴더에 \(typeName).swift가 없다"
            }
            if !folderNames.contains(screenName) {
                return "\(Self.relativePath(file)): 상위 폴더 중 \(screenName) 폴더가 없다"
            }
            return nil
        })

        // then
        #expect(violations.isEmpty, "Feature 파일 배치 위반: \(violations)")
    }

}

extension PresentationStructureTests {

    static func swiftFiles(in directory: URL) throws -> [URL] {
        let enumerator = try #require(
            FileManager.default.enumerator(
                at: directory,
                includingPropertiesForKeys: nil
            )
        )
        return enumerator.allObjects
            .compactMap({ $0 as? URL })
            .filter({ $0.pathExtension == "swift" })
    }

    static func removingPreviewBlocks(from source: String) -> String {
        var remaining = Substring(source)
        var result = ""
        while let start = remaining.firstRange(of: /(?m)^[ \t]*#Preview\b/)?.lowerBound,
              let open = remaining[start...].firstIndex(of: "{") {
            result += remaining[..<start]
            var depth = 0
            var index = open
            while index < remaining.endIndex {
                if remaining[index] == "{" { depth += 1 }
                if remaining[index] == "}" { depth -= 1 }
                index = remaining.index(after: index)
                if depth == 0 { break }
            }
            remaining = remaining[index...]
        }
        return result + remaining
    }

    static func relativePath(_ file: URL) -> String {
        let root = sourcesURL.standardizedFileURL.path(percentEncoded: false)
        let path = file.standardizedFileURL.path(percentEncoded: false)
        return path.hasPrefix(root) ? String(path.dropFirst(root.count)) : path
    }

}
