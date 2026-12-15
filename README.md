# Cold Call practice (private iPhone app)

Practice cold calling business owners about website design. You talk out loud, a prospect answers out loud, and you get a scorecard after each call. Everything runs on the iPhone, for free: Apple's speech recognition, built-in voices, and Apple Intelligence for the prospect's replies (falls back to scripted replies if it's off).

## Get the app file

Every push to `main` builds the app on GitHub's free Mac machines. The file appears under **Releases** as `ColdCall.ipa`. To rebuild by hand: **Actions > Build IPA > Run workflow**.

## Install from a Windows PC (free Apple ID)

Option A, SideStore (recommended, refreshes on the phone over Wi-Fi after setup):
1. Follow the official guide at https://docs.sidestore.io (uses a Windows PC once to install SideStore and make a pairing file).
2. On the iPhone, turn on **Settings > Privacy & Security > Developer Mode** when asked, and restart.
3. In Safari on the iPhone, sign in to GitHub, open this repo's **Releases**, download `ColdCall.ipa`.
4. Open SideStore > **My Apps** > **+** and pick `ColdCall.ipa`.

Option B, AltStore Classic:
1. On the PC install iTunes and iCloud from apple.com (not the Microsoft Store versions), then AltServer from https://altstore.io.
2. Plug in the iPhone, click AltServer in the system tray > Install AltStore > your iPhone, sign in with your Apple ID.
3. Turn on Developer Mode on the iPhone, and trust your Apple ID under Settings > General > VPN & Device Management.
4. Download `ColdCall.ipa` from Releases on the iPhone, then AltStore > My Apps > + .

Free Apple IDs: apps expire after 7 days. Refresh in SideStore/AltStore before then (AltStore needs the PC with AltServer on the same Wi-Fi). Your call history stays when you refresh.

## First run

Allow the microphone and speech recognition. For more natural replies, keep Apple Intelligence on (Settings > Apple Intelligence & Siri). For better prospect voices, download Enhanced or Premium English voices in Settings > Accessibility > Spoken Content > Voices.
