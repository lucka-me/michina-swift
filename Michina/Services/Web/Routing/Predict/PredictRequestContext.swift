//
//  PredictRequestContext.swift
//  Michina
//
//  Created by Lucka on 2026-12-13.
//

import Hummingbird
import Magearna
import NIOCore

struct PredictRequestContext : RemoteAddressRequestContext, ChildRequestContext {
    let remoteAddress: SocketAddress?
    
    var coreContext: CoreRequestContextStorage
    
    init(context: WebServiceRequestContext) throws {
        self.coreContext = context.coreContext
        self.remoteAddress = context.remoteAddress
    }
    
    var requestDecoder: UnitedRequestDecoder {
        .init()
    }
    
    var maxUploadSize: Int {
        10 * 1024 * 1024
    }
}
