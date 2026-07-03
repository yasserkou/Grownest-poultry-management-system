# GrowNest — Integration Guide
## دليل التكامل بين Flutter و Django Backend

---

## 🚀 البدء السريع

### 1. تشغيل Backend

```bash
cd grownest_backend
pip install -r requirements.txt
python manage.py migrate
python manage.py runserver 0.0.0.0:8000
```

### 2. تشغيل Flutter

```bash
cd flutter_app
flutter pub get
flutter run
```

> التطبيق يستخدم `http://10.0.2.2:8000` للـ Android Emulator تلقائياً.

---

## 📱 إعداد URL حسب البيئة

**ملف:** `lib/core/config/env_config.dart`

| البيئة | URL | كيفية التفعيل |
|--------|-----|-------------|
| Android Emulator | `http://10.0.2.2:8000` | `const kEnvConfig = AndroidEmulatorEnv()` ✅ |
| جهاز حقيقي | `http://192.168.X.X:8000` | `const kEnvConfig = PhysicalDeviceEnv()` |
| Production | `https://api.grownest.app` | `const kEnvConfig = ProductionEnv()` |

للجهاز الحقيقي، غيّر IP في `PhysicalDeviceEnv.baseUrl` ليطابق IP جهازك المضيف.

---

## 🔐 تدفق المصادقة

```
تشغيل التطبيق
    ↓
_StartupRouter يفحص JWT في flutter_secure_storage
    ↓
┌─────────────────────────────────────────────┐
│ Token موجود + صالح                          │
│   ↓                                         │
│ GET /api/accounts/me/                       │
│   ├── eleveur + is_approved: true  → Dashboard │
│   ├── eleveur + is_approved: false → Pending   │
│   └── client/admin               → BuyerHome  │
├─────────────────────────────────────────────┤
│ Token غير موجود / منتهي                     │
│   → LoginScreen                             │
└─────────────────────────────────────────────┘
```

---

## 📡 Endpoints المُنفَّذة

### Auth
| Endpoint | Method | مُنفَّذ في Flutter |
|----------|--------|------------------|
| `/api/auth/users/` | POST | ✅ `AuthRemoteDataSource.register()` |
| `/api/auth/jwt/create/` | POST | ✅ `AuthRemoteDataSource.login()` |
| `/api/auth/jwt/refresh/` | POST | ✅ `AuthRemoteDataSource.refreshAccessToken()` |
| `/api/accounts/me/` | GET | ✅ `AuthRemoteDataSource.getCurrentUser()` |
| `/api/accounts/me/` | PATCH | ✅ `AuthRemoteDataSource.updateProfile()` |

### Tracking
| Endpoint | Method | DataSource |
|----------|--------|-----------|
| `/api/tracking/hangars/` | GET/POST | ✅ `HangarRemoteDataSource` |
| `/api/tracking/hangars/{id}/` | PATCH/DELETE | ✅ `HangarRemoteDataSource` |
| `/api/tracking/hangars/{id}/mark-full/` | POST | ✅ `HangarRemoteDataSource` |
| `/api/tracking/lots/` | GET/POST | ✅ `PouletRemoteDataSource` |
| `/api/tracking/lots/{id}/mortality/` | POST | ✅ `PouletRemoteDataSource` |
| `/api/tracking/vaccins/` | GET | ✅ `VaccinsRemoteDataSource` |
| `/api/tracking/vaccins/{id}/mark-done/` | POST | ✅ `VaccinsRemoteDataSource` |
| `/api/tracking/feed/` | GET/POST | ✅ `AlimentationRemoteDataSource` |

### Finance
| Endpoint | DataSource |
|----------|-----------|
| `/api/finance/ledger/` | ✅ `FinanceRemoteDataSource` |
| `/api/finance/ventes/` | ✅ `VentesRemoteDataSource` |
| `/api/finance/depenses/` | ✅ `DepensesRemoteDataSource` |
| `/api/finance/factures/` | ✅ `FacturesRemoteDataSource` |
| `/api/finance/employees/` | ✅ `EmployeesRemoteDataSource` |

---

## 🔧 الملفات المعدَّلة

