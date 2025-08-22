import Foundation
import SwiftUI

struct AllAboutEntryScreen: View {
    @StateObject private var loader: AllAboutWebLoader

    init(loader: AllAboutWebLoader) {
        _loader = StateObject(wrappedValue: loader)
    }

    var body: some View {
        ZStack {
            AllAboutWebViewBox(loader: loader)
                .opacity(loader.state == .finished ? 1 : 0.5)
            switch loader.state {
            case .progressing(let percent):
                AllAboutProgressIndicator(value: percent)
            case .failure(let err):
                AllAboutErrorIndicator(err: err)  // err теперь String
            case .noConnection:
                AllAboutOfflineIndicator()
            default:
                EmptyView()
            }
        }
    }
}

private struct AllAboutProgressIndicator: View {
    let value: Double
    var body: some View {
        GeometryReader { geo in
            AllAboutLoadingOverlay(progress: value)
                .frame(width: geo.size.width, height: geo.size.height)
                .background(Color.black)
        }
    }
}

private struct AllAboutErrorIndicator: View {
    let err: String  // было Error, стало String
    var body: some View {
        Text("Ошибка: \(err)").foregroundColor(.red)
    }
}

private struct AllAboutOfflineIndicator: View {
    var body: some View {
        Text("Нет соединения").foregroundColor(.gray)
    }
}
