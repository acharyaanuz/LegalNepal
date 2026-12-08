# LegalNepal

📋 Project Overview
LegalNepal is a Flutter-based mobile/web application for legal consultations in Nepal, connecting clients with verified lawyers. It includes a Django REST Framework backend for API services.
Key Features
- Client Features: Lawyer search & booking, consultation management, legal articles, AI legal assistant, favorites, messaging
- Lawyer Features: Dashboard with stats, consultation management (accept/decline/complete), client messaging
- Shared: Authentication (JWT), Dark/Light theme, Real-time messaging, Push notifications ready
  🏗️ Architecture
  LegalNepal/
  ├── lib/                          # Flutter Frontend
  │   ├── main.dart                 # App entry, providers, routing
  │   ├── models.dart               # Data models (User, Lawyer, Consultation, etc.)
  │   ├── theme.dart                # Theming (light/dark, colors, decorations)
  │   ├── splash.dart               # Splash screen
  │   ├── onboarding.dart           # Onboarding flow
  │   ├── login.dart / register.dart # Auth screens
  │   ├── client_home.dart          # Client dashboard
  │   ├── lawyer_home.dart          # Lawyer dashboard
  │   ├── lawyer_search.dart        # Lawyer search & filtering
  │   ├── lawyer_profile.dart       # Lawyer profile view/edit
  │   ├── consultations.dart        # Consultation list, booking, details
  │   ├── messages.dart             # Inbox & chat screens
  │   ├── categories.dart           # Legal categories/articles
  │   ├── assistant.dart            # AI legal assistant
  │   ├── saved_lawyers.dart        # Favorites/saved lawyers
  │   ├── profile.dart              # User profile
  │   ├── widgets/common_widgets.dart # Reusable UI components
  │   └── services/                 # State management (Provider pattern)
  │       ├── safe_change_notifier.dart  # Base class fixing disposal errors
  │       ├── api_service.dart           # HTTP client with JWT handling
  │       ├── auth_provider.dart         # Auth state management
  │       ├── lawyer_provider.dart       # Lawyer search/favorites
  │       ├── consultation_provider.dart # Consultation CRUD
  │       ├── legal_content_provider.dart # Legal articles
  │       └── app_settings.dart          # User preferences
  ├── backend/                      # Django REST API
  │   ├── manage.py
  │   ├── legalnepal/               # Django project settings
  │   ├── accounts/                 # Custom user model, auth
  │   ├── lawyers/                  # Lawyer profiles, verification
  │   ├── consultations/            # Consultation booking, status
  │   ├── legal_information/        # Categories, articles
  │   ├── favourites/               # Saved lawyers/articles
  │   └── requirements.txt
  ├── android/ ios/ web/ macos/ windows/ linux/  # Platform projects
  └── pubspec.yaml                  # Flutter dependencies
  🔧 Tech Stack
  Layer	Technology
  Frontend	Flutter 3.19+, Dart 3.3+
  State Management	Provider (ChangeNotifier)
  Backend	Django 5.2 LTS, Django REST Framework 3.16
  Auth	JWT (djangorestframework-simplejwt)
  Database	SQLite (dev), PostgreSQL (prod)
  API Docs	drf-spectacular (Swagger/OpenAPI)
  AI Integration	OpenRouter (configurable model)
  Deployment	Render (backend), Firebase/Vercel (web)
  📱 Core User Flows
  Client Flow
1. Onboarding → Login/Register → Client Home
2. Browse Lawyers → Filter by category/city → View Profile
3. Book Consultation → Select date/method/notes → Submit Request
4. Track Consultations → Pending/Active/Past tabs
5. Chat → Message lawyer within consultation
6. Complete → Rate lawyer after completion
   Lawyer Flow
1. Login → Lawyer Home (stats dashboard)
2. View Requests → All/Pending/Active/Past tabs
3. Accept/Decline → Review details → Accept or Reject
4. Manage Active → Chat with client, Complete with notes
5. Profile → Edit specialization, fee, bio, availability
   🗄️ Data Models
   User
   User {
   id, fullName, emailOrPhone, role ('client'|'lawyer'),
   avatarUrl, bio, location, languages, experienceYears, verified
   }
   Lawyer (extends User profile)
   Lawyer {
   id (LawyerProfile), userId (User), name, specialization,
   experienceYears, location, languages, fee, verified,
   avatarUrl, rating, reviewCount, isDemo, bio, practiceAreas
   }
   Consultation
   Consultation {
   id, clientId, lawyerId, category, preferredDate, method,
   status ('pending'|'accepted'|'completed'|'cancelled'|'rejected'),
   notes, createdAt, updatedAt, lawyer, meetingLink, address,
   hasReview, clientName, lawyerName
   }
   ChatMessage
   ChatMessage {
   id, senderId, senderName, body, createdAt
   }
   🔌 API Endpoints (Backend)
   Feature	Endpoints
   Auth	POST /api/accounts/register/, POST /api/auth/token/, POST /api/auth/token/refresh/, GET/PATCH /api/accounts/me/, POST /api/accounts/change-password/, DELETE /api/accounts/delete/
   Lawyers	GET/POST /api/lawyers/, GET/PATCH /api/lawyers/{id}/, GET/POST/PATCH /api/lawyers/me/
   Consultations	GET/POST /api/consultations/, GET/PATCH /api/consultations/{id}/, GET/POST /api/consultations/{id}/messages/, POST /api/consultations/{id}/review/
   Legal Content	GET /api/legal/categories/, GET /api/legal/articles/, GET /api/legal/articles/{slug}/
   Favorites	GET/POST /api/favourites/lawyers/, DELETE /api/favourites/lawyers/{id}/, GET/POST /api/favourites/articles/, DELETE /api/favourites/articles/{id}/
   AI Assistant	POST /api/assistant/chat/
   🚀 Local Development Setup
   Backend (Django)
   cd backend
   ..\.venv\Scripts\Activate.ps1
   python -m pip install -r requirements.txt
   Copy-Item .env.example .env
   python manage.py migrate
   python manage.py runserver 0.0.0.0:8001
