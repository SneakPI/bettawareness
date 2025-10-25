# 🚀 Release Workflow & Development Guide

> **⚠️ WICHTIG:** Main Branch ist geschützt! Pull Requests sind Pflicht.

## 📋 Repository Settings

### 🔒 Branch Protection (AKTIV)

- ✅ Main Branch ist geschützt
- ✅ Pull Requests erforderlich
- ✅ Review-Pflicht aktiviert
- ✅ Status Checks müssen grün sein
- ✅ Admin-Schutz (auch Owner muss Rules befolgen)

### 🌐 Repository Visibility

- ✅ **Public Repository** - Jeder kann Code sehen
- ✅ **APK Downloads** - Releases sind öffentlich zugänglich
- ❌ **Direkte Code-Änderungen** - Nur Owner kann über PRs mergen

## 🛠️ Development Workflow

### ❌ Das funktioniert NICHT mehr:

```bash
git push origin main  # ← BLOCKIERT durch Branch Protection!
```

### ✅ Neuer Feature-Workflow:

#### 1. Feature Branch erstellen

```bash
git checkout main
git pull origin main
git checkout -b feature/beschreibung-des-features
```

#### 2. Änderungen entwickeln

```bash
# Code ändern...
git add .
git commit -m "feat: beschreibung der änderung"
```

#### 3. Feature Branch pushen

```bash
git push origin feature/beschreibung-des-features
```

#### 4. Pull Request erstellen

1. Gehe zu GitHub: `https://github.com/SneakPI/bettawareness`
2. Klicke **"Compare & pull request"**
3. Titel und Beschreibung eingeben
4. **"Create pull request"**
5. Review durchführen und **"Merge pull request"**

#### 5. Cleanup

```bash
git checkout main
git pull origin main
git branch -d feature/beschreibung-des-features
```

## 🏷️ Release Workflow

### Phase 1: Version Preparation

#### 1. Release Branch erstellen

```bash
git checkout main
git pull origin main
git checkout -b release/v1.2.X
```

#### 2. Version bumpen

**Datei: `pubspec.yaml`**

```yaml
version: 1.2.X+Y # X = neue Patch-Version, Y = Build-Nummer +1
```

**Datei: `lib/constants/app_constants.dart`**

```dart
static const String appVersion = '1.2.X';
```

#### 3. Release-Commit erstellen

```bash
git add pubspec.yaml lib/constants/app_constants.dart
git commit -m "chore: bump version to v1.2.X"
git push origin release/v1.2.X
```

#### 4. Release Pull Request

1. GitHub → **"Create pull request"**
2. Titel: `Release v1.2.X`
3. Beschreibung: Changelog einfügen
4. **Merge** nach Review

### Phase 2: Tagging

#### 5. Main Branch aktualisieren

```bash
git checkout main
git pull origin main
```

#### 6. Git Tag erstellen

```bash
git tag -a v1.2.X -m "Release v1.2.X: Kurze Beschreibung"
git push --tags
```

### Phase 3: APK Building

#### 7. Clean Build

```bash
flutter clean
flutter pub get
```

#### 8. Release APKs erstellen

```bash
# Split APKs für verschiedene Architekturen
flutter build apk --split-per-abi --release

# Universal APK für alle Geräte
flutter build apk --release
```

#### 9. APKs organisieren

```bash
# Release-Ordner erstellen
mkdir -p releases/v1.2.X

# APKs kopieren und umbenennen
cp build/app/outputs/flutter-apk/app-release.apk releases/v1.2.X/bettawareness-v1.2.X-universal.apk
cp build/app/outputs/flutter-apk/app-arm64-v8a-release.apk releases/v1.2.X/bettawareness-v1.2.X-arm64.apk
cp build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk releases/v1.2.X/bettawareness-v1.2.X-arm32.apk
cp build/app/outputs/flutter-apk/app-x86_64-release.apk releases/v1.2.X/bettawareness-v1.2.X-x86_64.apk

# Übersicht anzeigen
ls -lah releases/v1.2.X/
```

### Phase 4: GitHub Release

#### 10. GitHub Release erstellen

1. Gehe zu: `https://github.com/SneakPI/bettawareness/releases`
2. **"Create a new release"**
3. **Tag:** `v1.2.X` (bereits vorhanden)
4. **Title:** `v1.2.X: Titel der Release`
5. **Description:** Release Notes einfügen (siehe Template unten)
6. **Attach binaries:** Alle 4 APK-Dateien hochladen
7. **"Publish release"**

## 📝 Release Notes Template

```markdown
## 🎉 Bettawareness v1.2.X

### 🔥 Critical Fixes

- Fix 1: Beschreibung
- Fix 2: Beschreibung

### 🧽 Improvements

- Improvement 1: Beschreibung
- Improvement 2: Beschreibung

### 📈 New Features

- Feature 1: Beschreibung
- Feature 2: Beschreibung

### 📦 APK Downloads

Choose the right APK for your device:

- **Universal APK** (XMB) - Works on all Android devices _(recommended)_
- **ARM64** (XMB) - For modern Android devices (2017+)
- **ARM32** (XMB) - For older Android devices
- **x86_64** (XMB) - For emulators & x86 devices

### 🔗 Links

- [Changelog](https://github.com/SneakPI/bettawareness/compare/v1.2.X-1...v1.2.X)
- [All Releases](https://github.com/SneakPI/bettawareness/releases)
```

## 🚨 Troubleshooting

### Problem: "Push to main blocked"

**Lösung:** Verwende Feature Branches und Pull Requests

### Problem: "Tests failing in PR"

**Lösung:**

```bash
flutter test
flutter analyze
```

### Problem: "APK build fails"

**Lösung:**

```bash
flutter clean
flutter pub get
flutter doctor
```

### Problem: "Can't create GitHub Release"

**Lösung:** Prüfe ob Git Tag existiert und APK-Dateien verfügbar sind

## 📊 APK Size Guidelines

| APK Type  | Typical Size | Target Devices            |
| --------- | ------------ | ------------------------- |
| Universal | 45-55MB      | All devices (recommended) |
| ARM64     | 15-20MB      | Modern phones (2017+)     |
| ARM32     | 13-18MB      | Older phones              |
| x86_64    | 16-22MB      | Emulators/tablets         |

## 🎯 Quick Reference

### Fast Development Cycle

```bash
git checkout -b feature/quick-fix
# ... make changes ...
git add . && git commit -m "fix: quick issue"
git push origin feature/quick-fix
# → Create PR on GitHub → Merge
```

### Emergency Hotfix

```bash
git checkout -b hotfix/v1.2.X
# ... fix critical bug ...
git add . && git commit -m "hotfix: critical bug"
git push origin hotfix/v1.2.X
# → Create PR → Merge → Tag → Release
```

### Version Numbering

- **Major (X.0.0):** Breaking changes, major new features
- **Minor (1.X.0):** New features, backwards compatible
- **Patch (1.2.X):** Bug fixes, small improvements
- **Build (+X):** Internal build number, increment always

---

**💡 Tipp:** Bookmark diese Datei für schnelle Referenz!
**📱 Repo:** https://github.com/SneakPI/bettawareness
