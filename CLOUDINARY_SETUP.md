# Cloudinary Setup Guide - Step by Step

Follow these simple steps to set up Cloudinary for image storage in Pitchain.

---

## ✅ Step 1: Create Cloudinary Account

1. Go to [Cloudinary Sign Up](https://cloudinary.com/users/register/free)
2. Fill in your details:
   - Email address
   - Password
   - Choose "Developer" as your role
3. Click **Create Account**
4. Verify your email address
5. You'll be redirected to the Cloudinary Dashboard

**✨ You now have:**
- 25GB storage (free tier)
- 25GB bandwidth per month
- Unlimited transformations

---

## ✅ Step 2: Get Your Cloud Name

1. On the Cloudinary Dashboard, look at the top section
2. You'll see **Account Details** with:
   - **Cloud name**: This is what you need (e.g., `dxyz123abc`)
   - API Key
   - API Secret
3. **Copy your Cloud Name** - you'll need it in Step 4

![Cloudinary Dashboard](https://res.cloudinary.com/demo/image/upload/docs/cloudinary_dashboard.png)

---

## ✅ Step 3: Create Upload Preset

An upload preset allows your app to upload images without exposing API secrets.

1. In the Cloudinary Dashboard, click the **Settings** icon (⚙️) in the top right
2. Click on **Upload** tab in the left sidebar
3. Scroll down to **Upload presets** section
4. Click **Add upload preset** button
5. Configure the preset:
   - **Upload preset name**: Enter `pitchain_uploads` (or any name you prefer)
   - **Signing Mode**: Select **Unsigned** ⚠️ (Very Important!)
   - **Folder**: Enter `pitchain` (optional but recommended for organization)
   - **Use filename or externally defined Public ID**: Toggle OFF
   - **Unique filename**: Toggle ON
6. Click **Save**
7. **Copy the Upload Preset Name** - you'll need it in Step 4

> [!IMPORTANT]
> **Signing Mode MUST be "Unsigned"** for the app to work without backend authentication.

---

## ✅ Step 4: Configure Your App

1. Open the file: `lib/core/config/cloudinary_config.dart`
2. Replace the placeholder values with your credentials:

```dart
class CloudinaryConfig {
  // Replace with your cloud name from Step 2
  static const String cloudName = 'dxyz123abc';  // ← Your cloud name here
  
  // Replace with your upload preset from Step 3
  static const String uploadPreset = 'pitchain_uploads';  // ← Your preset name here
  
  // Keep these as-is
  static const String bookingImagesFolder = 'pitchain/booking_images';
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedFormats = ['jpg', 'jpeg', 'png', 'webp'];
}
```

3. Save the file

---

## ✅ Step 5: Install Dependencies

Open your terminal in the project directory and run:

```bash
cd c:\Users\nishu\.gemini\antigravity\scratch\pitchain
flutter pub get
```

Wait for the packages to download and install.

---

## ✅ Step 6: Test the Setup

### Run the User App:

```bash
flutter run -t lib/main_user.dart
```

### Test Image Upload:

1. Register/Login as a user
2. Browse workshops
3. Select a workshop
4. Click **Create Booking**
5. Fill in vehicle details
6. Capture location
7. Click **Add Images**
8. Select 1-3 test images
9. Click **Submit Booking**

**Expected Result:**
- Images upload successfully
- Booking is created
- You see "Booking created successfully" message

---

## ✅ Step 7: Verify in Cloudinary Dashboard

1. Go back to [Cloudinary Console](https://console.cloudinary.com/)
2. Click **Media Library** in the left sidebar
3. Navigate to the `pitchain/booking_images` folder
4. You should see your uploaded images!
5. Click on any image to see:
   - Image URL
   - Upload date
   - File size
   - Transformations available

---

## 🎉 Setup Complete!

Your Pitchain app is now using Cloudinary for image storage!

**What you can do now:**
- ✅ Upload booking images
- ✅ View images in the app
- ✅ Manage images in Cloudinary dashboard
- ✅ Get automatic image optimization
- ✅ Use CDN for fast delivery worldwide

---

## 🔧 Troubleshooting

### Error: "Invalid cloud name"
**Solution:** 
- Double-check your cloud name in `cloudinary_config.dart`
- Make sure there are no extra spaces
- Cloud name is case-sensitive

### Error: "Upload preset not found"
**Solution:**
- Verify the upload preset name matches exactly
- Make sure the preset is set to **Unsigned** mode
- Check if the preset is enabled

### Error: "Image size exceeds limit"
**Solution:**
- Image must be under 5MB
- Try selecting a smaller image
- Or increase `maxImageSizeBytes` in config

### Images not appearing in dashboard
**Solution:**
- Wait a few seconds and refresh the page
- Check the correct folder: `pitchain/booking_images`
- Verify the upload was successful (check app logs)

### "Failed to upload image" error
**Solution:**
- Check internet connection
- Verify Cloudinary credentials are correct
- Make sure upload preset is Unsigned
- Check app logs for detailed error message

---

## 📊 Monitor Your Usage

1. Go to [Cloudinary Dashboard](https://console.cloudinary.com/)
2. View **Usage** section to see:
   - Storage used
   - Bandwidth used
   - Number of transformations
   - Credits remaining

**Free Tier Limits:**
- 25GB storage
- 25GB bandwidth/month
- Unlimited transformations

---

## 🔐 Security Best Practices

### Current Setup (Unsigned Upload):
✅ **Good for:** Development and testing  
⚠️ **Note:** Anyone with your preset name can upload to your account

### For Production (Recommended):
1. Switch to **Signed** upload preset
2. Implement backend API to generate signed upload URLs
3. Add upload restrictions:
   - File size limits
   - File type restrictions
   - Rate limiting
   - User authentication

### Cloudinary Dashboard Settings:
1. Go to **Settings** → **Security**
2. Enable:
   - **Allowed fetch domains** (restrict where images can be fetched from)
   - **Allowed IP addresses** (if you have a backend)
3. Set up **Upload restrictions** in your upload preset

---

## 🚀 Advanced Features (Optional)

### Image Transformations
Cloudinary can automatically optimize images:

```dart
// Example: Get a thumbnail version
String thumbnailUrl = originalUrl.replaceAll(
  '/upload/',
  '/upload/w_200,h_200,c_fill/',
);
```

### Automatic Format Conversion
Add to your upload preset:
- **Format**: Auto (automatically chooses best format)
- **Quality**: Auto (optimizes quality vs size)

### Lazy Loading
Images are delivered via CDN for fast loading worldwide.

---

## 📝 Next Steps

1. ✅ Test with multiple images
2. ✅ Test on different devices
3. ✅ Monitor usage in dashboard
4. ✅ Consider upgrading to signed uploads for production
5. ✅ Set up image transformation rules

---

## 🔗 Useful Links

- [Cloudinary Console](https://console.cloudinary.com/)
- [Cloudinary Documentation](https://cloudinary.com/documentation)
- [Flutter SDK Guide](https://cloudinary.com/documentation/flutter_integration)
- [Upload Presets Guide](https://cloudinary.com/documentation/upload_presets)
- [Image Transformations](https://cloudinary.com/documentation/image_transformations)

---

## ❓ Need Help?

If you encounter any issues:
1. Check the troubleshooting section above
2. Review Cloudinary documentation
3. Check app logs for detailed error messages
4. Verify all configuration values are correct

**Happy uploading! 🎉**
