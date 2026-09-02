//
//  ComposeView.swift
//  PromptStudio
//

import SwiftUI
import SwiftData
import UIKit

struct ComposeView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var existing: Prompt?

    @State private var title: String = ""
    @State private var promptBody: String = ""
    @State private var category: String = "Cinematic"
    @State private var modelName: String = "Opus 4.7"
    @State private var modelPickerOpen: Bool = false
    @State private var isConjuring: Bool = false
    @State private var conjureError: String?
    @State private var variationsOpen: Bool = false
    @FocusState private var bodyFocused: Bool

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
                    VStack(alignment: .leading, spacing: 18) {
                        TextField("Untitled prompt", text: $title, axis: .vertical)
                            .font(.serifTitle(34))
                            .foregroundStyle(Theme.ink)
                            .lineLimit(3)

                        HStack(spacing: 10) {
                            categoryMenu
                            modelButton
                        }

                        Rectangle().fill(Theme.rule).frame(height: 1)

                        ZStack(alignment: .topLeading) {
                            if promptBody.isEmpty {
                                Text("Write the scene. Set the camera. Choose the mood…")
                                    .font(.serifBody(19))
                                    .italic()
                                    .foregroundStyle(Theme.inkFaint)
                                    .padding(.top, 8)
                            }
                            TextEditor(text: $promptBody)
                                .font(.serifBody(19))
                                .foregroundStyle(Theme.ink)
                                .lineSpacing(6)
                                .scrollContentBackground(.hidden)
                                .frame(minHeight: 320)
                                .focused($bodyFocused)
                        }

                        conjureCard

                        if let conjureError {
                            Text(conjureError)
                                .font(.serifBody(14))
                                .italic()
                                .foregroundStyle(Theme.burgundy)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 22)
                    .padding(.bottom, 60)
                }
            }
        }
        .sheet(isPresented: $modelPickerOpen) {
            ModelPickerView(selected: $modelName)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $variationsOpen) {
            VariationsView(
                mode: .conjure(
                    idea: title.trimmingCharacters(in: .whitespaces),
                    category: category,
                    modelName: modelName
                ),
                onPick: { body in
                    withAnimation(.easeOut(duration: 0.25)) { promptBody = body }
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                }
            )
        }
        .onAppear {
            if let existing {
                title = existing.title
                promptBody = existing.body
                category = existing.category
                modelName = existing.modelName
            } else {
                bodyFocused = true
            }
        }
    }

    private var topBar: some View {
        HStack {
            Button("Cancel") { dismiss() }
                .font(.serifBody(15))
                .foregroundStyle(Theme.inkSoft)
            Spacer()
            Text(existing == nil ? "New Prompt" : "Edit")
                .font(.monoLabel(11))
                .tracking(1.6)
                .foregroundStyle(Theme.inkFaint)
            Spacer()
            Button {
                save()
            } label: {
                Text("Save")
                    .font(.serifBody(15))
                    .italic()
                    .foregroundStyle(canSave ? Theme.paper : Theme.inkFaint)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Capsule().fill(canSave ? Theme.ink : Theme.rule))
            }
            .disabled(!canSave)
        }
    }

    private var categoryMenu: some View {
        Menu {
            ForEach(PromptCatalog.categories, id: \.self) { c in
                Button(c) { category = c }
            }
        } label: {
            HStack(spacing: 6) {
                Text(category.uppercased())
                    .font(.monoLabel(11))
                    .tracking(1.4)
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .bold))
            }
            .foregroundStyle(Theme.burgundy)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Capsule().stroke(Theme.burgundy.opacity(0.4), lineWidth: 1))
        }
    }

    private var modelButton: some View {
        Button { modelPickerOpen = true } label: {
            HStack(spacing: 6) {
                Text(modelName)
                    .font(.serifBody(13))
                    .italic()
                Image(systemName: "chevron.down")
                    .font(.system(size: 9, weight: .bold))
            }
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Capsule().stroke(Theme.rule, lineWidth: 1))
        }
    }

    // MARK: - Conjure

    private var conjureCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(Theme.burgundy.opacity(0.4), lineWidth: 1)
                    .frame(width: 38, height: 38)
                Image(systemName: isConjuring ? "hourglass" : "sparkles")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.burgundy)
                    .symbolEffect(.pulse, options: .repeating, isActive: isConjuring)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Conjure from your idea")
                    .font(.serifBody(15))
                    .italic()
                    .foregroundStyle(Theme.ink)
                Text(canConjure
                     ? "Expand the title into a cinematic prompt"
                     : "Type a one-line idea in the title first")
                    .font(.monoLabel(10))
                    .tracking(1.2)
                    .foregroundStyle(Theme.inkFaint)
            }
            Spacer(minLength: 0)

            HStack(spacing: 8) {
                Button {
                    conjure()
                } label: {
                    Text(isConjuring ? "Conjuring…" : "Conjure")
                        .font(.serifBody(13))
                        .italic()
                        .foregroundStyle(canConjure ? Theme.paper : Theme.inkFaint)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(canConjure ? Theme.burgundy : Theme.rule))
                }
                .disabled(!canConjure)
                .buttonStyle(PressableStyle())

                Button {
                    openVariations()
                } label: {
                    Text("× 3")
                        .font(.serifBody(13))
                        .italic()
                        .foregroundStyle(canConjure ? Theme.burgundy : Theme.inkFaint)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(
                            Capsule().stroke(canConjure ? Theme.burgundy.opacity(0.5) : Theme.rule, lineWidth: 1)
                        )
                }
                .disabled(!canConjure)
                .buttonStyle(PressableStyle())
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Theme.paperDeep)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Theme.rule, lineWidth: 1)
        )
    }

    private var canConjure: Bool {
        !isConjuring && !title.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func openVariations() {
        guard canConjure else { return }
        bodyFocused = false
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
        variationsOpen = true
    }

    private func conjure() {
        let idea = title.trimmingCharacters(in: .whitespaces)
        guard !idea.isEmpty else { return }
        bodyFocused = false
        conjureError = nil
        isConjuring = true
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()

        Task {
            do {
                let result = try await PromptAIService.conjure(idea: idea)
                withAnimation(.easeOut(duration: 0.25)) {
                    promptBody = result
                }
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            } catch {
                conjureError = error.localizedDescription
                UINotificationFeedbackGenerator().notificationOccurred(.error)
            }
            isConjuring = false
        }
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty
            && !promptBody.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private func save() {
        if let existing {
            existing.title = title
            existing.body = promptBody
            existing.category = category
            existing.modelName = modelName
            existing.updatedAt = Date()
        } else {
            let p = Prompt(title: title, category: category, modelName: modelName, body: promptBody)
            modelContext.insert(p)
        }
        try? modelContext.save()
        dismiss()
    }
}
