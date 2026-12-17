# Life

A personal iPhone app for budget, fitness, nutrition and future planning. Written in SwiftUI, stored on device with SQLite (GRDB). Built in the cloud so no Mac is needed.

## Status

- Money tab: transactions, categories, monthly budgets, monthly summary
- Plan tab: savings projection calculator with a chart
- Fitness and Food tabs: placeholders for the next versions

Nothing in this project has been compiled yet. Expect a few small compiler errors on the first cloud build. Copy the log from the Actions run and they can be fixed quickly.

## One-time setup (Windows)

1. Install Git for Windows and create a free GitHub account.
2. Create a new empty repository on GitHub (public is fine, the repo holds only code, never your data).
3. In a terminal inside this folder:

   ```
   git init
   git add .
   git commit -m "Initial commit"
   git branch -M main
   git remote add origin https://github.com/YOUR-NAME/life-app.git
   git push -u origin main
   ```

4. On GitHub open the Actions tab. The "Build iOS" workflow runs on every push (you can also start it with "Run workflow").
5. When it finishes, open the run and download the `LifeApp-unsigned-ipa` artifact. Unzip it to get `LifeApp.ipa`.
6. If the build fails, download the `build-log` artifact and send it to Claude.

## Install on the iPhone

1. On the iPhone turn on Developer Mode (Settings > Privacy & Security > Developer Mode) and restart.
2. Pick one sideloading tool:
   - Sideloadly (Windows): drag LifeApp.ipa in, sign in with your Apple ID, click Start.
   - AltStore (Windows): follow the current instructions at https://faq.altstore.io
3. On the phone trust the developer profile if asked (Settings > General > VPN & Device Management).

### Free Apple ID versus paid developer account

- Free Apple ID: the app must be re-signed every 7 days. AltStore and SideStore can refresh it automatically. No iCloud or HealthKit.
- Paid Apple Developer Program ($99 a year): signing lasts a year and capabilities such as iCloud and HealthKit become possible. To check, sign in at https://developer.apple.com/account and look for an active Apple Developer Program membership.

## Project layout

```
project.yml                 XcodeGen definition (generates the Xcode project in CI)
Sources/LifeApp/Database    GRDB database, migrations, models
Sources/LifeApp/Logic       Money formatting, budget math, projection math
Sources/LifeApp/Views       SwiftUI screens
Tests/LifeAppTests          Unit tests (run in CI on a simulator)
.github/workflows/build.yml Cloud build
```

## Privacy

All data lives in a SQLite file inside the app sandbox on the phone. There are no network calls and no analytics.
