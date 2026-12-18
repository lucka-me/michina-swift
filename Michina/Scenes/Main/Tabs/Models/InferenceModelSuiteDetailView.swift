//
//  InferenceModelSuiteDetailView.swift
//  Michina
//
//  Created by Lucka on 2026-05-20.
//

import Magearna
import SwiftUI

struct InferenceModelSuiteDetailView : View {
    @Environment(\.alert) private var alert
    @Environment(\.openWindow) private var openWindow
    
    @State private var cache = InferenceService.default.cache
    @State private var settings = InferenceServiceSettings.shared
    
    private let suite: InferenceModelSuite
    
    init(suite: InferenceModelSuite) {
        self.suite = suite
    }
    
    var body: some View {
        Form {
            glanceSection
            linksSection
            
            if let progress = cache.fetchProgresses[suite] {
                Section("InferenceModelSuiteDetailView.Download") {
                    ProgressView(progress)
                }
            }
            
            ForEach(InferenceModel.Category.allCases) { category in
                if let model = suite.models(settings.modelRevision)[category] {
                    section(model: model)
                }
            }
        }
        .formStyle(.grouped)
    }
}

fileprivate extension InferenceModelSuiteDetailView {
    @ViewBuilder
    var glanceSection: some View {
        Section {
            Text(suite.name)
                .monospaced()
                .textSelection(.enabled)
            
            if let provider = suite.provider(settings.modelRevision) {
                LabeledContent("InferenceModelSuiteDetailView.Glance.Provider") {
                    Text(provider.titleKey)
                }
            }
        }
        .buttonStyle(.link)
    }
    
    @ViewBuilder
    var linksSection: some View {
        Section {
            if let homepageURL {
                Link(
                    "InferenceModelSuiteDetailView.Links.Homepage",
                    destination: homepageURL
                )
            }
            if !suite.isBuiltin {
                let directoryURL = suite.directoryURL(
                    in: cache.cacheDirectory,
                    revision: settings.modelRevision
                )
                if FileManager.default.fileExists(at: directoryURL) {
                    Button("InferenceModelSuiteDetailView.Links.OpenDirectory") {
                        NSWorkspace.shared.open(directoryURL)
                    }
                }
            }
            
            Button("InferenceModelSuiteDetailView.Links.RunInference") {
                openWindow(
                    value: InferenceScene.Request(
                        category: suite.category,
                        suiteName: suite.name
                    )
                )
            }
        }
        .buttonStyle(.link)
    }
    
    var homepageURL: URL? {
        let endpoint: InferenceModelSuite.Provider.Endpoint?
        endpoint = switch suite.provider(settings.modelRevision) {
        case .immichApp: settings.immichAppEndpoint
        case .rapidOCR: .rapidOCR
        case .apple: .apple
        default: nil
        }
        return endpoint?.homepageURL(of: suite)
    }
}

fileprivate extension InferenceModelSuiteDetailView {
    @ViewBuilder
    func section(model: InferenceModel) -> some View {
        Section {
            if model.isBuiltin {
                Text("InferenceModelSuiteDetailView.Model.Builtin")
            } else {
                if let size = model.contentSize(in: cache.cacheDirectory) {
                    LabeledContent(
                        "InferenceModelSuiteDetailView.Model.ContentSize",
                        value: size,
                        format: .byteCount(style: .file)
                    )
                }
                
                LabeledContent("InferenceModelSuiteDetailView.Model.Compatibility") {
                    Text(model.compatibility.titleKey)
                        .foregroundStyle(model.compatibility.color)
                        .help(model.compatibility.helpTitleKey)
                }
                
                if cache.sessions[model] != nil {
                    LabeledContent("InferenceModelSuiteDetailView.Model.Loaded") {
                        Button("InferenceModelSuiteDetailView.Model.Unload") {
                            cache.unload(for: model)
                        }
                    }
                } else if let progress = cache.loadProgresses[model] {
                    ProgressView(progress)
                } else {
                    LabeledContent("InferenceModelSuiteDetailView.Model.NotLoaded") {
                        Button("InferenceModelSuiteDetailView.Model.Load") {
                            alert.whenTrying {
                                let _ = try await cache.load(for: model)
                            }
                        }
                    }
                }
            }
        } header: {
            Label(model.category)
        }
    }
}

fileprivate extension InferenceModel {
    func contentSize(in cacheDirectory: URL) -> Int64? {
        let directoryURL = self.directoryURL(in: cacheDirectory)
        let fileManager = FileManager.default
        guard
            fileManager.fileExists(at: directoryURL),
            let urls = try? fileManager.contentsOfDirectory(
                at: directoryURL,
                includingPropertiesForKeys: [ .fileSizeKey ]
            )
        else {
            return nil
        }
        return urls.reduce(0) { accumulated, url in
            guard
                let values = try? url.resourceValues(forKeys: [ .fileSizeKey ]),
                let value = values.fileSize
            else {
                return accumulated
            }
            return accumulated + .init(value)
        }
    }
}
