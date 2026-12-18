//
//  InferenceModelSuite+All.swift
//  Magearna
//
//  Created by Lucka on 2026-05-20.
//

public extension InferenceModelSuite {
    static let all: [ Category : [ InferenceModelSuite ] ] = [
        .facialRecognition : Array {
            immichApp(in: .facialRecognition) {
                "antelopev2"
                "buffalo_l"
                "buffalo_m"
                "buffalo_s"
            }
            
            if #available(macOS 15.0, *) {
                appleVision(
                    in: .facialRecognition,
                    modelCategories: [ .detection ]
                )
            }
        },
        .search: Array {
            search {
                "RN101__openai"
                "RN101__yfcc15m"
                
                "RN50__cc12m"
                "RN50__openai"
                "RN50__yfcc15m"
                "RN50x16__openai"
                "RN50x4__openai"
                "RN50x64__openai"
                
                "ViT-B-16-SigLIP-256__webli"
                "ViT-B-16-SigLIP-384__webli"
                "ViT-B-16-SigLIP-512__webli"
                "ViT-B-16-SigLIP-i18n-256__webli"
                "ViT-B-16-SigLIP__webli"
                
                "ViT-B-16-plus-240__laion400m_e31"
                "ViT-B-16-plus-240__laion400m_e32"
                
                "ViT-B-16__laion400m_e31"
                "ViT-B-16__laion400m_e32"
                
                "ViT-B-16__openai"
                
                "ViT-B-32__laion2b-s34b-b79k"
                "ViT-B-32__laion2b_e16"
                "ViT-B-32__laion400m_e31"
                "ViT-B-32__laion400m_e32"
                "ViT-B-32__openai"
            }
            search(legacyCompatibility: .inefficientCoreML) {
                "ViT-H-14-378-quickgelu__dfn5b"
                "ViT-H-14-quickgelu__dfn5b"
                "ViT-H-14__laion2b-s32b-b79k"
            }
            search(
                legacyCompatibilities: [
                    .visual : .inefficientCoreML,
                    .textual : .efficientCoreML
                ]
            ) {
                "ViT-L-14-336__openai"
                "ViT-L-14-quickgelu__dfn2b"
                "ViT-L-14__laion2b-s32b-b82k"
                "ViT-L-14__laion400m_e31"
                "ViT-L-14__laion400m_e32"
                "ViT-L-14__openai"
            }
            search(legacyCompatibility: .inefficientCoreML) {
                "ViT-L-16-SigLIP-256__webli"
                "ViT-L-16-SigLIP-384__webli"
                
                "ViT-SO400M-14-SigLIP-384__webli"
            }
            search {
                "XLM-Roberta-Base-ViT-B-32__laion5b_s13b_b90k"
            }
            search(legacyCompatibility: .inefficientCoreML) {
                "XLM-Roberta-Large-ViT-H-14__frozen_laion5b_s13b_b90k"
            }
            search {
                "nllb-clip-base-siglip__mrl"
                "nllb-clip-base-siglip__v1"
            }
            search(legacyCompatibility: .inefficientCoreML) {
                "nllb-clip-large-siglip__mrl"
                "nllb-clip-large-siglip__v1"
            }
            search {
                "ViT-B-16-SigLIP2__webli"
                "ViT-B-32-SigLIP2-256__webli"
            }
            search(legacyCompatibility: .inefficientCoreML) {
                "ViT-L-16-SigLIP2-256__webli"
                "ViT-L-16-SigLIP2-384__webli"
                "ViT-L-16-SigLIP2-512__webli"
                
                "ViT-SO400M-14-SigLIP2-378__webli"
                "ViT-SO400M-14-SigLIP2__webli"
                
                "ViT-SO400M-16-SigLIP2-256__webli"
                "ViT-SO400M-16-SigLIP2-384__webli"
                "ViT-SO400M-16-SigLIP2-512__webli"
            }
            search(
                legacyCompatibilities: [
                    // CoreML.Specification.Model exceeded maximum protobuf size of 2GB: 4635334187
                    .visual : .neuralNetworkCoreML,
                    .textual : .inefficientCoreML
                ]
            ) {
                "ViT-gopt-16-SigLIP2-256__webli"
                "ViT-gopt-16-SigLIP2-384__webli"
            }
            search(
                legacyCompatibilities: [
                    .visual : .inefficientCoreML,
                    .textual : .efficientCoreML
                ]
            ) {
                "LABSE-Vit-L-14"
            }
            search(
                legacyCompatibilities: [
                    .visual : .efficientCoreML,
                    .textual : .inefficientCoreML
                ]
            ) {
                "XLM-Roberta-Large-Vit-B-16Plus"
                "XLM-Roberta-Large-Vit-B-32"
            }
            search(legacyCompatibility: .inefficientCoreML) {
                "XLM-Roberta-Large-Vit-L-14"
            }
        },
        .characterRecognition: Array {
            immichApp(in: .characterRecognition, revisions: [ .revision2 ]) {
                "PP-OCRv6_medium"
                "PP-OCRv6_small"
                "PP-OCRv6_tiny"
            }
            
            // Failed to parse the model specification. Error: Unable to parse ML Program: in
            // operation MaxPool.0: ceil_mode must be False when pad_type is equal to same
            rapidOCR(legacyCompatibility: .neuralNetworkCoreML) {
                "PP-OCRv5_server"
            }
            rapidOCR {
                "PP-OCRv5_mobile"
                "EN__PP-OCRv5_mobile"
                "EL__PP-OCRv5_mobile"
                "KOREAN__PP-OCRv5_mobile"
                "LATIN__PP-OCRv5_mobile"
                "ESLAV__PP-OCRv5_mobile"
                "TH__PP-OCRv5_mobile"
            }
            
            if #available(macOS 15.0, *) {
                appleVision(
                    in: .characterRecognition,
                    modelCategories: [ .detection, .recognition ]
                )
            }
        },
    ]
}

