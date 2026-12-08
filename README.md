# WAVORA - Smart network. Simple control.

Free tools only: Flutter, flutter_secure_storage, Cloudflare's public speed test endpoints.
**Not yet compiled or tested on a device.**

## Build
GitHub: every push builds the APK; download the `wavora-apk` artifact from the Actions tab.

Computer:

    flutter create . --platforms=android --project-name wavora --org com.wavora
    cp -r android_overlay/. android/
    flutter pub get && flutter test && flutter build apk --release

## Status
| Feature | State |
|---|---|
| Download / upload speed test, history | Real |
| WiFi signal, link speed, band, name | Real (name needs location permission + GPS) |
| Device detection | Real, /24 only; silent devices missed; no MAC addresses (Android limit) |
| Router address, brand hint, connection status | Real |
| Security checks | Basic: encryption (Android 12+), Telnet, FTP, HTTPS |
| Usage history | This phone's WiFi only |
| WiFi password, blocking, guest, firewall, parental, firmware | Not implemented; opens router page. Needs a brand adapter (`lib/domain/router_adapter.dart`) |
| Router ON/OFF | Not offered |
| Notifications | Not implemented |

## Testing on the phone
1. Join your WiFi, open the app, allow location.
2. Home shows signal. Statistics > Start speed test.
3. Devices > refresh. 4. Tap + > Scan Device > Connect To Device.

## Troubleshooting
- Build fails: open the red step in GitHub Actions and share the error.
- "App not installed" on update: uninstall the old APK first (each GitHub build is signed with a new debug key).
- No devices: check you are on WiFi, not guest WiFi (guest networks often isolate devices).
