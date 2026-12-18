//
//  RapidCharacterRecognition.swift
//  Magearna
//
//  Created by Lucka on 2026-05-31.
//

import CoreImage
import ONNXRuntime

struct RapidCharacterRecognition : CharacterRecognitionFunction {
    private let session: InferenceSession
    private let sidecar: Sidecar
    
    init(session: InferenceSession) {
        self.session = session
        guard
            case let .rapidCharacterRecognition(sidecar) = session.sidecar
        else {
            fatalError("The session doesn't contain RapidCharacterRecognitionSidecar.")
        }
        self.sidecar = sidecar
    }
    
    func recognize(
        rectangles: [ Rectangle ],
        in image: CIImage,
        minimalConfidence: Float
    ) throws -> Output {
        // TODO: Consider to batch same-sized boxes at once
        try rectangles.map { rectangle in
            let normalizedImage = try normalize(rectangle: rectangle, in: image)
            
            let data: Data
            let inputShape: [ NSNumber ]
            let elementType: ORTTensorElementDataType
            
            switch session.model.revision! {
            case .legacy:
                data = try normalizedImage.decodeForONNX(
                    gamma: StaticConfigurations.gamma,
                    reverseChannels: true
                )
                inputShape = [
                    StaticConfigurations.batchSize,
                    StaticConfigurations.channelCount,
                    StaticConfigurations.inputHeight as NSNumber,
                    normalizedImage.width as NSNumber,
                ]
                precondition(
                    data.count == inputShape.map(\.intValue).reduce(1, *) * MemoryLayout<Float>.size,
                    "The length of input data doesn't match the input shape, check the processing."
                )
                elementType = .float
            case .revision2:
                data = try normalizedImage.interleavedIntegerData()
                inputShape = [
                    StaticConfigurations.batchSize,
                    StaticConfigurations.inputHeight as NSNumber,
                    normalizedImage.width as NSNumber,
                    StaticConfigurations.channelCount,
                ]
                precondition(
                    data.count == inputShape.map(\.intValue).reduce(1, *) * MemoryLayout<UInt8>.size,
                    "The length of input data doesn't match the input shape, check the processing."
                )
                elementType = .uInt8
            }
            
            let inputValue = try ORTValue(
                tensorData: .init(data: data),
                elementType: elementType,
                shape: inputShape
            )
            let outputs = try session.session.run(
                withInputs: [ session.inputNames[0] : inputValue ],
                outputNames: .init(session.outputNames),
                runOptions: nil
            )
            
            return try parse(outputs: outputs, minimalConfidence: minimalConfidence)
        }
    }
}

fileprivate extension RapidCharacterRecognition {
    enum StaticConfigurations {
        static let inputHeight: Int = 48
        static let rotateRatioThreshold = 1.5
        
        static let gamma = CGImage.Gamma.range(-1 ... 1)
        
        static let batchSize: NSNumber = 1
        static let channelCount: NSNumber = 3
    }
}

fileprivate extension RapidCharacterRecognition {
    func normalize(rectangle: Rectangle, in image: CIImage) throws -> CGImage {
        let height = rectangle.height
        let width = rectangle.width
        
        let anchor: CGPoint
        let rotation: CGFloat
        let scale: CGFloat
        let cropSize: CGSize
        
        if height / width < StaticConfigurations.rotateRatioThreshold {
            anchor = rectangle.bottomLeft
            rotation = rectangle.rotation
            scale = Double(StaticConfigurations.inputHeight) / height
            cropSize = .init(width: Int(width * scale), height: StaticConfigurations.inputHeight)
        } else {
            anchor = rectangle.topLeft
            rotation = rectangle.rotation + (.pi / 2)
            scale = Double(StaticConfigurations.inputHeight) / width
            cropSize = .init(width: Int(height * scale), height: StaticConfigurations.inputHeight)
        }
        
        let transformedImage = image
            .transformed(by: .identity
                .translatedBy(x: -anchor.x, y: -(image.extent.height - anchor.y))
                .concatenating(.identity.rotated(by: rotation))
                .concatenating(.identity.scaledBy(x: scale, y: scale))
            )
            .cropped(to: .init(origin: .zero, size: cropSize))
        
        guard
            let cgImage = CIContext.pipelineShared.createCGImage(
                transformedImage,
                from: .init(
                    origin: transformedImage.extent.origin,
                    size: cropSize
                )
            )
        else {
            throw .runtime("Unable to create CGImage")
        }
        return cgImage
    }
}

fileprivate extension RapidCharacterRecognition {
    func parse(
        outputs: [ String : ORTValue ],
        minimalConfidence: Float
    ) throws -> Output.Element {
        
        let indices: [ Confident<Int32> ]
        
        switch session.model.revision! {
        case .legacy:
            let value = outputs[session.outputNames[0]]!
            let shape = try value.tensorTypeAndShapeInfo().shape
            let flatValues = try value.array(of: Float.self)
            
            let lengthPerCharacter = shape[2].intValue
            
            indices = stride(
                from: flatValues.startIndex,
                to: flatValues.endIndex,
                by: lengthPerCharacter
            )
            .map { characterStartIndex in
                let element = flatValues[
                    characterStartIndex ..< characterStartIndex + lengthPerCharacter
                ]
                .enumerated()
                .max { $0.element < $1.element }!
                
                return .init(
                    confidence: element.element,
                    item: .init(element.offset)
                )
            }
        case .revision2:
            indices = zip(
                try outputs[session.outputNames[1]]!.array(of: Float.self),
                try outputs[session.outputNames[0]]!.array(of: Int32.self)
            )
            .map { Confident(confidence: $0.0, item: $0.1) }
        }
        
        let filteredIndices: [ Confident<Int32> ] = indices
            .reduce(into: [ ]) { partial, character in
                guard
                    let previous = partial.last,
                    previous.item == character.item
                else {
                    partial.append(character)
                    return
                }
                
                if previous.confidence < character.confidence {
                    partial[partial.endIndex - 1] = character
                }
            }
            .filter {
                $0.item > 0
            }
        
        guard !filteredIndices.isEmpty else {
            return nil
        }
        
        let confidence = filteredIndices.reduce(Float.zero) { $0 + $1.confidence }
            / .init(filteredIndices.count)
        guard confidence >= minimalConfidence else {
            return nil
        }
        
        return .init(
            confidence: confidence,
            item: filteredIndices.reduce(into: "") {
                $0.append(sidecar.characters[Int($1.item)])
            }
        )
    }
}

fileprivate struct RuntimeError : Error {
    let reason: String
    
    var localizedDescription: String {
        reason
    }
}

fileprivate extension Error where Self == RuntimeError {
    static func runtime(_ reason: String) -> RuntimeError {
        .init(reason: reason)
    }
}
