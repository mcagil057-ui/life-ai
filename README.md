# LIFE AI

LIFE AI is a Flutter starter for an iPhone and iPad personal assistant. This first slice includes the visual system, responsive navigation, a dashboard, and clearly labeled demo destinations.

## Run

Install Flutter, then run `flutter pub get` and `flutter run` from this directory. The iOS target can be built on macOS with Xcode; Windows is suitable for editing and Android/web development.

The assistant action on the dashboard is a local demo interaction. No AI provider, voice service, storage, or smart home connection is active yet.

## Phone preview on the same Wi-Fi

The current release preview is served from this computer at `http://192.168.68.51:8780`. Open that address on a phone connected to the same Wi-Fi. Keep the computer awake and the preview server running. The address can change when the computer reconnects; check `ipconfig` for its Wi-Fi IPv4 address.

To update the phone preview after code changes, rebuild and restart the local static server:

```powershell
flutter build web --release
python -m http.server 8780 --bind 192.168.68.51 --directory build/web
```

This is a local demo preview, not a public production deployment. Chat responses are mocked and conversations are kept only in memory.

## GitHub Pages

`.github/workflows/pages.yml` builds and deploys the web app when the `main` branch is pushed. It uses the repository name as the Pages base path, so a repository named `life-ai` serves from `/life-ai/`.

Publishing requires a GitHub repository and Pages enabled with GitHub Actions as its source. GitHub Pages sites are public on the internet, even when the repository is private. Keep personal information and API secrets out of this demo.
