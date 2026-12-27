# Riddaro

Riddaro is a cross-platform collection of word, logic, and number games built by Gilded Axis.

## Projects

- `app/`: Flutter app for web, Android, iOS, Windows, macOS, and Linux
- `website/`: Flutter marketing website
- `functions/`: Firebase Functions API
- `firestore.rules`: initial catalog and private user-data rules

## Local development

```powershell
.\tools\run-local.bat app web
.\tools\run-local.bat website web
```

The app uses `http://127.0.0.1:4173` and the website uses
`http://127.0.0.1:4174`. Explicit web ports prevent Flutter from selecting a
different port whenever a default port or preview server is already in use.
VS Code launch configurations provide the same ports.

To keep Android emulator startup fast, leave a preferred emulator running while
developing. The local runner reuses it and starts it only if no emulator is
already ready:

```powershell
.\tools\run-local.bat app android
.\tools\run-local.bat app android Pixel_6_API_35
```