//
//  RemoteAddressRequestContext+Request.swift
//  Michina
//
//  Created by Lucka on 2026-12-13.
//

import HTTPTypes
import Hummingbird

extension RemoteAddressRequestContext {
    func resolveRemoteAddress(with request: Request) -> String? {
        // https://github.com/vapor/vapor/blob/main/Sources/Vapor/Request/Request.swift
        if let forward = request.headers[values: .xForwardedFor].first {
            forward
        } else {
            self.remoteAddress?.ipAddress
        }
    }
}

fileprivate extension HTTPField.Name {
    static var xForwardedFor: Self {
        .init("X-Forwarded-For")!
    }
}
