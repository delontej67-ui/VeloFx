import AmApp
import SwiftUI

struct HomeTitle: View {
    private let purple = Color(red: 0.545, green: 0.239, blue: 1.0)

    var body: some View {
        ZStack {
            // thick rounded outline: copies of the word pushed out in a circle
            ForEach(0..<16, id: \.self) { i in
                let angle = Double(i) * .pi / 8
                word.foregroundStyle(purple).offset(x: cos(angle) * 3.5, y: sin(angle) * 3.5)
            }
            word.foregroundStyle(LinearGradient(colors: [.white, .white, Color(red: 0.82, green: 0.70, blue: 1.0)], startPoint: .top, endPoint: .bottom))
        }
        .compositingGroup()
        .shadow(color: purple.opacity(0.7), radius: 8, y: 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("VeloFx")
    }

    private var word: some View {
        Text(verbatim: "VeloFx")
            .font(.system(size: 31, weight: .black, design: .rounded))
            .kerning(1.5)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }
}
