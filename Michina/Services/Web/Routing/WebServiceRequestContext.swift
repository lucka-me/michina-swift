//
//  WebServiceRequestContext.swift
//  Michina
//
//  Created by Lucka on 2026-06-12.
//

import Hummingbird
import NIOCore

struct WebServiceRequestContext : RemoteAddressRequestContext {
    let remoteAddress: SocketAddress?
    
    var coreContext: CoreRequestContextStorage
    
    init(source: ApplicationRequestContextSource) {
        self.coreContext = .init(source: source)
        self.remoteAddress = source.channel.remoteAddress
    }
}
