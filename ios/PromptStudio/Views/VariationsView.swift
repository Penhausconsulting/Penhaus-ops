//
//  VariationsView.swift
//  PromptStudio
//

import SwiftUI
import SwiftData
import UIKit

enum VariationsMode {
    case conjure(idea: String, category: String, modelName: String)
    case remix(source: String, category: String, modelName: String, originalTitle: String)

    var headline: String {
        switch self {
        case .conjure: "Three Conjurings"
        case .remix:   "Three Remixes"
        }
    }

    var subhead: String {
        switch self {
        case .conjure: "Three cinematic interpretations of your idea. Pick one to use."
        case .remix:   "Three new directions for this prompt. Save the ones you love."
        }
    }
}

struct VariationsView: View {
    let mode: VariationsMode
    /// Called for `.conjure` when a card is picked (returns the body text).
    var onPick: ((String) -> Void)?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var slots: [VariationSlot] = (0..<3).map { _ in .init() }

    private static let registerLabels = ["Intimate", "Bold", "Dreamlike"]

    var body: some View {
        ZStack {
            Theme.paper.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                topBar
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                Rectangle().fill(Theme.rule).frame(height: 1)
                    .padding(.top, 12)

                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(mode.headline)
                            .font(.serifTitle(30))
                            .foregroundStyle(Theme.ink)
                        Text(mode.subhead)
                            .font(.serifBody(15))
                            .italic()
                            .foregroundStyle(Theme.inkSoft)
                            .padding(.bottom, 6)

                        ForEach(Array(slots.enumerated()), id: \.offset) { idx, slot in
                            card(index: idx, slot: slot)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 22)
                    .padding(.bottom, 60)
                }
            }
        }
        .task { await generate() }
    }

    // MARK: - Pieces

    private var topBar: some View {
        HStack {
            Button("Close") { dismiss() }
                .font(.serifBody(15))
                .foregroundStyle(Theme.inkSoft)
            Spacer()
            Text("VARIATIONS")
                .font(.monoLabel(11))
                .tracking(1.6)
                .foregroundStyle(Theme.inkFaint)
            Spacer()
            Color.clear.frame(width: 50, height: 1)
        }
    }

    private func card(index: Int, slot: VariationSlot) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Text(Self.registerLabels[safe: index] ?? "Variation")
                    .font(.monoLabel(11))
                    .tracking(1.6)
                    .foregroundStyle(Theme.burgundy)
                Rectangle().fill(Theme.rule).frame(height: 1)
                Text(String(format: "0%d", index + 1))
                    .font(.monoLabel(11))
                    .tracking(1.6)
                    .foregroundStyle(Theme.inkFaint)
            }

            switch slot.state {
            case .loading:
                ShimmerLines(count: 5)
            case .failed(let message):
                Text(message)
                    .font(.serifBody(14))
                    .italic()
                    .foregroundStyle(Theme.burgundy)
                Button {
                    Task { await regenerate(at: index) }
                } label: {
                    Text("Try again")
                        .font(.serifBody(13))
                        .italic()
                        .foregroundStyle(Theme.paper)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(Theme.ink))
                }
                .buttonStyle(PressableStyle())
            case .ready(let body):
                Text(body)
                    .font(.serifBody(15))
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(5)
                    .lineLimit(8)
                    .truncationMode(.tail)

                HStack(spacing: 10) {
                    actionButton(for: index, body: body)
                    Spacer()
                    Button {
                        UIPasteboard.general.string = body
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                    } label: {
                        Image(systemName: "doc.on.doc")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.ink)
                            .frame(width: 36, height: 36)
                            .background(Circle().stroke(Theme.rule, lineWidth: 1))
                    }
                    .buttonStyle(PressableStyle())
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Theme.paperDeep)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Theme.rule, lineWidth: 1)
        )
    }

    @ViewBuilder
    private func actionButton(for index: Int, body: String) -> some View {
        switch mode {
        case .conjure:
            Button {
                onPick?(body)
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                dismiss()
            } label: {
                primaryLabel(slots[index].saved ? "Selected" : "Use this")
            }
            .buttonStyle(PressableStyle())
        case .remix(_, let category, let modelName, let originalTitle):
            Button {
                saveAsPrompt(body: body, category: category, modelName: modelName, originalTitle: originalTitle, at: index)
            } label: {
                primaryLabel(slots[index].saved ? "Saved" : "Save as prompt")
            }
            .buttonStyle(PressableStyle())
            .disabled(slots[index].saved)
        }
    }

    private func primaryLabel(_ text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.system(size: 12, weight: .semibold))
            Text(text)
                .font(.serifBody(14))
                .italic()
        }
        .foregroundStyle(Theme.paper)
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(Capsule().fill(Theme.burgundy))
    }

    // MARK: - Logic

    private func generate() async {
        let registers = PromptAIService.variationRegisters
        await withTaskGroup(of: (Int, Result<String, Error>).self) { group in
            for i in 0..<3 {
                let register = registers[i % registers.count]
                group.addTask { @MainActor in
                    do {
                        let body = try await self.run(register: register)
                        return (i, .success(body))
                    } catch {
                        return (i, .failure(error))
                    }
                }
            }
            for await (i, result) in group {
                switch result {
                case .success(let body):
                    withAnimation(.easeOut(duration: 0.25)) {
                        slots[i].state = .ready(body)
                    }
                case .failure(let err):
                    slots[i].state = .failed(err.localizedDescription)
                }
            }
        }
    }

    private func regenerate(at index: Int) async {
        slots[index].state = .loading
        let register = PromptAIService.variationRegisters[index % PromptAIService.variationRegisters.count]
        do {
            let body = try await run(register: register)
            withAnimation(.easeOut(duration: 0.25)) {
                slots[index].state = .ready(body)
            }
        } catch {
            slots[index].state = .failed(error.localizedDescription)
        }
    }

    private func run(register: String) async throws -> String {
        switch mode {
        case .conjure(let idea, _, _):
            return try await PromptAIService.conjureVariation(idea: idea, register: register)
        case .remix(let source, _, _, _):
            return try await PromptAIService.remixVariation(source, register: register)
        }
    }

    private func saveAsPrompt(body: String, category: String, modelName: String, originalTitle: String, at index: Int) {
        let baseTitle = "\(originalTitle) — \(Self.registerLabels[safe: index] ?? "Remix")"
        let p = Prompt(title: baseTitle, category: category, modelName: modelName, body: body)
        modelContext.insert(p)
        try? modelContext.save()
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
            slots[index].saved = true
        }

        // Refine title in background
        Task { @MainActor in
            if let t = try? await PromptAIService.suggestTitle(for: body), !t.isEmpty {
                p.title = t
                try? modelContext.save()
            }
        }
    }
}

// MARK: - Slot

private struct VariationSlot {
    enum State {
        case loading
        case ready(String)
        case failed(String)
    }
    var state: State = .loading
    var saved: Bool = false
}

// MARK: - Shimmer

private struct ShimmerLines: View {
    let count: Int
    @State private var phase: CGFloat = -1

    var body: some View {
        VStack(alignment: .leading, spacing: 9) {
            ForEach(0..<count, id: \.self) { i in
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(Theme.rule)
                    .frame(height: 12)
                    .frame(maxWidth: .infinity)
                    .padding(.trailing, i == count - 1 ? 80 : 0)
                    .overlay(
                        GeometryReader { proxy in
                            LinearGradient(
                                colors: [
                                    Color.clear,
                                    Theme.paper.opacity(0.7),
                                    Color.clear
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            .frame(width: proxy.size.width * 0.4)
                            .offset(x: phase * proxy.size.width)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                    )
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 1.4).repeatForever(autoreverses: false)) {
                phase = 1.6
            }
        }
    }
}

private extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
