# PPS Letter Quest – The Capital Letter Adventure

**Prism Premier School (PPS)** — *Revealing Every Child's Spectrum of Excellence*  
Tank, Khyber Pakhtunkhwa, Pakistan

An interactive, offline-first educational game designed for **Play Group and Nursery children (ages 3–5)** to visually recognise, identify, distinguish, match, and locate all **26 English capital letters (`A`–`Z`)**.

---

## Key Features Implemented

### 1. Prism Premier School Branding
- Uses the official supplied school logo (`0-Logo Maroon Transparent.png`, bundled as `assets/images/pps_logo.png`) with original proportions preserved.
- Deep Maroon (`#7A0C15`) and Golden (`#D4A42B` / `#F4C430`) UI identity paired with Warm Cream (`#FFF9F0`) and bright child-friendly supporting colors.
- Original animated cartoon mascot: **Pip the Prism Owl** (`lib/widgets/pps_mascot.dart`).

### 2. Two Learning Modes
- **Mode A: Sequential Learning Adventure (`A` → `Z`)**
  - Organized into **9 manageable stages** (2–3 letters per stage) progressing from Initial Recognition (`A, B, C`) through Basic Recognition, Visual Discrimination (`B/D`, `M/N`, `E/F`, `P/R`, `C/G`, `O/Q`, `I/J`), to Independent Recognition (`V–Z`).
  - Automatic progress saving & resume checkpoint from the Main Menu (**Continue Adventure**).
  - Unlocks subsequent stages based on learning mastery/accuracy, not time spent.
- **Mode B: Free Practice**
  - All **26 capital letters (`A`–`Z`)** accessible immediately with zero sequential restrictions.
  - Tap any letter to hear its name and launch a mixed practice session or choose any specific mini-game.

### 3. Five Complete Mini-Games
1. **Find the Letter** (`find_letter_game.dart`) — Adaptive difficulty progression (2, 3, 4, 6, 8 choices) with progressive visually similar distractors and randomized card positions.
2. **Letter Matching** (`letter_matching_game.dart`) — Visual twin matching that introduces clean standard font variations (`sans-serif`, `serif`, `monospace`) at advanced stages without distorting recognizable letter shapes.
3. **Letter Detective** (`letter_detective_game.dart`) — Spot capital letters across 5 custom-painted cartoon environments: *Alphabet Garden*, *Toy Room*, *Playground*, *Underwater*, and *Space Adventure*.
4. **Pop the Correct Letter** (`pop_balloon_game.dart`) — Stationary/gently bobbing balloons for beginners, gradually introducing slow upward float with zero speed penalties or timers.
5. **Letter Sorting** (`letter_sorting_game.dart`) — Collect multiple occurrences of a target capital letter into the basket using **both tap-to-collect and drag-and-drop**.

### 4. Offline Voice Audio, Smart Engine & Child Safety
- **170 bundled neural English MP3 voice clips** (`assets/audio/*.mp3`) + **5 gentle synthesized WAV sound effects** (`assets/audio/sfx_*.wav`) — 100% consistent pronunciation offline.
- Sound on/off toggle, SFX toggle, volume slider, Repeat Audio button, and optional supplementary Phonics Hint toggle.
- Multi-profile local storage via `shared_preferences` (no accounts, no internet, no ads, no personal data collection).
- Visual **Progress Screen** (A–Z star board, badges, letters needing extra practice).

---

## Project Structure

