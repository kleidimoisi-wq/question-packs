import SwiftUI

struct DiplomaView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("diplomaName") private var name = ""

    private var date: Date {
        store.progress.sessions.values.compactMap { $0.goal?.reached == true ? $0.goal?.at : nil }.max() ?? Date()
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Diploma(name: name, date: date)
                TextField("Name on the diploma", text: $name)
                    .textFieldStyle(.roundedBorder)
                if let image = picture {
                    ShareLink(item: image, preview: SharePreview("Swim diploma", image: image)) {
                        Label("Share or print", systemImage: "square.and.arrow.up")
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Diploma")
        .navigationBarTitleDisplayMode(.inline)
    }

    @MainActor private var picture: Image? {
        let renderer = ImageRenderer(content: Diploma(name: name, date: date).frame(width: 360))
        renderer.scale = 3
        guard let image = renderer.uiImage else { return nil }
        return Image(uiImage: image)
    }
}

private struct Diploma: View {
    let name: String
    let date: Date

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "figure.pool.swim").font(.system(size: 64))
            Text("Schwimm-Diplom").font(.system(.largeTitle, design: .rounded).weight(.bold))
            Text(name.isEmpty ? " " : name).font(.system(.title, design: .rounded).weight(.semibold))
            Text("kann schweben, gleiten, sich drehen und die ersten Meter alleine schwimmen.")
                .multilineTextAlignment(.center)
            Text(date, format: Date.FormatStyle(date: .long, time: .omitted, locale: Locale(identifier: "de_CH")))
        }
        .foregroundStyle(.white)
        .padding(28)
        .frame(maxWidth: .infinity)
        .background(Color.pool, in: RoundedRectangle(cornerRadius: 24))
        .overlay { RoundedRectangle(cornerRadius: 18).strokeBorder(.white, lineWidth: 2).padding(8) }
    }
}