fileprivate extension InferenceModelSuite {
    @available(macOS 15.0, *)
    static func appleVision(
        in category: Category,
        modelCategories: [ InferenceModel.Category ],
    ) -> Self {
        .init(
            category: category,
            name: "apple-vision",
            providers: [ nil : .apple ],
            revisions: [
                nil : modelCategories.reduce(into: [ : ]) {
                    $0[$1] = .init(
                        suiteCategory: category,
                        suiteName: "apple-vision",
                        category: $1,
                        revision: nil,
                        provider: .apple,
                        compatibility: .efficientCoreML
                    )
                }
            ]
        )
    }
}

fileprivate extension InferenceModelSuite {
    @ArrayBuilder<Self>
    static func immichApp(
        in category: Category,
        revisions: [ Revision ] = Revision.allCases,
        @ArrayBuilder<String> names: () -> [ String ]
    ) -> [ Self ] {
        for name in names() {
            .init(
                category: category,
                name: name,
                providers: revisions.reduce(into: [ : ]) {
                    $0[$1] = .immichApp
                },
                revisions: revisions.reduce(into: [ : ]) {
                    $0[$1] = InferenceModel.create(
                        suiteCategory: category,
                        suiteName: name,
                        revision: $1,
                        provider: .immichApp,
                        compatibility: .efficientCoreML
                    )
                }
            )
        }
    }
    
    @ArrayBuilder<Self>
    static func search(
        @ArrayBuilder<String> names: () -> [ String ]
    ) -> [ Self ] {
        for name in names() {
            .init(
                category: .search,
                name: name,
                providers: Revision.allCases.reduce(into: [ : ]) {
                    $0[$1] = .immichApp
                },
                revisions: Revision.allCases.reduce(into: [ : ]) {
                    $0[$1] = InferenceModel.create(
                        suiteCategory: .search,
                        suiteName: name,
                        revision: $1,
                        provider: .immichApp,
                        compatibility: .efficientCoreML
                    )
                }
            )
        }
    }
    
    @ArrayBuilder<Self>
    static func search(
        legacyCompatibility: InferenceModel.Compatibility,
        @ArrayBuilder<String> names: () -> [ String ]
    ) -> [ Self ] {
        for name in names() {
            .init(
                category: .search,
                name: name,
                providers: Revision.allCases.reduce(into: [ : ]) {
                    $0[$1] = .immichApp
                },
                revisions: [
                    .legacy: InferenceModel.create(
                        suiteCategory: .search,
                        suiteName: name,
                        revision: .legacy,
                        provider: .immichApp,
                        compatibility: legacyCompatibility
                    ),
                    .revision2: InferenceModel.create(
                        suiteCategory: .search,
                        suiteName: name,
                        revision: .revision2,
                        provider: .immichApp,
                        compatibility: .efficientCoreML
                    ),
                ]
            )
        }
    }
    
    @ArrayBuilder<Self>
    static func search(
        legacyCompatibilities: [ InferenceModel.Category : InferenceModel.Compatibility ],
        @ArrayBuilder<String> names: () -> [ String ]
    ) -> [ Self ] {
        for name in names() {
            .init(
                category: .search,
                name: name,
                providers: Revision.allCases.reduce(into: [ : ]) {
                    $0[$1] = .immichApp
                },
                revisions: [
                    .legacy: legacyCompatibilities.reduce(
                        into: [ : ]
                    ) { partialModels, compatibilityPair in
                        partialModels[compatibilityPair.key] = .init(
                            suiteCategory: .search,
                            suiteName: name,
                            category: compatibilityPair.key,
                            revision: .legacy,
                            provider: .immichApp,
                            compatibility: compatibilityPair.value
                        )
                    },
                    .revision2: InferenceModel.create(
                        suiteCategory: .search,
                        suiteName: name,
                        revision: .revision2,
                        provider: .immichApp,
                        compatibility: .efficientCoreML
                    ),
                ]
            )
        }
    }
}

