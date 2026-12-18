//
//  InferenceModelSuite+Revision.swift
//  Magearna
//
//  Created by Lucka on 2026-12-12.
//

public extension InferenceModelSuite {
    enum Revision : String {
        case legacy = ""
        case revision2 = "v2"
    }
}

extension InferenceModelSuite.Revision : Identifiable {
    public var id: RawValue {
        rawValue
    }
}

extension InferenceModelSuite.Revision : CaseIterable, Sendable {
    
}

extension InferenceModelSuite.Revision {
    @inlinable public var branch: String {
        switch self {
        case .legacy: "main"
        case .revision2: "v2"
        }
    }
    
    @inlinable public var subdirectory: String {
        rawValue
    }
}
