# LIFE AI

LIFE AI is a responsive Flutter personal assistant prototype. It currently includes a dashboard, mock AI chat, and a daily task planner with local device storage.

## Run

Install Flutter, then run `flutter pub get` and `flutter run` from this directory. To run the web version locally, use `flutter run -d chrome`. The iOS target can be built on macOS with Xcode; Windows is suitable for editing and Android/web development.

The AI assistant uses local mock responses; it does not call an AI provider. Daily tasks are saved on the current device/browser. Voice and smart home connections are not active yet.

## Phone preview on the same Wi-Fi

The current release preview is served from this computer at `http://192.168.68.51:8780`. Open that address on a phone connected to the same Wi-Fi. Keep the computer awake and the preview server running. The address can change when the computer reconnects; check `ipconfig` for its Wi-Fi IPv4 address.

To update the phone preview after code changes, rebuild and restart the local static server:

```powershell
flutter build web --release
python -m http.server 8780 --bind 192.168.68.51 --directory build/web
```

This is a local preview. Chat responses are mocked and conversation history is kept only in memory.

## GitHub Pages

The public web preview is available at <https://mcagil057-ui.github.io/life-ai/>. `.github/workflows/pages.yml` builds and deploys the web app when the `main` branch is pushed. It uses the repository name as the Pages base path, so this repository serves from `/life-ai/`.

Publishing requires a GitHub repository and Pages enabled with GitHub Actions as its source. GitHub Pages sites are public on the internet, even when the repository is private. Keep personal information and API secrets out of this demo.
