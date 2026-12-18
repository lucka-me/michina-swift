//
//  InferenceModelSuite.Provider+Endpoint.swift
//  Magearna
//
//  Created by Lucka on 2026-06-27.
//

import Foundation

public extension InferenceModelSuite.Provider {
    protocol Endpoint : Sendable {
        static var provider: InferenceModelSuite.Provider { get }
        
        func homepageURL(of suite: InferenceModelSuite) -> URL
    }
    
    protocol ExternalEndpoint : Endpoint {
        func fetch(
            suite: InferenceModelSuite,
            revision: InferenceModelSuite.Revision,
            to cacheDirectory: URL,
            with taskScheduling: some ConstrainedTaskScheduling,
            reporting progress: Progress?
        ) async throws
    }
    
    protocol MirrorableEndpoint : Endpoint {
        static var defaultBaseURL: URL { get }
        
        init(baseURL: URL)
        
        func verify() async throws -> Bool
    }
}
