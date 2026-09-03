import SwiftUI

struct PreflightChecklistView: View {
    @State private var items: [ChecklistItem]

    init(items: [ChecklistItem] = .preflightDefaults) {
        _items = State(initialValue: items)
    }

    private var doneCount: Int { items.filter(\.isDone).count }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Text("PRE-FLIGHT").font(Theme.label())
                        .foregroundStyle(Theme.dim)
                    Spacer()
                    Text("\(doneCount)/\(items.count)")
                        .font(Theme.numeral(18))
                        .foregroundStyle(doneCount == items.count ? Theme.good : Theme.accent)
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 8)

                List {
                    ForEach($items) { $item in
                        Button {
                            item.isDone.toggle()
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: item.isDone ? "checkmark.square.fill" : "square")
                                    .foregroundStyle(item.isDone ? Theme.good : Theme.dim)
                                    .font(.system(size: 20))
                                Text(item.text)
                                    .font(Theme.label(14))
                                    .foregroundStyle(item.isDone ? Theme.dim : Theme.text)
                                    .strikethrough(item.isDone)
                                Spacer()
                            }
                        }
                        .listRowBackground(Theme.background)
                        .listRowSeparatorTint(Theme.hairline)
                    }
                }
                .scrollContentBackground(.hidden)
                .listStyle(.plain)
            }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    PreflightChecklistView()
}
