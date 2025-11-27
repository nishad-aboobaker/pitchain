# Pitchain - Mobile Workshop Service Application

A dual-role Flutter application for bike owners and workshop partners to manage service bookings.

## 🚀 Features

### User App
- Register/Login with location capture
- View nearby workshops sorted by distance/rating
- Submit service requests with images
- Track booking status in real-time
- Receive notifications

### Partner App
- Workshop registration
- Dashboard with job statistics
- View and manage service requests
- Accept/Reject bookings (with limits)
- Update job status (In Progress, Completed)

## 📱 Running the Apps

### User App
```bash
flutter run -t lib/main_user.dart
```

### Partner App
```bash
flutter run -t lib/main_partner.dart
```

## 🔧 Firebase Setup

### Prerequisites
1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
2. Install Firebase CLI: `npm install -g firebase-tools`
3. Install FlutterFire CLI: `dart pub global activate flutterfire_cli`

### Configuration Steps

1. **Login to Firebase**
   ```bash
   firebase login
   ```

2. **Configure FlutterFire**
   ```bash
   flutterfire configure
   ```
   - Select your Firebase project
   - Choose platforms (Android, iOS, Web)
   - This will generate `firebase_options.dart`

3. **Enable Firebase Services**
   - Go to Firebase Console
   - Enable **Authentication** (Email/Password)
   - Enable **Cloud Firestore**
   - Enable **Cloud Storage**
   - Enable **Cloud Messaging**

4. **Update Firestore Security Rules**
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       match /users/{userId} {
         allow read, write: if request.auth != null && request.auth.uid == userId;
       }
       match /workshops/{workshopId} {
         allow read;
         allow write: if request.auth != null;
       }
       match /bookings/{bookingId} {
         allow read, write: if request.auth != null;
       }
     }
   }
   ```

5. **Update Storage Rules**
   ```javascript
   rules_version = '2';
   service firebase.storage {
     match /b/{bucket}/o {
       match /booking_images/{allPaths=**} {
         allow read, write: if request.auth != null;
       }
     }
   }
   ```

6. **Uncomment Firebase Initialization**
   - In `lib/main_user.dart` and `lib/main_partner.dart`
   - Uncomment: `await Firebase.initializeApp();`
   - Add import: `import 'firebase_options.dart';`
   - Update to: `await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);`

### Android Setup
Add to `android/app/build.gradle`:
```gradle
android {
    defaultConfig {
        minSdkVersion 21
    }
}
```

### iOS Setup
Update `ios/Podfile`:
```ruby
platform :ios, '12.0'
```

## 📂 Project Structure

```
lib/
├── core/
│   ├── constants/      # App constants
│   ├── services/       # Firebase services
│   ├── utils/          # Utilities (validators, distance calculator)
│   └── widgets/        # Shared widgets
├── features/
│   ├── auth/           # Authentication screens
│   ├── bookings/       # Booking management
│   ├── dashboard/      # Partner dashboard
│   ├── home/           # User home screens
│   ├── profile/        # User profiles
│   └── workshop/       # Workshop details
├── models/             # Data models
├── main_user.dart      # User app entry point
└── main_partner.dart   # Partner app entry point
```

## 🔑 Key Dependencies

- `firebase_core` - Firebase initialization
- `firebase_auth` - Authentication
- `cloud_firestore` - Database
- `firebase_storage` - File storage
- `firebase_messaging` - Push notifications
- `geolocator` - Location services
- `image_picker` - Image selection
- `provider` - State management

## 📝 API Documentation

See the original project specification for complete API documentation including:
- Authentication endpoints
- Workshop management
- Booking operations
- Notification triggers

## 🧪 Testing

```bash
flutter test
```

## 📱 Building for Production

### Android
```bash
flutter build apk -t lib/main_user.dart
flutter build apk -t lib/main_partner.dart
```

### iOS
```bash
flutter build ios -t lib/main_user.dart
flutter build ios -t lib/main_partner.dart
```

## 🔐 Security Notes

- Never commit `firebase_options.dart` to public repositories
- Keep API keys secure
- Review and update Firestore security rules before production
- Implement proper authentication checks

## 📄 License

Private project - All rights reserved
