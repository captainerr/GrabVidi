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

## Publishing to GitHub

See the root of the repo for a `.gitignore` (Xcode user data and build artifacts are excluded). To publish:

1. Create a new repository on GitHub (e.g. `GrabVidi`) — do **not** initialize with a README.
2. In Terminal, from the `GrabVidi` folder:
   - `git init`
   - `git add .`
   - `git commit -m "Initial commit"`
   - `git branch -M main`
   - `git remote add origin https://github.com/YOUR_USERNAME/GrabVidi.git`
   - `git push -u origin main`
3. Replace `YOUR_USERNAME` with your GitHub username (or your org name).