fileprivate extension InferenceModelSuite {
    @ArrayBuilder<Self>
    static func rapidOCR(
        legacyCompatibility: InferenceModel.Compatibility = .efficientCoreML,
        @ArrayBuilder<String> names: () -> [ String ]
    ) -> [ Self ] {
        for name in names() {
            .init(
                category: .characterRecognition,
                name: name,
                providers: [
                    .legacy : .rapidOCR,
                    .revision2 : .immichApp
                ],
                revisions: [
                    .legacy: InferenceModel.create(
                        suiteCategory: .characterRecognition,
                        suiteName: name,
                        revision: .legacy,
                        provider: .rapidOCR,
                        compatibility: legacyCompatibility
                    ),
                    .revision2: InferenceModel.create(
                        suiteCategory: .characterRecognition,
                        suiteName: name,
                        revision: .revision2,
                        provider: .immichApp,
                        compatibility: .efficientCoreML
                    ),
                ]
            )
        }
    }
}

fileprivate extension InferenceModel {
    static func create(
        suiteCategory: InferenceModelSuite.Category,
        suiteName: String,
        revision: InferenceModelSuite.Revision?,
        provider: InferenceModelSuite.Provider,
        compatibility: Compatibility
    ) -> [ Category : Self ] {
        let categories: [ InferenceModel.Category ] = switch suiteCategory {
        case .facialRecognition, .characterRecognition:
            [ .detection, .recognition ]
        case .search:
            [ .textual, .visual ]
        }
        return categories.reduce(into: [ : ]) {
            $0[$1] = .init(
                suiteCategory: suiteCategory,
                suiteName: suiteName,
                category: $1,
                revision: revision,
                provider: provider,
                compatibility: compatibility
            )
        }
    }
}
