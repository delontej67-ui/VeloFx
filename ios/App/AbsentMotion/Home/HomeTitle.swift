import AmApp
import SwiftUI

struct HomeTitle: View {
    private let purple = Color(red: 0.545, green: 0.239, blue: 1.0)

    var body: some View {
        HStack(spacing: 8) {
            logo
            bubble
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("VeloFx")
    }

    private var logo: some View {
        Path { p in
            p.addLines([(0, 0), (10, 0), (15, 17), (20, 0), (30, 0), (20, 28), (10, 28)].map { CGPoint(x: $0.0, y: $0.1) })
            p.closeSubpath()
        }
        .fill(LinearGradient(colors: [Color(red: 0.71, green: 0.55, blue: 1.0), purple], startPoint: .top, endPoint: .bottom))
        .scaleEffect(0.75).frame(width: 23, height: 21)
    }

    private var bubble: some View {
        ZStack {
            // thick rounded outline: copies of the word pushed out in a circle
            ForEach(0..<16, id: \.self) { i in
                let angle = Double(i) * .pi / 8
                word.foregroundStyle(purple).offset(x: cos(angle) * 2.5, y: sin(angle) * 2.5)
            }
            word.foregroundStyle(LinearGradient(colors: [.white, .white, Color(red: 0.82, green: 0.70, blue: 1.0)], startPoint: .top, endPoint: .bottom))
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
