//
//  LibraryView.swift
//  PromptStudio
//

import SwiftUI
import SwiftData

struct LibraryView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: [SortDescriptor(\Prompt.updatedAt, order: .reverse)]) private var prompts: [Prompt]

    @State private var selectedCategory: String = "All"
    @State private var search: String = ""
    @State private var composing: Bool = false
    @State private var openedPrompt: Prompt?

    private var categories: [String] { ["All", "Favorites"] + PromptCatalog.categories }

    private var filtered: [Prompt] {
        prompts.filter { p in
            let catOK: Bool = {
                switch selectedCategory {
                case "All": return true
                case "Favorites": return p.isFavorite
                default: return p.category == selectedCategory
                }
            }()
            let searchOK = search.isEmpty
                || p.title.localizedStandardContains(search)
                || p.body.localizedStandardContains(search)
            return catOK && searchOK
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.paper.ignoresSafeArea()
                ScrollView {
                    LazyVStack(spacing: 0) {
                        masthead
                        categoryStrip
                        if filtered.isEmpty {
                            emptyState
                        } else {
                            ForEach(Array(filtered.enumerated()), id: \.element.id) { index, prompt in
                                PromptRow(prompt: prompt, index: index + 1)
                                    .contentShape(Rectangle())
                                    .onTapGesture { openedPrompt = prompt }
                                Divider().background(Theme.rule)
                                    .padding(.horizontal, 24)
                            }
                        }
                        Spacer(minLength: 120)
                    }
                }
                .scrollIndicators(.hidden)

                VStack {
                    Spacer()
                    composeButton
                        .padding(.bottom, 24)
                }
            }
            .navigationBarHidden(true)
            .searchable(text: $search, prompt: "Search prompts")
            .onAppear(perform: seedIfNeeded)
            .sheet(isPresented: $composing) {
                ComposeView()
            }
            .sheet(item: $openedPrompt) { prompt in
                PromptReaderView(prompt: prompt)
            }
        }
    }

    // MARK: - Sections

    private var masthead: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("VOL. I — \(currentIssue())")
                    .font(.monoLabel(11))
                    .tracking(1.6)
                    .foregroundStyle(Theme.inkFaint)
                Spacer()
                Text("\(prompts.count) PROMPTS")
                    .font(.monoLabel(11))
                    .tracking(1.6)
                    .foregroundStyle(Theme.inkFaint)
            }
            .padding(.top, 8)

            Rectangle().fill(Theme.ink).frame(height: 1)
                .padding(.top, 6)

            HStack(alignment: .firstTextBaseline) {
                Text("Prompt")
                    .font(.serifTitle(56, weight: .regular))
                    .foregroundStyle(Theme.ink)
                Text("Studio.")
                    .font(.serifTitle(56, weight: .regular))
                    .italic()
                    .foregroundStyle(Theme.burgundy)
                Spacer()
            }
            .padding(.top, 18)

            Text("A curated library of cinematic prompts for the new wave of generative film.")
                .font(.serifBody(17))
                .foregroundStyle(Theme.inkSoft)
                .lineSpacing(3)
                .padding(.top, 4)
                .padding(.trailing, 40)

            Rectangle().fill(Theme.ink).frame(height: 1)
                .padding(.top, 22)
        }
        .padding(.horizontal, 24)
    }

    private var categoryStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                ForEach(categories, id: \.self) { cat in
                    let selected = cat == selectedCategory
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            selectedCategory = cat
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Text(cat.uppercased())
                                .font(.monoLabel(11))
                                .tracking(1.4)
                                .foregroundStyle(selected ? Theme.ink : Theme.inkFaint)
                            Rectangle()
                                .fill(selected ? Theme.burgundy : .clear)
                                .frame(height: 2)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 14)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .contentMargins(.horizontal, 16, for: .scrollContent)
        .background(Theme.paper)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Text("—")
                .font(.serifTitle(40))
                .foregroundStyle(Theme.inkFaint)
            Text("Nothing yet on these pages.")
                .font(.serifBody(17))
                .italic()
                .foregroundStyle(Theme.inkSoft)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 80)
    }

    private var composeButton: some View {
        Button {
            composing = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "pencil.line")
                    .font(.system(size: 15, weight: .semibold))
                Text("New Prompt")
                    .font(.serifBody(16))
                    .italic()
            }
            .foregroundStyle(Theme.paper)
            .padding(.horizontal, 22)
            .padding(.vertical, 14)
            .background(
                Capsule().fill(Theme.ink)
                    .shadow(color: .black.opacity(0.18), radius: 18, y: 8)
            )
        }
        .buttonStyle(PressableStyle())
    }

    // MARK: - Helpers

    private func currentIssue() -> String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: Date()).uppercased()
    }

    private func seedIfNeeded() {
        guard prompts.isEmpty else { return }
        for seed in PromptCatalog.seeds {
            let p = Prompt(
                title: seed.title,
                category: seed.category,
                modelName: seed.model,
                body: seed.body
            )
            modelContext.insert(p)
        }
        try? modelContext.save()
    }
}

// MARK: - Row

private struct PromptRow: View {
    let prompt: Prompt
    let index: Int

    var body: some View {
        HStack(alignment: .top, spacing: 18) {
            Text(String(format: "%02d", index))
                .font(.monoLabel(12))
                .tracking(1.2)
                .foregroundStyle(Theme.inkFaint)
                .frame(width: 28, alignment: .leading)
                .padding(.top, 6)

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Text(prompt.category.uppercased())
                        .font(.monoLabel(10))
                        .tracking(1.6)
                        .foregroundStyle(Theme.burgundy)
                    Circle().fill(Theme.inkFaint).frame(width: 3, height: 3)
                    Text(prompt.modelName.uppercased())
                        .font(.monoLabel(10))
                        .tracking(1.6)
                        .foregroundStyle(Theme.inkFaint)
                    if prompt.isFavorite {
                        Image(systemName: "bookmark.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(Theme.accent)
                    }
                }

                Text(prompt.title)
                    .font(.serifTitle(26, weight: .regular))
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Text(prompt.body.replacingOccurrences(of: "\n", with: " "))
                    .font(.serifBody(15))
                    .foregroundStyle(Theme.inkSoft)
                    .lineSpacing(2)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)
                    .padding(.top, 2)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 22)
    }
}

struct PressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
