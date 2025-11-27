/// Cloudinary Configuration
/// 
/// To set up Cloudinary:
/// 1. Create a free account at https://cloudinary.com/users/register/free
/// 2. Get your cloud name from the dashboard
/// 3. Create an unsigned upload preset:
///    - Go to Settings > Upload > Upload presets
///    - Click "Add upload preset"
///    - Set Signing Mode to "Unsigned"
///    - Set Folder to "pitchain" (optional but recommended)
///    - Save the preset name
/// 4. Replace the values below with your credentials

class CloudinaryConfig {
  // TODO: Replace with your Cloudinary cloud name
  // Find it at: https://console.cloudinary.com/
  static const String cloudName = 'dg92ectbm';
  
  // TODO: Replace with your upload preset name
  // Create at: Settings > Upload > Upload presets
  static const String uploadPreset = 'pitchain_uploads';
  
  // Folder structure for organizing images
  static const String bookingImagesFolder = 'pitchain/booking_images';
  
  // Image upload settings
  static const int maxImageSizeBytes = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedFormats = ['jpg', 'jpeg', 'png', 'webp'];
}
