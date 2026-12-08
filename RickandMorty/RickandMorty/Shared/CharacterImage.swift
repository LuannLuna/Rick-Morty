import SwiftUI

/// Square character picture that grows with Dynamic Type.
/// A failed download is retried a few times, because the image server rate-limits bursts.
struct CharacterImage: View {
    let url: URL?
    @ScaledMetric private var size: CGFloat
    @State private var attempt = 0

    private static let maxRetries = 4

    init(url: URL?, size: CGFloat) {
        self.url = url
        _size = ScaledMetric(wrappedValue: size)
    }

    var body: some View {
        AsyncImage(request: request) { phase in
            if let image = phase.image {
                image.resizable().scaledToFill()
            } else if phase.error != nil {
                Image(systemName: "person.fill")
                    .foregroundStyle(.secondary)
                    .task { await retryLater() }
            } else {
                ProgressView()
            }
        }
        .id(attempt)
        .frame(width: side, height: side)
        .background(.quaternary)
        .clipShape(.rect(cornerRadius: 8))
        .accessibilityHidden(true)
    }

    /// Keeps the large picture inside the screen with the biggest text sizes.
    private var side: CGFloat {
        min(size, 320)
    }

    /// Retries skip the local cache so that a stored failure is not served again.
    private var request: URLRequest? {
        url.map {
            URLRequest(
                url: $0,
                cachePolicy: attempt == 0 ? .useProtocolCachePolicy : .reloadIgnoringLocalCacheData
            )
        }
    }

    private func retryLater() async {
        guard attempt < Self.maxRetries else { return }
        do {
            try await Task.sleep(for: .seconds(2 << attempt))
        } catch {
            // The view left the screen; it retries when it comes back.
            return
        }
        attempt += 1
    }
}
