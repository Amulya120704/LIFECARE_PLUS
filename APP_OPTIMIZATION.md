# LifeCare+ - Health Companion App

A Flutter-based personal health companion app with AI-powered medical guidance, telemedicine, health records, and more.

## Features

✅ **AI Health Assistant** - Offline medical knowledge base with patient-friendly explanations  
✅ **Video Consultation** - Connect with healthcare providers via Agora RTM  
✅ **Health Records** - Manage medical documents and history  
✅ **Medication Tracking** - Track prescribed medications  
✅ **Emergency Services** - Quick access to ambulance with location sharing  
✅ **Bluetooth Connectivity** - Connect health devices  
✅ **Multi-device Support** - Fully responsive on all screen sizes  

## Device Compatibility

- **Minimum Android API:** 21 (Android 5.0)
- **Target Android API:** 34 (Android 14)
- **Minimum iOS:** iOS 11.0
- **Screen Support:** Small phones (4.5") to large tablets (10"+)

## App Size

- **Debug APK:** ~100-150 MB (unoptimized)
- **Release APK:** **< 50 MB** (optimized with:)
  - R8/ProGuard minification enabled
  - Resource shrinking enabled
  - Unused code removal
  - Asset optimization

## Building the App

### For Android (Optimized Release Build)

```bash
# Install dependencies
flutter pub get

# Build optimized release APK (< 50 MB)
flutter build apk --release --split-per-abi

# Or build universal APK
flutter build apk --release
```

**Result:** APK will be in `build/app/outputs/flutter-apk/`

### For Android (App Bundle for Google Play)

```bash
# Create App Bundle for smaller downloads
flutter build appbundle --release
```

### For Web

```bash
# Run on Chrome/Edge
flutter run -d chrome
flutter run -d edge

# Build for web
flutter build web --release
```

## Responsive UI

The app automatically adapts to:
- Small phones (4.5" - 5.5")
- Regular phones (5.5" - 6.5")
- Large phones & tablets (6.5"+)
- Landscape and portrait orientations
- System font size changes

## Optimization Techniques Used

1. **Code Minification:** ProGuard/R8 shrinks code
2. **Resource Shrinking:** Removes unused resources
3. **Enable VectorDrawable:** Uses vector graphics (smaller than PNG)
4. **Lazy Loading:** Screens load only when needed
5. **Image Optimization:** Compressed images in assets
6. **Dependency Pruning:** Removed unused `google_generative_ai`
7. **Offline AI:** Local chatbot (no large models bundled)

## Permissions

- **INTERNET** - For API calls and telemedicine
- **ACCESS_FINE/COARSE_LOCATION** - For emergency services
- **CALL_PHONE** - For emergency calls
- **BLUETOOTH** - For health device pairing
- **CAMERA** - For video consultations (if enabled)
- **MICROPHONE** - For video consultations (if enabled)

## System Requirements

- Flutter 3.0+
- Dart 3.0+
- Android SDK 21+
- iOS 11.0+

## Installation

```bash
# Clone repository
git clone <repository-url>
cd lifecare_plus

# Get dependencies
flutter pub get

# Run on device/emulator
flutter run

# Or run on web
flutter run -d chrome
```

## Known Limitations

- AI chat is offline-only (no real-time medical research)
- Video consultation requires Agora credentials
- Some features may require runtime permissions on Android 6.0+

## Future Enhancements

- Push notifications
- Offline database sync
- Advanced health analytics
- Appointment scheduling
- Integration with wearables
- Multi-language support

## Support

For issues or questions, please contact the development team.

## License

Proprietary - LifeCare+ Health Solutions
