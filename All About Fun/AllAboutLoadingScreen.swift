import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct AllAboutLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Фон: logo + затемнение
                Image("logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.45))

                VStack {
                    Spacer()
                    // Пульсирующий логотип
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.38)
                        .scaleEffect(pulse ? 1.02 : 0.82)
                        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                        .animation(
                            Animation.easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                            value: pulse
                        )
                        .onAppear { pulse = true }
                        .padding(.bottom, 36)
                    // Прогрессбар и проценты
                    VStack(spacing: 14) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(radius: 1)
                        AllAboutProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.52, height: 10)
                    }
                    .padding(14)
                    .background(Color.black.opacity(0.22))
                    .cornerRadius(14)
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct AllAboutBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct AllAboutProgressBar: View {
    let value: Double
    @State private var waveOffset: CGFloat = 0
    @State private var liquidOffset: CGFloat = 0
    @State private var bubbles: [LiquidBubble] = []
    @State private var glowIntensity: Double = 0.5

    var body: some View {
        GeometryReader { geometry in
            progressContainer(in: geometry)
                .onAppear {
                    startWaveAnimation()
                    startLiquidAnimation()
                    startGlowAnimation()
                    generateBubbles(width: geometry.size.width)
                }
        }
    }

    private func progressContainer(in geometry: GeometryProxy) -> some View {
        ZStack(alignment: .leading) {
            backgroundTrack(height: geometry.size.height)
            liquidProgressTrack(in: geometry)
            bubblesOverlay(in: geometry)
            waveOverlay(in: geometry)
        }
    }

    private func backgroundTrack(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height / 2)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#0F0F23"), Color(hex: "#1A1A2E"), Color(hex: "#16213E"),
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(height: height)
            .overlay(
                RoundedRectangle(cornerRadius: height / 2)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#00FFFF").opacity(0.4),
                                Color(hex: "#FF1493").opacity(0.3),
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1.0
                    )
            )
            .shadow(color: Color.black.opacity(0.6), radius: 8, y: 4)
    }

    private func liquidProgressTrack(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Основной жидкостный градиент
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#00FFFF").opacity(0.9),
                            Color(hex: "#1E90FF").opacity(0.8),
                            Color(hex: "#FF1493").opacity(0.7),
                            Color(hex: "#8A2BE2").opacity(0.9),
                        ]),
                        center: UnitPoint(x: 0.3, y: 0.5),
                        startRadius: 0,
                        endRadius: width * 0.8
                    )
                )
                .frame(width: width, height: height)
                .shadow(color: Color(hex: "#00FFFF").opacity(glowIntensity), radius: 15, y: 0)
                .shadow(color: Color(hex: "#FF1493").opacity(glowIntensity * 0.8), radius: 25, y: 0)

            // Жидкостный эффект с движением
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#00FFFF").opacity(0.6),
                            Color.clear,
                            Color(hex: "#FF1493").opacity(0.8),
                            Color.clear,
                            Color(hex: "#00FFFF").opacity(0.5),
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width, height: height * 0.8)
                .offset(x: liquidOffset * width * 0.1)
                .clipped()
                .frame(width: width, height: height)

            // Внутренний жидкостный блик
            Ellipse()
                .fill(
                    RadialGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.7),
                            Color(hex: "#00FFFF").opacity(0.3),
                            Color.clear,
                        ]),
                        center: .center,
                        startRadius: 0,
                        endRadius: height * 0.4
                    )
                )
                .frame(width: width * 0.6, height: height * 0.5)
                .offset(x: width * 0.2, y: -height * 0.1)
        }
        .animation(.easeInOut(duration: 0.4), value: value)
    }

    private func waveOverlay(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return WaveShape(offset: waveOffset, amplitude: height * 0.08, frequency: 3.0)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.white.opacity(0.4),
                        Color(hex: "#00FFFF").opacity(0.3),
                        Color.clear,
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: height / 2))
    }

    private func bubblesOverlay(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            ForEach(bubbles.indices, id: \.self) { index in
                if bubbles[index].x <= width {
                    Circle()
                        .fill(
                            RadialGradient(
                                gradient: Gradient(colors: [
                                    Color.white.opacity(bubbles[index].opacity),
                                    Color(hex: "#00FFFF").opacity(bubbles[index].opacity * 0.5),
                                    Color.clear,
                                ]),
                                center: .center,
                                startRadius: 0,
                                endRadius: bubbles[index].size
                            )
                        )
                        .frame(width: bubbles[index].size, height: bubbles[index].size)
                        .position(x: bubbles[index].x, y: bubbles[index].y)
                        .scaleEffect(bubbles[index].scale)
                }
            }
        }
    }

    private func startWaveAnimation() {
        withAnimation(Animation.linear(duration: 1.5).repeatForever(autoreverses: false)) {
            waveOffset = 2 * .pi
        }
    }

    private func startLiquidAnimation() {
        withAnimation(Animation.linear(duration: 3.0).repeatForever(autoreverses: true)) {
            liquidOffset = 1.0
        }
    }

    private func startGlowAnimation() {
        withAnimation(Animation.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
            glowIntensity = 1.0
        }
    }

    private func generateBubbles(width: CGFloat) {
        bubbles = (0..<12).map { _ in
            LiquidBubble(
                x: CGFloat.random(in: 0...width),
                y: CGFloat.random(in: 2...8),
                size: CGFloat.random(in: 2...6),
                opacity: Double.random(in: 0.2...0.8),
                scale: CGFloat.random(in: 0.8...1.2)
            )
        }
    }
}

private struct WaveShape: Shape {
    var offset: CGFloat
    var amplitude: CGFloat
    var frequency: Double

    var animatableData: CGFloat {
        get { offset }
        set { offset = newValue }
    }

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        let midHeight = height * 0.5

        path.move(to: CGPoint(x: 0, y: midHeight))

        for x in stride(from: 0, through: width, by: 1) {
            let relativeX = x / width
            let sine = sin((relativeX * frequency * 2 * .pi) + offset)
            let y = midHeight + (sine * amplitude)
            path.addLine(to: CGPoint(x: x, y: y))
        }

        path.addLine(to: CGPoint(x: width, y: height))
        path.addLine(to: CGPoint(x: 0, y: height))
        path.closeSubpath()

        return path
    }
}

private struct LiquidBubble {
    let x: CGFloat
    let y: CGFloat
    let size: CGFloat
    let opacity: Double
    let scale: CGFloat
}

// MARK: - Превью

#Preview("Vertical") {
    AllAboutLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    AllAboutLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
