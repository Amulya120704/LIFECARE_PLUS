# App Logo Setup Guide

Your Flutter app is now configured to use your LIFE CARE logo! Follow these steps to set it up:

## Step 1: Add Your Logo

1. Save your app logo image as: `assets/logo/app_icon.png`
2. **Recommended specifications**:
   - Format: PNG (with transparency if needed)
   - Size: 1024x1024 pixels (square)
   - Design: Your LIFE CARE logo with heart, medical cross, heartbeat line, and leaf

## Step 2: Update pubspec.yaml

After adding your logo file, uncomment this line in `pubspec.yaml`:

```yaml
assets:
  - .env
  - assets/logo/app_icon.png  # Uncomment this line
```

## Step 3: Generate Icons

Run these commands in your terminal:

```bash
# Install dependencies
flutter pub get

# Generate all app icons for all platforms
flutter pub run flutter_launcher_icons
```

This will automatically generate icons for:
- ✅ **Android** - All density folders (hdpi, mdpi, xhdpi, xxhdpi, xxxhdpi) + adaptive icon
- ✅ **iOS** - All required sizes (20px to 1024px)
- ✅ **Web** - 192px and 512px icons + maskable versions
- ✅ **Windows** - .ico file
- ✅ **macOS** - All required sizes

## Step 4: Build Your App

After generating icons, build your app normally:

```bash
# For Android
flutter build apk
# or
flutter build appbundle

# For iOS
flutter build ios

# For Web
flutter build web
```

Your logo will now appear as the app icon on all platforms! 🎉

## Troubleshooting

- **Logo not showing?** Make sure you've run `flutter pub run flutter_launcher_icons` after adding your logo
- **Build errors?** Ensure your logo file is exactly 1024x1024 pixels and in PNG format
- **Need to update the logo?** Replace `assets/logo/app_icon.png` and run the icon generation command again

## Current Configuration

The icon generation is configured with:
- **Android adaptive icon**: White background with your logo as foreground
- **Web theme color**: #0175C2 (blue)
- **Web background**: White
- **All platforms**: Enabled

Your logo will be automatically resized and optimized for each platform's requirements.

