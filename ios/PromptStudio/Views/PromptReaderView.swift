//
//  PromptReaderView.swift
//  PromptStudio
//

import SwiftUI
import SwiftData
import UIKit

struct PromptReaderView: View {
    @Bindable var prompt: Prompt
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var modelPickerOpen: Bool = false
    @State private var copiedFlash: Bool = false
    @State private var editing: Bool = false
    @State private var isRemixing: Bool = false
    @State private var remixFlash: String?
    @State private var remixError: String?
    @State private var variationsOpen: Bool = false

    var body: some View {
        ZStack {
            Theme.paper.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    headerBar
                        .padding(.horizontal, 24)
                        .padding(.top, 8)

                    Rectangle().fill(Theme.ink).frame(height: 1)
                        .padding(.horizontal, 24)
                        .padding(.top, 14)

                    metadata
                        .padding(.horizontal, 24)
                        .padding(.top, 18)

                    Text(prompt.title)
                        .font(.serifTitle(40, weight: .regular))
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, 24)
                        .padding(.top, 10)
                        .padding(.bottom, 22)

                    Rectangle().fill(Theme.ink).frame(height: 1)
                        .padding(.horizontal, 24)

                    promptLabel
                        .padding(.horizontal, 24)
                        .padding(.top, 24)

                    bodyText
                        .padding(.horizontal, 24)
                        .padding(.top, 14)
                        .padding(.bottom, 40)

                    actionRow
                        .padding(.horizontal, 24)
                        .padding(.bottom, 60)
                }
            }
            .scrollIndicators(.hidden)

            if copiedFlash {
                topBanner("Copied to clipboard", icon: "checkmark")
                    .transition(.move(edge: .top).combined(with: .opacity))
            }

            if let remixFlash {
                topBanner(remixFlash, icon: "sparkles")
                    .transition(.move(edge: .top).combined(with: .opacity))
            }

            if isRemixing {
                remixOverlay
                    .transition(.opacity)
            }
        }
        .sheet(isPresented: $modelPickerOpen) {
            ModelPickerView(selected: $prompt.modelName)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $editing) {
            ComposeView(existing: prompt)
        }
        .sheet(isPresented: $variationsOpen) {
            VariationsView(
                mode: .remix(
                    source: prompt.body,
                    category: prompt.category,
                    modelName: prompt.modelName,
                    originalTitle: prompt.title
                )
            )
        }
    }

    // MARK: - Pieces

    private var headerBar: some View {
        HStack(spacing: 14) {
            Button { dismiss() } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Theme.ink)
                    .frame(width: 36, height: 36)
                    .background(Circle().stroke(Theme.rule, lineWidth: 1))
            }
            Spacer()
            Button { modelPickerOpen = true } label: {
                HStack(spacing: 6) {
                    Text(prompt.modelName)
                        .font(.serifBody(15))
                        .italic()
                    Image(systemName: "chevron.down")
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().stroke(Theme.rule, lineWidth: 1))
            }
            Spacer()
            Button {
                prompt.isFavorite.toggle()
                try? modelContext.save()
                let h = UIImpactFeedbackGenerator(style: .soft); h.impactOccurred()
            } label: {
                Image(systemName: prompt.isFavorite ? "bookmark.fill" : "bookmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(prompt.isFavorite ? Theme.accent : Theme.ink)
                    .frame(width: 36, height: 36)
                    .background(Circle().stroke(Theme.rule, lineWidth: 1))
            }
        }
    }

    private var metadata: some View {
        HStack(spacing: 8) {
            Text(prompt.category.uppercased())
                .font(.monoLabel(11))
                .tracking(1.6)
                .foregroundStyle(Theme.burgundy)
            Circle().fill(Theme.inkFaint).frame(width: 3, height: 3)
            Text(formattedDate)
                .font(.monoLabel(11))
                .tracking(1.6)
                .foregroundStyle(Theme.inkFaint)
            Spacer()
            Text("\(wordCount) WORDS")
                .font(.monoLabel(11))
                .tracking(1.6)
                .foregroundStyle(Theme.inkFaint)
        }
    }

    private var promptLabel: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("Prompt")
                .font(.serifTitle(22, weight: .regular))
                .italic()
                .foregroundStyle(Theme.ink)
            Rectangle().fill(Theme.rule).frame(height: 1)
        }
    }

    private var bodyText: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, para in
                Text(para)
                    .font(.serifBody(20))
                    .foregroundStyle(Theme.ink)
                    .lineSpacing(7)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var actionRow: some View {
        VStack(spacing: 12) {
            HStack(spacing: 10) {
                Button { remix() } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Remix")
                            .font(.serifBody(16))
                            .italic()
                    }
                    .foregroundStyle(Theme.paper)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Theme.burgundy)
                    )
                }
                .buttonStyle(PressableStyle())
                .disabled(isRemixing)

                Button {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    variationsOpen = true
                } label: {
                    HStack(spacing: 6) {
                        Text("× 3")
                            .font(.serifBody(16))
                            .italic()
                    }
                    .foregroundStyle(Theme.burgundy)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Theme.burgundy, lineWidth: 1)
                    )
                }
                .buttonStyle(PressableStyle())
                .disabled(isRemixing)
            }

            if let remixError {
                Text(remixError)
                    .font(.serifBody(13))
                    .italic()
                    .foregroundStyle(Theme.burgundy)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 12) {
                Button { copy() } label: {
                    actionLabel(icon: "doc.on.doc", title: "Copy")
                }
                .buttonStyle(PressableStyle())

                Button { editing = true } label: {
                    actionLabel(icon: "pencil", title: "Edit")
                }
                .buttonStyle(PressableStyle())

                Button { share() } label: {
                    actionLabel(icon: "square.and.arrow.up", title: "Share")
                }
                .buttonStyle(PressableStyle())
            }
        }
    }

    private func actionLabel(icon: String, title: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 13, weight: .semibold))
            Text(title).font(.serifBody(15)).italic()
        }
        .foregroundStyle(Theme.ink)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Theme.ink, lineWidth: 1)
        )
    }

    private func topBanner(_ text: String, icon: String) -> some View {
        VStack {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                Text(text)
                    .font(.serifBody(14)).italic()
            }
            .foregroundStyle(Theme.paper)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(Capsule().fill(Theme.ink))
            .padding(.top, 60)
            Spacer()
        }
    }

    private var remixOverlay: some View {
        ZStack {
            Theme.ink.opacity(0.35).ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: "sparkles")
                    .font(.system(size: 26, weight: .regular))
                    .foregroundStyle(Theme.burgundy)
                    .symbolEffect(.pulse, options: .repeating, isActive: true)
                Text("Remixing\u{2026}")
                    .font(.serifTitle(20))
                    .italic()
                    .foregroundStyle(Theme.ink)
            }
            .padding(.horizontal, 36)
            .padding(.vertical, 28)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Theme.paper)
            )
        }
    }

    // MARK: - Logic

    private var paragraphs: [String] {
        prompt.body
            .components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private var wordCount: Int {
        prompt.body.split { $0.isWhitespace || $0.isNewline }.count
    }

    private var formattedDate: String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, yyyy"
        return f.string(from: prompt.updatedAt).uppercased()
    }

    private func copy() {
        UIPasteboard.general.string = prompt.body
        let h = UINotificationFeedbackGenerator(); h.notificationOccurred(.success)
        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { copiedFlash = true }
        Task {
            try? await Task.sleep(for: .seconds(1.4))
            withAnimation(.easeOut(duration: 0.3)) { copiedFlash = false }
        }
    }

    private func remix() {
        guard !isRemixing else { return }
        remixError = nil
        isRemixing = true
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        let source = prompt.body
        let category = prompt.category
        let modelName = prompt.modelName
        let originalTitle = prompt.title

        Task {
            do {
                async let bodyTask = PromptAIService.remix(source)
                let newBody = try await bodyTask
                let newTitle: String
                if let t = try? await PromptAIService.suggestTitle(for: newBody), !t.isEmpty {
                    newTitle = t
                } else {
                    newTitle = "\(originalTitle) \u{2014} Remix"
                }
                let p = Prompt(title: newTitle, category: category, modelName: modelName, body: newBody)
                modelContext.insert(p)
                try? modelContext.save()
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    isRemixing = false
                    remixFlash = "Saved as new remix"
                }
                try? await Task.sleep(for: .seconds(1.6))
                withAnimation(.easeOut(duration: 0.3)) { remixFlash = nil }
            } catch {
                remixError = error.localizedDescription
                UINotificationFeedbackGenerator().notificationOccurred(.error)
                withAnimation(.easeOut(duration: 0.2)) { isRemixing = false }
            }
        }
    }

    private func share() {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.keyWindow?.rootViewController else { return }
        let av = UIActivityViewController(activityItems: [prompt.body], applicationActivities: nil)
        root.present(av, animated: true)
    }
}
