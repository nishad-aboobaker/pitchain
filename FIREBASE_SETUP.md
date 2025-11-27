# Firebase Setup Guide for Pitchain

## Step-by-Step Firebase Configuration

### 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: `pitchain`
4. Disable Google Analytics (optional)
5. Click "Create project"

### 2. Install Required Tools

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Install FlutterFire CLI
dart pub global activate flutterfire_cli
```

### 3. Configure FlutterFire

```bash
# Login to Firebase
firebase login

# Navigate to project directory
cd c:\Users\nishu\.gemini\antigravity\scratch\pitchain

# Configure FlutterFire
flutterfire configure
```

When prompted:
- Select your Firebase project (pitchain)
- Choose platforms: Android, iOS, Web
- This generates `lib/firebase_options.dart`

### 4. Enable Firebase Services

#### Authentication
1. In Firebase Console, go to **Authentication**
2. Click "Get started"
3. Enable **Email/Password** sign-in method

#### Cloud Firestore
1. Go to **Firestore Database**
2. Click "Create database"
3. Choose **Start in test mode** (we'll update rules later)
4. Select a location closest to your users
5. Click "Enable"

#### Cloud Storage
1. Go to **Storage**
2. Click "Get started"
3. Start in **test mode**
4. Click "Done"

#### Cloud Messaging (FCM)
1. Go to **Cloud Messaging**
2. Click "Get started"
3. No additional configuration needed for now

### 5. Update Firestore Security Rules

In Firebase Console → Firestore Database → Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can only read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Anyone can read workshops, only authenticated users can write
    match /workshops/{workshopId} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.uid == workshopId;
    }
    
    // Authenticated users can read/write bookings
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

### 6. Update Storage Security Rules

In Firebase Console → Storage → Rules:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /booking_images/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### 7. Update Flutter Code

#### Update main_user.dart

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // Add this import
// ... other imports

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // Uncomment and update this line
  runApp(const UserApp());
}
```

#### Update main_partner.dart

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // Add this import
// ... other imports

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // Uncomment and update this line
  runApp(const PartnerApp());
}
```

### 8. Platform-Specific Configuration

#### Android

Update `android/app/build.gradle`:

```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        minSdkVersion 21  // Update this
        targetSdkVersion 34
        multiDexEnabled true
    }
}
```

Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
    <uses-permission android:name="android.permission.CAMERA"/>
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
</manifest>
```

#### iOS

Update `ios/Podfile`:

```ruby
platform :ios, '12.0'
```

Add to `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to find nearby workshops</string>
<key>NSCameraUsageDescription</key>
<string>We need camera access to take photos of your vehicle</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>We need photo library access to select images</string>
```

### 9. Test Firebase Connection

Run the app:

```bash
flutter run -t lib/main_user.dart
```

Check for any Firebase initialization errors in the console.

### 10. Create Test Data (Optional)

You can manually add test workshops in Firestore:

1. Go to Firestore Database
2. Click "Start collection"
3. Collection ID: `workshops`
4. Add document with fields:
   - `workshopId`: (auto-generated)
   - `workshopName`: "Test Workshop"
   - `ownerName`: "John Doe"
   - `email`: "test@workshop.com"
   - `phone`: "1234567890"
   - `location`: (map) `{lat: 10.5, long: 76.5}`
   - `rating`: 4.5
   - `rejectionLimit`: 3
   - `rejectionCount`: 0
   - `createdAt`: (timestamp)

## Troubleshooting

### Common Issues

1. **"Firebase not initialized"**
   - Ensure `flutterfire configure` was run
   - Check `firebase_options.dart` exists
   - Verify Firebase.initializeApp() is called

2. **"Permission denied" errors**
   - Check Firestore security rules
   - Ensure user is authenticated
   - Verify rule conditions match your data structure

3. **Location not working**
   - Check platform permissions in AndroidManifest.xml / Info.plist
   - Request permissions at runtime
   - Enable location services on device

4. **Image upload fails**
   - Check Storage security rules
   - Verify internet connection
   - Check file size limits

## Next Steps

1. Test user registration
2. Test workshop registration
3. Create a booking
4. Test accept/reject flow
5. Implement push notifications (FCM)
6. Add error handling and loading states
7. Implement proper logout flow
8. Add profile editing
9. Implement ratings system
10. Deploy to production

## Production Checklist

- [ ] Update Firestore rules to production mode
- [ ] Update Storage rules to production mode
- [ ] Enable Firebase App Check
- [ ] Set up Firebase Analytics
- [ ] Configure crash reporting
- [ ] Set up proper error logging
- [ ] Test on real devices
- [ ] Perform security audit
- [ ] Set up CI/CD pipeline
- [ ] Create privacy policy
- [ ] Submit to app stores
