## Bettawareness App Icon Setup

Du hast jetzt alles vorbereitet! So gehst du weiter vor:

### 🎨 **Icon erstellen/hinzufügen:**

1. Erstelle ein **1024x1024 PNG-Bild** für dein App-Icon
2. Speichere es hier: `assets/icons/app_icon.png`

### 🚀 **Icon generieren:**

Nachdem du dein Icon-Bild eingefügt hast, führe aus:

```bash
flutter pub run flutter_launcher_icons:main
```

### 📱 **Was passiert:**

- Android: Erstellt alle benötigten Icon-Größen automatisch
- iOS: Generiert App-Icons für alle iOS-Geräte
- Web/Desktop: Erstellt auch Icons für andere Plattformen

### 💡 **Icon-Design Tipps:**

- **Format:** PNG mit transparentem Hintergrund
- **Größe:** 1024x1024 Pixel
- **Design:** Einfach und erkennbar in kleinen Größen
- **Farben:** Kontrastreich und zur App passend

### 🔄 **Nach dem Generieren:**

```bash
flutter clean
flutter build apk --release
```

Dein neues Icon wird dann in der App sichtbar!
