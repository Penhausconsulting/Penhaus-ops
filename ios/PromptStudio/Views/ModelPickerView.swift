//
//  ModelPickerView.swift
//  PromptStudio
//

import SwiftUI

struct ModelPickerView: View {
    @Binding var selected: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Theme.paper.ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                Text("Choose a model")
                    .font(.serifTitle(28))
                    .italic()
                    .foregroundStyle(Theme.ink)
                    .padding(.horizontal, 24)
                    .padding(.top, 14)

                Text("Tag the engine this prompt was tuned for.")
                    .font(.serifBody(15))
                    .foregroundStyle(Theme.inkSoft)
                    .padding(.horizontal, 24)
                    .padding(.top, 4)

                Rectangle().fill(Theme.rule).frame(height: 1)
                    .padding(.horizontal, 24)
                    .padding(.top, 18)

                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(PromptCatalog.models, id: \.self) { model in
                            Button {
                                selected = model
                                let h = UIImpactFeedbackGenerator(style: .soft); h.impactOccurred()
                                dismiss()
                            } label: {
                                HStack {
                                    Text(model)
                                        .font(.serifTitle(20))
                                        .foregroundStyle(Theme.ink)
                                    Spacer()
                                    if model == selected {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundStyle(Theme.burgundy)
                                    }
                                }
                                .padding(.horizontal, 24)
                                .padding(.vertical, 16)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            Divider().background(Theme.rule).padding(.horizontal, 24)
                        }
                    }
                    .padding(.top, 4)
                }
            }
        }
    }
}
