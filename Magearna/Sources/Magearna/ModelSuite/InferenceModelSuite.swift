//
//  InferenceModelSuite.swift
//  Magearna
//
//  Created by Lucka on 2026-05-20.
//

import Foundation

public struct InferenceModelSuite : Sendable {
    public let category: Category
    public let name: String
    
    private let providers: [ Revision? : Provider ]
    
    private let revisions: [ Revision? : [ InferenceModel.Category : InferenceModel ] ]
    
    internal init(
        category: Category,
        name: String,
        providers: [ Revision? : Provider ],
        revisions: [ Revision? : [ InferenceModel.Category : InferenceModel ] ]
    ) {
        self.category = category
        self.name = name
        self.providers = providers
        self.revisions = revisions
    }
}

extension InferenceModelSuite : Equatable {
    public static func == (lhs: InferenceModelSuite, rhs: InferenceModelSuite) -> Bool {
        lhs.name == rhs.name && lhs.category == rhs.category
    }
}

extension InferenceModelSuite : Hashable {
    public func hash(into hasher: inout Hasher) {
        name.hash(into: &hasher)
        category.hash(into: &hasher)
    }
}

extension InferenceModelSuite : Identifiable {
    public var id: String {
        category.rawValue + "/" + name
    }
}

public extension InferenceModelSuite {
    var isBuiltin: Bool {
        providers[nil]?.isBuiltin ?? false
    }
    
    @inlinable func directoryURL(
        in cacheDirectory: URL,
        revision: InferenceModelSuite.Revision?
    ) -> URL {
        cacheDirectory
            .appending(components: category.rawValue, name, revision?.subdirectory ?? "")
    }
    
    func models(_ revision: Revision) -> [ InferenceModel.Category : InferenceModel ] {
        revisions[revision] ?? revisions[nil] ?? [ : ]
    }
    
    func provider(_ revision: Revision) -> Provider? {
        providers[revision] ?? providers[nil]
    }
}