| الملف | التغيير |
|-------|---------|
| `lib/core/constants/api_constants.dart` | تصحيح baseUrl + كل endpoints |
| `lib/core/config/env_config.dart` | **جديد** — إدارة URL حسب البيئة |
| `lib/core/network/api_client.dart` | **جديد** — HTTP client حقيقي + Bearer token |
| `lib/core/errors/api_exceptions.dart` | تصنيف الأخطاء بـ HTTP codes |
| `lib/shared/services/token_service.dart` | **جديد** — JWT في flutter_secure_storage |
| `lib/features/auth/data/models/user_model.dart` | مطابقة CustomUserSerializer |
| `lib/features/auth/domain/entities/user.dart` | إضافة role, isApproved, isEleveur |
| `lib/features/auth/data/datasources/auth_remote_ds.dart` | تنفيذ Djoser endpoints |
| `lib/features/auth/data/repositories/auth_repository_impl.dart` | Remote-first |
| `lib/features/auth/presentation/state/auth_notifier.dart` | startup check + error handling |
| `lib/app/app.dart` | _StartupRouter — JWT-aware navigation |
| `lib/app/dependency_injection.dart` | إضافة TokenService + ApiClient |
| `lib/features/auth/presentation/screens/register_screen.dart` | role + re_password |
| `lib/features/auth/presentation/screens/login_screen.dart` | pending approval check |
| `lib/features/auth/presentation/screens/pending_approval_screen.dart` | **جديد** |
| `lib/features/poulets/domain/entities/hangar_entity.dart` | إضافة backendId |
| `lib/features/poulets/data/datasources/hangar_local_ds.dart` | إضافة saveHangar/replaceAll |
| `lib/features/poulets/data/datasources/hangar_remote_ds.dart` | **جديد** |
| `lib/features/poulets/data/repositories/hangar_repository_impl.dart` | Remote-first |
| `lib/features/poulets/data/datasources/poulet_remote_ds.dart` | **جديد** |
| `lib/features/alimentation/data/datasources/alimentation_remote_ds.dart` | **جديد** |
| `lib/features/vaccins/data/models/vaccin_model.dart` | دعم local + API formats |
| `lib/features/vaccins/data/datasources/vaccins_remote_ds.dart` | **جديد** |
| `lib/features/transactions/data/datasources/ventes_remote_ds.dart` | **جديد** |
| `lib/features/transactions/data/datasources/depenses_remote_ds.dart` | **جديد** |
| `lib/features/transactions/data/datasources/finance_remote_ds.dart` | **جديد** |
| `lib/features/transactions/data/datasources/factures_remote_ds.dart` | **جديد** |
| `lib/features/transactions/data/datasources/employees_remote_ds.dart` | **جديد** |
| `lib/features/alerts/data/datasources/alerts_remote_ds.dart` | **جديد** |

---

## ⚠️ ما تبقى للإكمال

### الأولوية العالية
1. **ربط PouletNotifier بـ PouletRemoteDataSource** — نفس نمط HangarRepositoryImpl
2. **ربط VaccinsNotifier بـ VaccinsRemoteDataSource** — loadVaccins من API
3. **ربط AlimentationNotifier بـ AlimentationRemoteDataSource**
4. **ربط FinanceNotifier بـ FinanceRemoteDataSource** لبيانات Ledger

### الأولوية المتوسطة
5. **Retry logic** عند 401 — جرّب refreshToken ثم أعد الطلب
6. **Market endpoints** — ربط `/api/market/ads/` و `/api/market/favourites/`
7. **Token Interceptor** — refresh تلقائي قبل انتهاء الصلاحية

### الأولوية المنخفضة
8. **File upload** — صورة profile عبر multipart
9. **Push notifications** — عند موافقة admin على الـ eleveur

---

## 🔒 ملاحظات الأمان

### Backend (مطلوبة قبل Production)
```python
# settings.py — يجب نقل هذه القيم إلى .env
SECRET_KEY = os.environ.get('DJANGO_SECRET_KEY')
DATABASE_PASSWORD = os.environ.get('DB_PASSWORD')
DEBUG = os.environ.get('DEBUG', 'False') == 'True'
CORS_ALLOWED_ORIGINS = ['https://yourapp.com']
```

### Flutter
- ✅ Tokens مخزنة في `flutter_secure_storage` (EncryptedSharedPreferences)
- ✅ لا secrets في الكود
- ✅ HTTPS في production