```text
lib/
  main.dart                         # App entry point & portrait orientation lock
  theme/pps_theme.dart              # PPS maroon/gold theme & typography
  models/
    alphabet_data.dart              # All 26 A-Z letters, 9 stages, 5 scenes, badges
    player_profile.dart             # Profiles, letter mastery, difficulty tiers, settings
  engine/learning_engine.dart       # Adaptive distractor, randomization & session planner
  services/
    audio_service.dart              # Offline bundled MP3/WAV playback
    storage_service.dart            # SharedPreferences persistence & badge evaluation
  widgets/
    pps_mascot.dart                 # Animated "Pip the Prism Owl" mascot
    pps_widgets.dart                # Logo, big tactile buttons, progress pips, confetti
    detective_scenes.dart           # 5 custom-painted cartoon environments
  screens/
    splash_screen.dart              # 1. Splash Screen
    main_menu_screen.dart           # 2. Main Menu
    mode_selection_screen.dart      # 3. Mode Selection
    alphabet_selection_screen.dart  # 4. Alphabet Selection (A-Z)
    stage_selection_screen.dart     # 5. Learning Stage Selection (9 stages)
    mini_game_selection_screen.dart # 6. Mini-Game Selection
    letter_intro_screen.dart        # Letter spotlight/introduction
    game_session_screen.dart        # 7. Mini-Game session host & exit guard
    results_screen.dart             # 8. Results & Rewards
    progress_screen.dart            # 9. Progress & Badges
    settings_screen.dart            # 10. Settings & Local Profiles
    mini_games/                     # All 5 mini-game implementations
```

---

## Running Immediately in Your Browser (No Install Required)

You can play **PPS Letter Quest** directly in any modern desktop or mobile browser using the compiled web bundle in `build/web/`:

1. **Windows 1-Click Launch**: Double-click `Play-In-Browser.bat` in the project folder — it starts a local server and opens `http://localhost:8085` automatically.
2. **Manual Local Server**:
   ```bash
   python -m http.server 8085 --directory build/web
   ```
   Then open `http://localhost:8085` in Chrome, Edge, or any smartphone browser on the same Wi-Fi.
3. **Free Static Web Hosting**: Upload the `build/web/` folder to Cloudflare Pages, Netlify Drop, GitHub Pages, or Vercel (`build/web/index.html` already uses `<base href="./">`).

---

## Running, Testing & Building the Android APK

### Prerequisites
- Flutter SDK (`3.47.x` or newer) with Android SDK (`compileSdk` configured by Flutter, JDK 17).
- **Important RAM note for APK builds**: Compiling a release Android APK (Gradle + Kotlin + Dart AOT `gen_snapshot`) typically needs **~1.5–2 GB of free virtual/physical memory**. On a 4 GB RAM Windows PC, close heavy browser tabs before running `flutter build apk`.

### Commands
```bash
# Install dependencies
flutter pub get

# Static analysis
dart analyze

# Run automated unit & widget tests (15 tests covering A-Z, engine, persistence, UI & mini-games)
flutter test

# Run on a connected Android smartphone (USB debugging enabled)
flutter run

# Build standalone Android APK (single ABI arm64 for smaller file & lower build RAM)
flutter build apk --release --target-platform android-arm64

# Or build universal / split APKs for all Android devices
flutter build apk --split-per-abi

# Build offline-capable Web PWA bundle (output in build/web/)
flutter build web --release
```

### Installing on an Android Smartphone
1. Copy the generated APK (`build/app/outputs/flutter-apk/app-release.apk` or `app-arm64-v8a-release.apk`) to the parent's Android phone, or install directly via USB:
   ```bash
   adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
   ```
2. On the phone, tap the `.apk` file and allow **Install from this source** if prompted. Once installed, the app runs **100% offline** with no internet permission required.

---

## Adding New Letters, Stages, or Mini-Games in Future Updates
- **Modify Stages or Groups**: Edit `kLearningStages` in `lib/models/alphabet_data.dart`.
- **Add a Detective Environment**: Add a value to `DetectiveEnvironment` in `lib/models/alphabet_data.dart` and implement its painter branch in `lib/widgets/detective_scenes.dart`.
- **Add a New Mini-Game**:
  1. Add an enum entry in `MiniGameType` (`lib/models/alphabet_data.dart`).
  2. Create a widget under `lib/screens/mini_games/` accepting `GameRoundSpec` and `onRoundComplete(bool correctOnFirstTry)`.
  3. Register it in `GameSessionScreen._buildMiniGame` (`lib/screens/game_session_screen.dart`) and `LearningEngine._choiceCountForGame` (`lib/engine/learning_engine.dart`).
