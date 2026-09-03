import SwiftUI

struct ShotListView: View {
    let presets: [ShotPreset]

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(presets) { preset in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(preset.name.uppercased())
                                    .font(Theme.numeral(20))
                                    .foregroundStyle(Theme.text)
                                Spacer()
                                Text(preset.move)
                                    .font(Theme.label())
                                    .foregroundStyle(Theme.accent)
                            }
                            Text(preset.note)
                                .font(Theme.label(11))
                                .foregroundStyle(Theme.dim)
                        }
                        .padding(.vertical, 16)
                        .padding(.horizontal, 20)
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Divider().background(Theme.hairline)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ShotListView(presets: .documentaryDefaults)
}
