# LifeCare+ 🏥

<div align="center">

![LifeCare+ Logo](assets/logo/app_icon.png)

**Your Personal Health Companion App**

[![Flutter](https://img.shields.io/badge/Flutter-3.0+-02569B?logo=flutter)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart)](https://dart.dev/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

</div>

---

## 📱 Overview

LifeCare+ is a comprehensive health and wellness mobile application designed to be your personal health companion. Built with Flutter, it provides essential healthcare features including emergency services, AI-powered symptom checking, video consultations, health records management, and more.

## ✨ Features

### 🏠 Dashboard
- Quick access to all health services
- Emergency ambulance calling
- Direct doctor consultation
- One-tap access to critical features

### 🤖 AI-Powered Symptom Checker
- Intelligent symptom analysis using Google Gemini AI
- Personalized health recommendations
- Emergency detection and alerts
- Natural language conversation interface

### 📞 Video Consultations
- Real-time video calls with healthcare professionals
- Powered by Agora RTC Engine
- Secure and reliable communication
- Schedule and manage appointments

### 🚑 Emergency Services
- Quick ambulance calling (Indian Emergency: 108)
- Location sharing with emergency services
- Emergency contact management
- One-tap emergency access

### 📋 Health Records Management
- Store and organize medical records
- PDF document support
- File management system
- Easy access to medical history

### 💊 Medication Tracker
- Track medications and dosages
- Set reminders for medication intake
- Medication history and records

### 🩺 First Aid & CPR Guide
- Step-by-step first aid instructions
- CPR guidelines and procedures
- Emergency response protocols
- Visual guides for common injuries

### 📍 Location Services
- Find nearby hospitals and clinics
- Map integration for healthcare facilities
- Location-based emergency services

### 📡 Bluetooth Integration
- Connect with health monitoring devices
- Bluetooth Low Energy (BLE) support
- Device pairing and management

### 👤 Profile Management
- Complete user profile with medical information
- Editable personal and medical details
- Emergency contact management
- Health statistics tracking

### ⚙️ Settings
- App preferences and customization
- Privacy and security settings
- Notification management
- Data backup options

## 🛠️ Technologies Used

- **Framework**: Flutter 3.0+
- **Language**: Dart 3.0+
- **AI Integration**: Google Gemini AI (flutter_gemini)
- **Video Calling**: Agora RTC Engine
- **Maps**: Flutter Map with OpenStreetMap
- **Bluetooth**: Flutter Blue Plus
- **File Handling**: File Picker, PDF, Path Provider
- **Location**: Geolocator
- **Permissions**: Permission Handler

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.0 or higher)
- [Dart SDK](https://dart.dev/get-dart) (3.0 or higher)
- [Android Studio](https://developer.android.com/studio) or [VS Code](https://code.visualstudio.com/)
- [Git](https://git-scm.com/)
- Android SDK (for Android development)
- Xcode (for iOS development, macOS only)

## 🚀 Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/lifecare_plus.git
   cd lifecare_plus
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Set up environment variables**
   - Create a `.env` file in the root directory
   - Add your API keys:
     ```env
     GEMINI_API_KEY=your_gemini_api_key_here
     AGORA_APP_ID=your_agora_app_id_here
     AGORA_APP_CERTIFICATE=your_agora_certificate_here
     ```

4. **Set up app logo**
   - Place your app logo as `assets/logo/app_icon.png` (1024x1024px recommended)
   - Generate app icons for all platforms:
     ```bash
     flutter pub run flutter_launcher_icons
     ```

5. **Run the app**
   ```bash
   flutter run
   ```

## 📱 Platform Support

- ✅ Android (API 21+)
- ✅ iOS (iOS 12.0+)
- ✅ Web
- ✅ Windows
- ✅ macOS
- ✅ Linux

## 🏗️ Project Structure

```
lifecare_plus/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── screens/                  # All app screens
│   │   ├── dashboard_screen.dart
│   │   ├── ai_chat_screen.dart
│   │   ├── consultation_screen.dart
│   │   ├── video_call_screen.dart
│   │   ├── ambulance_screen.dart
│   │   ├── symptom_checker_screen.dart
│   │   ├── first_aid_screen.dart
│   │   ├── cpr_instructions_screen.dart
│   │   ├── records_screen.dart
│   │   ├── medication_screen.dart
│   │   ├── bluetooth_screen.dart
│   │   ├── profile_screen.dart
│   │   ├── edit_profile_screen.dart
│   │   └── settings_screen.dart
│   ├── services/                  # Business logic services
│   │   ├── bluetooth_service.dart
│   │   ├── consultation_service.dart
│   │   └── file_service.dart
│   └── widgets/                   # Reusable widgets
│       ├── device_card.dart
│       ├── quick_access_card.dart
│       └── upcoming_card.dart
├── assets/
│   └── logo/                      # App logo and icons
├── android/                       # Android platform files
├── ios/                           # iOS platform files
├── web/                           # Web platform files
├── windows/                       # Windows platform files
├── macos/                         # macOS platform files
├── linux/                         # Linux platform files
├── pubspec.yaml                   # Dependencies and configuration
└── README.md                      # This file
```

## 🔧 Configuration

### API Keys Setup

1. **Google Gemini API**
   - Get your API key from [Google AI Studio](https://makersuite.google.com/app/apikey)
   - Add it to `.env` as `GEMINI_API_KEY`

2. **Agora RTC (for video calls)**
   - Sign up at [Agora.io](https://www.agora.io/)
   - Create a project and get your App ID and Certificate
   - Add them to `.env` as `AGORA_APP_ID` and `AGORA_APP_CERTIFICATE`

### App Logo Setup

See [LOGO_SETUP.md](LOGO_SETUP.md) for detailed instructions on setting up your app logo.

## 📖 Usage

### Getting Started

1. Launch the app
2. Navigate through the bottom navigation bar:
   - **Dashboard**: Main screen with quick access
   - **Consult**: Video consultations with doctors
   - **Records**: Health records and documents
   - **Medication**: Medication tracking
   - **AI Assistant**: Chat with AI for health queries

### Key Features Usage

- **Emergency Services**: Tap "Call Ambulance" for immediate emergency access (108 in India)
- **AI Symptom Checker**: Describe your symptoms in natural language
- **Video Consultation**: Schedule and join video calls with healthcare professionals
- **Health Records**: Upload and manage your medical documents
- **Profile**: Update your personal and medical information

## 🔐 Permissions

The app requires the following permissions:

- **Location**: For finding nearby hospitals and emergency services
- **Bluetooth**: For connecting with health monitoring devices
- **Camera & Microphone**: For video consultations
- **Storage**: For saving health records and documents
- **Phone**: For making emergency calls

## 🧪 Testing

Run tests with:
```bash
flutter test
```

## 📦 Building for Production

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## ⚠️ Disclaimer

**Important**: This app is for informational purposes only and is not a substitute for professional medical advice, diagnosis, or treatment. Always seek the advice of your physician or other qualified health provider with any questions you may have regarding a medical condition. Never disregard professional medical advice or delay in seeking it because of something you have read in this app.

In case of a medical emergency, call your local emergency number (108 in India, 911 in the US) immediately.

## 👨‍💻 Author

Developed with ❤️ for better healthcare accessibility.

## 🙏 Acknowledgments

- Google Gemini AI for intelligent health assistance
- Agora.io for video calling infrastructure
- Flutter community for amazing packages and support
- All contributors and testers

## 📞 Support

For support, email your-email@example.com or open an issue in the repository.

---

<div align="center">

**Made with ❤️ using Flutter**

⭐ Star this repo if you find it helpful!

</div>
