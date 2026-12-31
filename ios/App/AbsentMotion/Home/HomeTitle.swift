import AmApp
import SwiftUI

struct HomeTitle: View {
    private var purple: Color { Am.Accent }

    var body: some View {
        bubble
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("VeloFx")
    }

    private var bubble: some View {
        ZStack {
            // thick rounded outline: copies of the word pushed out in a circle
            ForEach(0..<16, id: \.self) { i in
                let angle = Double(i) * .pi / 8
                word.foregroundStyle(purple).offset(x: cos(angle) * 2.5, y: sin(angle) * 2.5)
            }
            word.foregroundStyle(LinearGradient(colors: [.white, .white, Am.AccentGlow], startPoint: .top, endPoint: .bottom))
        }
        .compositingGroup()
        .shadow(color: purple.opacity(0.7), radius: 8, y: 2)
    }

    private var word: some View {
        Text(verbatim: "VeloFx")
            .font(.system(size: 24, weight: .black, design: .rounded))
            .kerning(1.5)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }
}
