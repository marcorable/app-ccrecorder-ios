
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
                let bodyBeforePreview = source.range(of: "#Preview")
                    .map({ String(source[..<$0.lowerBound]) }) ?? source
                return bodyBeforePreview.contains("initialState:")
            })
            .map(Self.relativePath)

        // then
        #expect(
            violations.isEmpty,
            "Store를 PresentationFactory나 #Preview 밖에서 만든다: \(violations)"
        )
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

    static func relativePath(_ file: URL) -> String {
        let root = sourcesURL.standardizedFileURL.path(percentEncoded: false)
        let path = file.standardizedFileURL.path(percentEncoded: false)
        return path.hasPrefix(root) ? String(path.dropFirst(root.count)) : path
    }

}