# Optional: python manage.py seed_demo_lawyers (with DJANGO_DEBUG=True)
Frontend (Flutter)
# From workspace root
flutter pub get

# Android Emulator
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8001/api

# Physical Device (replace with your machine's IP)
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8001/api

# Web/Desktop (localhost)
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8001/api
Environment Variables (Backend .env)
DJANGO_SECRET_KEY=your-secret-key
DJANGO_DEBUG=True
DJANGO_ALLOWED_HOSTS=localhost,127.0.0.1,10.0.2.2
DATABASE_URL=sqlite:///db.sqlite3  # or postgres://...
AI_API_KEY=your-openrouter-key
AI_API_URL=https://openrouter.ai/api/v1/chat/completions
AI_MODEL=openrouter/free
🐛 Known Issues & Fixes Applied
1. Widget Disposal Assertion Error (FIXED)
   Error: 'package:flutter/src/widgets/framework.dart': Failed assertion: line 6281 pos 12: '_dependents.isEmpty': is not true
   Cause: Provider called notifyListeners() after modal bottom sheet/dialog was dismissed.
   Fix:
- Created SafeChangeNotifier base class catching the assertion
- Modified _submit() to pop bottom sheet BEFORE async call
- Capture Navigator and ScaffoldMessenger before popping
2. Duplicate Lawyer Entries (HANDLED)
   Fix: dropdownLawyersById map in _NewConsultationSheet deduplicates by profile ID.
3. Active Consultation Blocking (IMPLEMENTED)
   Logic: Client cannot book another consultation with same lawyer while one is pending/accepted.
   📦 Build & Deployment
   Android APK/AAB
   flutter build apk --release --dart-define=API_BASE_URL=https://legalnepal-backend.onrender.com/api
   flutter build appbundle --release --dart-define=API_BASE_URL=https://legalnepal-backend.onrender.com/api
   iOS
   flutter build ios --release --dart-define=API_BASE_URL=https://legalnepal-backend.onrender.com/api
# Then archive in Xcode
Web
flutter build web --release --dart-define=API_BASE_URL=https://legalnepal-backend.onrender.com/api
# Deploy build/web/ to Firebase Hosting, Vercel, or Netlify
Backend (Production)
- Set DJANGO_DEBUG=False
- Use strong DJANGO_SECRET_KEY
- Configure DJANGO_ALLOWED_HOSTS with exact domains
- Use PostgreSQL (DATABASE_URL=postgres://...)
- Enable HTTPS, secure cookies, HSTS
- Run with Gunicorn + Whitenoise
  🧪 Testing
# Unit/widget tests
flutter test

# Integration tests (if added)
flutter test integration_test/

# Backend tests
cd backend
python manage.py test
📝 Future Enhancements (Roadmap)
Phase 1 - Core Polish
- ☐ Push notifications (FCM)
- ☐ Offline support with local caching
- ☐ Lawyer availability calendar
- ☐ Consultation reminders
  Phase 2 - Advanced Features
- ☐ Video call integration (WebRTC/Agora)
- ☐ Document upload/sharing in chat
- ☐ Payment integration (eSewa/Khalti/Stripe)
- ☐ Multi-language support (Nepali/English)
  Phase 3 - Scale & AI
- ☐ AI-powered legal document review
- ☐ Lawyer recommendation engine
- ☐ Analytics dashboard for lawyers
- ☐ Admin panel for content moderation
  🤝 Contributing
1. Fork the repository
2. Create feature branch: git checkout -b feature/amazing-feature
3. Commit changes: git commit -m 'Add amazing feature'
4. Push to branch: git push origin feature/amazing-feature
5. Open a Pull Request
   📄 License
   Proprietary - LegalNepal Team
   📞 Support
- Backend API Docs: https://legalnepal-backend.onrender.com/api/docs/
- Issues: GitHub Issues tab
- Email: support@legalnepal.com 
- LegalNepal App