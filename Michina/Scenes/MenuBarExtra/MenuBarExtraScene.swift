//
//  MenuBarExtraScene.swift
//  Michina
//
//  Created by Lucka on 2026-06-08.
//

import Magearna
import SwiftUI

struct MenuBarExtraScene : Scene {
    @State private var settings = AppSettings.shared
    
    var body: some Scene {
        MenuBarExtra(isInserted: $settings.insertMenuBarExtra) {
            VStack(alignment: .leading, spacing: Self.windowCornerRadius / 2) {
                WebServiceBlock()
                    .blockStyle()
                
                InferenceServiceBlock()
                    .blockStyle()
                
                LinksBlock()
                    .blockStyle()
            }
            .padding(Self.windowCornerRadius / 2)
            .containerShape(.rect(cornerRadius: Self.windowCornerRadius))
        } label: {
            MenuBarExtraLabel()
        }
        .menuBarExtraStyle(.window)
    }
}

fileprivate extension MenuBarExtraScene {
    static var windowCornerRadius: CGFloat {
        if #available(macOS 26, *) {
            16
        } else {
            8
        }
    }
}

@MainActor
@Observable
fileprivate final class SceneValues {
    private struct Storage {
        @AppStorage("MenuBarExtraScene.PresentCetrgory")
        var presentCategory: InferenceModelSuite.Category?
    }
    
    static let shared = SceneValues()
    
    var presentCategory: InferenceModelSuite.Category? {
        didSet { storage.presentCategory = presentCategory }
    }
    
    private let storage = Storage()
    
    private init() {
        self.presentCategory = storage.presentCategory
    }
}

fileprivate struct MenuBarExtraLabel : View {
    @State private var values = SceneValues.shared
    
    @State private var service = WebService.shared
    @State private var metrics = InferenceServiceMetrics.shared
    
    var body: some View {
        Label(value, format: .number, systemImage: systemImage)
            .monospaced()
            .symbolVariant(.fill)
            .labelStyle(.titleAndIcon)
    }
    
    private var value: Int {
        metrics.runningPipelineCounts[values.presentCategory]?.last?.count ?? 0
    }
    
    private var systemImage: String {
        service.status.isRunning ? "sparkles.rectangle.stack" : "pause"
    }
}

fileprivate struct WebServiceBlock : View {
    @State private var service = WebService.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                Text("MenuBarExtraScene.WebService")
                
                Spacer()
                
                Toggle(
                    "MenuBarExtraScene.WebService.Toggle",
                    isOn: .init(
                        get: { service.status.isRunning },
                        set: { let _ = Task(operation: $0 ? service.start : service.stop) }
                    )
                )
                .toggleStyle(.switch)
                .controlSize(.mini)
                .labelsHidden()
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            
            HStack {
                Text("MenuBarExtraScene.WebService.Clients \(service.clientMetrics.count)")
                
                Spacer()
                
                switch service.status {
                case .paused:
                    Text("MenuBarExtraScene.WebService.Paused")
                case .running(let port):
                    Text("MenuBarExtraScene.WebService.Running \(port, format: .port)")
                }
            }
            .font(.callout)
            .foregroundStyle(.secondary)
        }
        .monospaced()
    }
}

fileprivate struct InferenceServiceBlock : View {
    @State private var values = SceneValues.shared
    
    @State private var metrics = InferenceServiceMetrics.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                Text("MenuBarExtraScene.InferenceService")
                
                Spacer()
                
                Picker("MenuBarExtraScene.InferenceService.Picker", selection: $values.presentCategory) {
                    Text("InferenceModelSuite.Category.All")
                        .tag(InferenceModelSuite.Category?.none)
                    
                    ForEach(InferenceModelSuite.Category.allCases) { category in
                        Label(category)
                            .tag(category)
                    }
                    .labelStyle(.iconOnly)
                }
                .pickerStyle(.segmented)
                .controlSize(.mini)
                .labelsHidden()
            }
            .font(.caption)
            .foregroundStyle(.secondary)
            
            row(metric: metrics.pipelines[values.presentCategory]!)
            
            PipelineCountChart(
                counts: metrics.runningPipelineCounts[values.presentCategory]!,
                style: .compact
            )
            .frame(height: 60)
        }
        .monospaced()
    }
    
    @ViewBuilder
    func row(metric: InferencePipelineMetric) -> some View {
        HStack(alignment: .center) {
            Text(
                metric.totalCount,
                format: .number.grouping(.never).precision(.integerLength(6...))
            )
            .font(.system(size: 24, weight: .medium))
            
            Spacer()
            
            Grid(alignment: .leading, horizontalSpacing: 6) {
                GridRow {
                    Text("ResultCount.Success")
                    Text(metric.successCount, format: .number)
                        .gridColumnAlignment(.trailing)
                }
                .foregroundStyle(metric.successCount > 0 ? .green : .secondary)
                GridRow {
                    Text("ResultCount.Failure")
                    Text(metric.failureCount, format: .number)
                }
                .foregroundStyle(metric.failureCount > 0 ? .red : .secondary)
            }
            .font(.caption)
        }
    }
}

fileprivate struct LinksBlock : View {
    @Environment(\.openSettings) private var openSettings
    @Environment(\.openWindow) private var openWindow
    
    var body: some View {
        HStack(alignment: .center) {
            Button("MenuBarExtraScene.Links.OpenApp") {
                openWindow(id: MainScene.id)
            }
            
            SettingsLink()
                .labelStyle(.iconOnly)
            
            Spacer()
            
            Button("MenuBarExtraScene.Links.Quit", role: .destructive) {
                NSApplication.shared.terminate(nil)
            }
        }
        .buttonStyle(.bordered)
    }
}

fileprivate extension View {
    func blockStyle() -> some View {
        self
            .lineLimit(1)
            .padding(8)
            .background {
                RoundedRectangle(
                    cornerRadius: MenuBarExtraScene.windowCornerRadius / 2,
                    style: .continuous
                )
                .fill(.thinMaterial.opacity(0.5))
                .stroke(.separator)
            }
    }
}
