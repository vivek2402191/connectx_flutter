# Build ConnectX APK (Bina Flutter SDK ke)

## Method 1: GitHub Actions (Recommended)

### Step 1: GitHub par push karein
```powershell
cd D:\openai\connectx_flutter
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/YOUR_USERNAME/connectx.git
git push -u origin main
```

### Step 2: Actions tab mein jayein
- GitHub repo mein **Actions** tab kholen
- Wahan "Build ConnectX APK" workflow dikhega
- **Run workflow** button dabayein (manual trigger)

### Step 3: APK download karein
- Workflow complete hone ke baad
- **Artifacts** section mein `connectx-release-apk` download karein
- `app-release.apk` mobile mein install karein

---

## Method 2: CodeMagic (Free tier)

1. https://codemagic.io/ par signup karein
2. "Add application" → apna GitHub repo link karein
3. Workflow settings:
   - Build type: `Flutter build apk --release`
4. Build button dabayein
5. APK download karein

---

## Method 3: Online Flutter Compiler

- https://flutlab.io/ par project import karein
- Ya https://appetize.io/ par upload karein
- Online build run karein

---

## Important: Server IP change karein

APK build karne se pehle, `lib/config/api_config.dart` mein apne server ka IP daalein:

```dart
static const String baseUrl = 'http://YOUR_SERVER_IP/connectx_api';
static const String socketUrl = 'http://YOUR_SERVER_IP:3000';
```

- Local testing: `http://192.168.1.100/connectx_api`
- Live server: `https://yourdomain.com/connectx_api`
