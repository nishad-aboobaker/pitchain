# Firebase Setup - Step by Step Guide

Follow these steps in order to set up Firebase for Pitchain.

---

## ✅ Step 1: Install Required Tools

Open PowerShell/Command Prompt and run:

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Install FlutterFire CLI
dart pub global activate flutterfire_cli
```

**Verify installation:**
```bash
firebase --version
flutterfire --version
```

---

## ✅ Step 2: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add project"** or **"Create a project"**
3. Enter project name: `pitchain` (or any name you prefer)
4. Click **Continue**
5. Disable Google Analytics (optional, you can enable later)
6. Click **Create project**
7. Wait for project creation, then click **Continue**

---

## ✅ Step 3: Login to Firebase CLI

In your terminal:

```bash
firebase login
```

- A browser window will open
- Sign in with your Google account (same one used for Firebase Console)
- Grant permissions
- Return to terminal - you should see "Success!"

---

## ✅ Step 4: Configure FlutterFire

Navigate to your project directory:

```bash
cd c:\Users\nishu\.gemini\antigravity\scratch\pitchain
```

Run FlutterFire configuration:

```bash
flutterfire configure
```

**Follow the prompts:**
1. Select your Firebase project (`pitchain`)
2. Choose platforms: 
   - **Android** - Press Space to select, then Enter
   - (You can add iOS/Web later if needed)
3. Wait for configuration to complete

**This will create:** `lib/firebase_options.dart`

---

## ✅ Step 5: Enable Firebase Authentication

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your `pitchain` project
3. In the left sidebar, click **Build** → **Authentication**
4. Click **Get started**
5. Click on **Email/Password** provider
6. Toggle **Enable** to ON
7. Click **Save**

---

## ✅ Step 6: Create Cloud Firestore Database

1. In Firebase Console, click **Build** → **Firestore Database**
2. Click **Create database**
3. Choose **Start in test mode** (we'll update rules later)
4. Click **Next**
5. Select a location closest to your users (e.g., `asia-south1` for India)
6. Click **Enable**
7. Wait for database creation

---

## ✅ Step 7: Update Firestore Security Rules

1. In Firestore Database, click on **Rules** tab
2. Replace the existing rules with:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Anyone can read workshops, only authenticated users can write their own
    match /workshops/{workshopId} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == workshopId;
    }
    
    // Authenticated users can read/write bookings they're involved in
    match /bookings/{bookingId} {
      allow read: if request.auth != null && 
                     (request.auth.uid == resource.data.userId || 
                      request.auth.uid == resource.data.workshopId);
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
                       request.auth.uid == resource.data.workshopId;
    }
  }
}
```

3. Click **Publish**

---

## ✅ Step 8: Enable Cloud Storage

1. In Firebase Console, click **Build** → **Storage**
2. Click **Get started**
3. Choose **Start in test mode**
4. Click **Next**
5. Select the same location as Firestore
6. Click **Done**

---

## ✅ Step 9: Update Storage Security Rules

1. In Storage, click on **Rules** tab
2. Replace the existing rules with:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /booking_images/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

3. Click **Publish**

---

## ✅ Step 10: Update Flutter Code

### Update `lib/main_user.dart`:

Add import at the top:
```dart
import 'firebase_options.dart';
```

Update the Firebase initialization line:
```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### Update `lib/main_partner.dart`:

Add import at the top:
```dart
import 'firebase_options.dart';
```

Update the Firebase initialization line:
```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

---

## ✅ Step 11: Update Android Configuration

### Update `android/app/build.gradle`:

Find the `android` block and update:

```gradle
android {
    namespace = "com.example.pitchain"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    defaultConfig {
        applicationId = "com.example.pitchain"
        minSdk = 21  // ← Change this from 19 to 21
        targetSdk = flutter.targetSdkVersion
        versionCode = flutterVersionCode.toInteger()
        versionName = flutterVersionName
        multiDexEnabled = true  // ← Add this line
    }
}
```

### Update `android/app/src/main/AndroidManifest.xml`:

Add permissions inside the `<manifest>` tag (before `<application>`):

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
```

---

## ✅ Step 12: Run Flutter Pub Get

```bash
flutter pub get
```

---

## ✅ Step 13: Test the Setup

### Test User App:
```bash
flutter run -t lib/main_user.dart
```

### Test Partner App:
```bash
flutter run -t lib/main_partner.dart
```

**What to check:**
- App launches without Firebase errors
- You can navigate to registration screen
- No red error screens

---

## 🎉 Setup Complete!

Your Firebase is now configured. You can:
- Register users
- Register workshops
- Create bookings
- Upload images

---

## 🔧 Troubleshooting

### "Firebase not initialized" error
- Make sure `firebase_options.dart` exists in `lib/` folder
- Check that you uncommented the Firebase.initializeApp() line
- Verify the import statement is added

### "Permission denied" in Firestore
- Check that security rules are published
- Ensure user is authenticated before accessing data

### Location not working
- Check AndroidManifest.xml has location permissions
- Enable location services on your device
- Grant location permission when app asks

### Build errors
- Run `flutter clean`
- Run `flutter pub get`
- Try rebuilding

---

## 📝 Next Steps After Setup

1. Test user registration
2. Test workshop registration  
3. Create a test booking
4. Verify data in Firebase Console → Firestore Database
5. Check uploaded images in Firebase Console → Storage

---

## 🔗 Useful Links

- [Firebase Console](https://console.firebase.google.com/)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firestore Documentation](https://firebase.google.com/docs/firestore)
