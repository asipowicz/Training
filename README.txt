# My Training — iPhone workout tracker

This is a lightweight, offline-capable web app (PWA) built around your four-day plan:
- Monday: Upper A
- Tuesday: Rest
- Wednesday: Lower A
- Friday: Upper B
- Sunday: Upper C

## Install on iPhone
The app must be served from an HTTPS website to install as a Home Screen web app. A local HTML file alone cannot register its offline service worker.

1. Upload the contents of this folder to an HTTPS static host (for example, a private GitHub Pages site or another static web host).
2. Open the resulting HTTPS URL in Safari on your iPhone.
3. Tap Share → Add to Home Screen → Add.
4. Launch it from the new Home Screen icon. Open it once while online so its app shell can cache; then it can load offline.

## Data and privacy
Workout logs and check-ins are stored locally in the browser on that device. They are not sent to a server. Use Settings → Export backup regularly. Import a backup on a new device to restore data. Clearing Safari website data or removing the browser's stored data can erase logs.

## Files
- `index.html`: app
- `manifest.webmanifest`: Home Screen app metadata
- `sw.js`: offline app-shell cache
