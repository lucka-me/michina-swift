//
//  InferenceModel.swift
//  Magearna
//
//  Created by Lucka on 2026-05-19.
//

import Foundation

public struct InferenceModel : Sendable {
    public let suiteCategory: InferenceModelSuite.Category
    public let suiteName: String
    
    public let category: Category
    
    public let revision: InferenceModelSuite.Revision?
    
    public let provider: InferenceModelSuite.Provider
    public let compatibility: Compatibility
    
    internal init(
        suiteCategory: InferenceModelSuite.Category,
        suiteName: String,
        category: Category,
        revision: InferenceModelSuite.Revision?,
        provider: InferenceModelSuite.Provider,
        compatibility: Compatibility
    ) {
        self.suiteCategory = suiteCategory
        self.suiteName = suiteName
        self.category = category
        self.revision = revision
        self.provider = provider
        self.compatibility = compatibility
    }
}

extension InferenceModel : Hashable {
    public static func == (lhs: InferenceModel, rhs: InferenceModel) -> Bool {
        lhs.suiteCategory == rhs.suiteCategory &&
        lhs.suiteName == rhs.suiteName &&
        lhs.category == rhs.category &&
        lhs.revision == rhs.revision
    }
    
    public func hash(into hasher: inout Hasher) {
        suiteCategory.hash(into: &hasher)
        suiteName.hash(into: &hasher)
        category.hash(into: &hasher)
        revision.hash(into: &hasher)
    }
}

extension InferenceModel : Identifiable {
    public var id: String {
        suiteCategory.rawValue + "/" + suiteName + "/" + category.rawValue
    }
}

public extension InferenceModel {
    @inlinable static func find(
        suiteCategory: InferenceModelSuite.Category,
        suiteName: String,
        modelCategory: Category,
        revision: InferenceModelSuite.Revision
    ) -> Self? {
        InferenceModelSuite.all[suiteCategory]?
            .first(where: { $0.name == suiteName })?
            .models(revision)[modelCategory]
    }
    
    @inlinable static func find(
        id: some StringProtocol,
        revision: InferenceModelSuite.Revision
    ) -> Self? {
        let components = id.split(separator: "/")
        guard
            components.count == 3,
            let suiteCategory = InferenceModelSuite.Category(rawValue: .init(components[0])),
            let modelCategory = InferenceModel.Category(rawValue: .init(components[2]))
        else {
            return nil
        }
        return find(
            suiteCategory: suiteCategory,
            suiteName: .init(components[1]),
            modelCategory: modelCategory,
            revision: revision
        )
    }
    
    @inlinable static func find(model: Self, revision: InferenceModelSuite.Revision) -> Self? {
        .find(
            suiteCategory: model.suiteCategory,
            suiteName: model.suiteName,
            modelCategory: model.category,
            revision: revision
        )
    }
    
    @inlinable static func groupByRevision(
        suiteCategory: InferenceModelSuite.Category,
        modelCategory: Category
    ) -> [ InferenceModelSuite.Revision : [ Self ] ] {
        let suites = InferenceModelSuite.all[suiteCategory]!
        return InferenceModelSuite.Revision.allCases.reduce(
            into: [ : ]
        ) { partial, revision in
            partial[revision] = suites.compactMap {
                $0.models(revision)[modelCategory]
            }
        }
    }
}

public extension InferenceModel {
    @inlinable var isBuiltin: Bool {
        provider.isBuiltin
    }
    
    @inlinable var suite: InferenceModelSuite {
        .all[suiteCategory]!.first { $0.name == suiteName }!
    }
}

public extension InferenceModel {
    @inlinable func directoryURL(in cacheDirectory: URL) -> URL {
        cacheDirectory
            .appending(components: suiteCategory.rawValue, suiteName)
            .appending(components: revision?.subdirectory ?? "", category.rawValue)
    }
    
    @inlinable func modelFileURL(in cacheDirectory: URL) -> URL {
        directoryURL(in: cacheDirectory)
            .appending(component: "model")
            .appendingPathExtension("onnx")
    }
}
