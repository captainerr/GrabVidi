# GrabVidi iOS

Same as the web app: paste a link to a video from Twitter, Instagram, TikTok, or Facebook and download it. The app talks to your GrabVidi server.

## Open in Xcode

1. Open `GrabVidi.xcodeproj` in Xcode.
2. Select your development team in **Signing & Capabilities** for the GrabVidi target.
3. Set the **GrabVidi server** URL in the app: run the app, tap **Settings**, and enter your server base URL (e.g. `https://grabvidi.example.com` with no trailing slash).

## Requirements

- Xcode 15+
- iOS 17+
- A running GrabVidi web backend (see the Web repo).

## Flow

1. User pastes a video URL and taps **Download**.
2. App sends `POST /api/download` with `{ "url": "..." }` to your server.
3. On success, the app receives the video file and presents the system share sheet so the user can save to Photos or share elsewhere.
