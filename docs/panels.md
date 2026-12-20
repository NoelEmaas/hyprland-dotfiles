# Panels

- **Linear**: your issues by status, search, quick status changes. It asks for a personal
  API key the first time and keeps it in `~/.local/state/linear-panel/`.
- **GitHub**: pull requests and checks for your repositories, through `gh` (run
  `gh auth login` once).
- **Spotify**: search and play through the Spotify Web API. It walks you through making a
  Spotify app and signing in (PKCE, no secret) the first time.
- **LocalSend**: send files, text and screenshots to LocalSend devices nearby, and receive
  them. The `localsend-panel` user service is the LocalSend peer.
