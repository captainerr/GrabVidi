//
//  ContentView.swift
//  GrabVidi
//

import SwiftUI

/// Change this to your GrabVidi server base URL (no trailing slash).
private let apiBaseURL = "https://grabvidi.com/"

struct ContentView: View {
    @State private var urlText = ""
    @State private var message: String?
    @State private var isError = false
    @State private var isLoading = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Paste a link to a video from Twitter, Instagram, TikTok, or Facebook.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 12) {
                        TextField("https://twitter.com/... or facebook.com/...", text: $urlText)
                            .textFieldStyle(.roundedBorder)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .keyboardType(.URL)

                        Button(action: startDownload) {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .tint(.white)
                                    .frame(width: 44, height: 44)
                            } else {
                                Text("Download")
                                    .fontWeight(.medium)
                                    .frame(minWidth: 44)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color(red: 201/255, green: 162/255, blue: 39/255))
                        .disabled(urlText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isLoading)
                    }

                    Text("Supported: Twitter/X, Instagram, TikTok, Facebook")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    if let message {
                        Text(message)
                            .font(.subheadline)
                            .foregroundStyle(isError ? .red : .secondary)
                            .padding(.vertical, 8)
                    }
                }
                .padding()
            }
            .navigationTitle("GrabVidi")
        }
    }

    private var effectiveBaseURL: String {
        let base = apiBaseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        return base.hasSuffix("/") ? String(base.dropLast()) : base
    }

    private func startDownload() {
        let url = urlText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !url.isEmpty else {
            message = "Please paste a video link."
            isError = true
            return
        }

        message = nil
        isError = false
        isLoading = true

        Task {
            do {
                try await performDownload(url: url)
                await MainActor.run {
                    message = "Download started."
                    isError = false
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    message = error.localizedDescription
                    isError = true
                    isLoading = false
                }
            }
        }
    }

    private func performDownload(url: String) async throws {
        let base = effectiveBaseURL
        guard let endpoint = URL(string: "\(base)/api/download") else {
            throw NSError(domain: "GrabVidi", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid server URL in apiBaseURL."])
        }
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(["url": url])

        let (data, response) = try await URLSession.shared.data(for: request)
        let http = response as? HTTPURLResponse

        if let http, !(200...299).contains(http.statusCode) {
            let detail = (try? JSONDecoder().decode(ErrorResponse.self, from: data))?.detail ?? "Request failed"
            throw NSError(domain: "GrabVidi", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: detail])
        }

        let disposition = http?.value(forHTTPHeaderField: "Content-Disposition") ?? ""
        let filename = (disposition.split(separator: "\"").dropFirst().first.map(String.init)) ?? "video.mp4"

        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
        try data.write(to: tempURL)
        await MainActor.run {
            let activity = UIActivityViewController(activityItems: [tempURL], applicationActivities: nil)
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let root = windowScene.windows.first?.rootViewController {
                root.present(activity, animated: true)
            }
        }
    }
}

struct ErrorResponse: Decodable {
    let detail: String
}

#Preview {
    ContentView()
}
