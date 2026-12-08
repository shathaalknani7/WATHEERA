import '../models/watheera_models.dart';

/// Arabic and English text of the Sprint 1 screens (NFR-07).
class S {
  static const Map<String, List<String>> _t = {
    // key: [arabic, english]
    'appName': ['وثيرة', 'WATHEERA'],
    'tagline': ['قيادة أكثر أمانًا', 'Safer driving, every trip'],
    'login': ['تسجيل الدخول', 'Log in'],
    'register': ['إنشاء حساب', 'Create account'],
    'noAccount': ['ليس لديك حساب؟ أنشئ حسابًا', "Don't have an account? Sign up"],
    'haveAccount': ['لديك حساب؟ سجّل الدخول', 'Already have an account? Log in'],
    'fullName': ['الاسم الكامل', 'Full name'],
    'mobile': ['رقم الجوال', 'Mobile number'],
    'mobileHint': ['05XXXXXXXX', '05XXXXXXXX'],
    'password': ['كلمة المرور', 'Password'],
    'continue': ['متابعة', 'Continue'],
    'privacyTitle': ['الخصوصية والموافقة', 'Privacy and consent'],
    'privacyIntro': [
      'قبل إنشاء حسابك، نوضح لك البيانات التي يستخدمها وثيرة وسبب استخدامها.',
      'Before your account is created, here is what WATHEERA uses and why.'
    ],
    'privacy1': [
      'الموقع والسرعة: لتسجيل الرحلة واكتشاف تجاوز السرعة.',
      'Location and speed: to record the trip and detect speeding.'
    ],
    'privacy2': [
      'حساسات الحركة: لاكتشاف الفرملة المفاجئة والتسارع الحاد، وتُحلَّل على جهازك.',
      'Motion sensors: to detect harsh braking and acceleration, analyzed on your phone.'
    ],
    'privacy3': [
      'لا يرى أحد بياناتك إلا من تسمح له، ويمكنك حذف حسابك في أي وقت.',
      'No one sees your data unless you allow it, and you can delete your account at any time.'
    ],
    'privacyAgree': [
      'أوافق على جمع بياناتي واستخدامها كما هو موضح',
      'I agree to the collection and use of my data as described'
    ],
    'accept': ['موافق وإرسال الرمز', 'Agree and send code'],
    'decline': ['لا أوافق', 'I do not agree'],
    'declined': [
      'لا يمكن إنشاء الحساب دون الموافقة على الخصوصية.',
      'An account cannot be created without privacy consent.'
    ],
    'otpTitle': ['رمز التحقق', 'Verification code'],
    'otpSent': ['أرسلنا رمزًا من 6 أرقام إلى', 'We sent a 6-digit code to'],
    'verify': ['تحقق', 'Verify'],
    'otpInvalid': ['أدخل الرمز المكوّن من 6 أرقام', 'Enter the 6-digit code'],
    'permTitle': ['الصلاحيات المطلوبة', 'Permissions needed'],
    'permLocation': ['الموقع', 'Location'],
    'permLocationWhy': [
      'لتسجيل مسار الرحلة وسرعتك',
      'To record your route and speed'
    ],
    'permMotion': ['حساسات الحركة', 'Motion sensors'],
    'permMotionWhy': [
      'لاكتشاف الفرملة والتسارع، والجوال في أي وضع',
      'To detect braking and acceleration, with the phone in any position'
    ],
    'allow': ['السماح', 'Allow'],
    'permDenied': [
      'يحتاج وثيرة إذن الموقع لتسجيل الرحلات. يمكنك تفعيله من الإعدادات.',
      'WATHEERA needs location permission to record trips. You can turn it on in Settings.'
    ],
    'openSettings': ['فتح الإعدادات', 'Open Settings'],
    'hello': ['مرحبًا', 'Hello'],
    'startTrip': ['ابدأ الرحلة', 'Start Trip'],
    'autoStartNote': [
      'تبدأ الرحلة تلقائيًا عند تجاوز 15 كم/س',
      'Trips start automatically above 15 km/h'
    ],
    'overallScore': ['تقييمك العام', 'Overall score'],
    'noScore': ['لا توجد رحلات بعد', 'No trips yet'],
    'recentTrips': ['آخر الرحلات', 'Recent trips'],
    'activeTrip': ['رحلة جارية', 'Trip in progress'],
    'speed': ['السرعة', 'Speed'],
    'elapsed': ['المدة', 'Elapsed'],
    'events': ['تنبيهات', 'Alerts'],
    'gpsLost': ['لا توجد إشارة GPS', 'No GPS signal'],
    'endTrip': ['إنهاء الرحلة', 'End Trip'],
    'tripSummary': ['ملخص الرحلة', 'Trip summary'],
    'score': ['التقييم', 'Score'],
    'distance': ['المسافة', 'Distance'],
    'duration': ['المدة', 'Duration'],
    'speeding': ['تجاوز السرعة', 'Speeding'],
    'harshBraking': ['فرملة مفاجئة', 'Harsh braking'],
    'aggressiveAcceleration': ['تسارع حاد', 'Aggressive acceleration'],
    'savedOffline': [
      'حُفظت الرحلة على جهازك وستُرفع عند الاتصال',
      'Trip saved on your phone and will upload when online'
    ],
    'synced': ['تمت مزامنة الرحلة', 'Trip synced'],
    'done': ['تم', 'Done'],
    'km': ['كم', 'km'],
    'kmh': ['كم/س', 'km/h'],
    'min': ['د', 'min'],
    'language': ['English', 'العربية'],
    'logout': ['تسجيل الخروج', 'Log out'],
    'firebaseMissing': [
      'لم يتم إعداد Firebase بعد. شغّلي flutterfire configure (انظري README).',
      'Firebase is not configured yet. Run flutterfire configure (see README).'
    ],
    'error': ['حدث خطأ', 'Something went wrong'],
    // New design (Sprint 1 UI refresh)
    'loading': ['جارٍ تجهيز الحساسات…', 'Getting the sensors ready…'],
    'welcomeBack': ['مرحبًا بعودتك', 'Welcome back'],
    'loginSub': ['سجّل الدخول لمتابعة رحلاتك وتقييمك', 'Log in to see your trips and score'],
    'createSub': ['خطوات بسيطة وتبدأ رحلتك الآمنة', 'A few quick steps to start driving safer'],
    'step': ['الخطوة', 'Step'],
    'of': ['من', 'of'],
    'resendHint': ['لم يصلك الرمز؟ ارجع وتأكد من الرقم', "No code? Go back and check the number"],
    'permSub': ['نحتاج إذنين فقط لتعمل وثيرة', 'WATHEERA needs just two permissions'],
    'navHome': ['الرئيسية', 'Home'],
    'navReports': ['التقارير', 'Reports'],
    'navProfile': ['حسابي', 'Profile'],
    'goodMorning': ['صباح الخير', 'Good morning'],
    'goodEvening': ['مساء الخير', 'Good evening'],
    'scoreHint': ['مستوى قيادتك في آخر الرحلات', 'Your driving across recent trips'],
    'excellent': ['قيادة ممتازة', 'Excellent driving'],
    'good': ['قيادة جيدة', 'Good driving'],
    'needsCare': ['تحتاج انتباه', 'Needs attention'],
    'myTrips': ['رحلاتي الأخيرة', 'My recent trips'],
    'report': ['التقرير', 'Report'],
    'morningTrip': ['رحلة الصباح', 'Morning trip'],
    'afternoonTrip': ['رحلة الظهر', 'Afternoon trip'],
    'eveningTrip': ['رحلة المساء', 'Evening trip'],
    'nightTrip': ['رحلة الليل', 'Night trip'],
    'today': ['اليوم', 'Today'],
    'yesterday': ['أمس', 'Yesterday'],
    'maxSpeed': ['أعلى سرعة', 'Top speed'],
    'avgSpeed': ['متوسط السرعة', 'Avg speed'],
    'alertsCount': ['تنبيهات', 'alerts'],
    'noAlerts': ['بدون تنبيهات · ممتاز', 'No alerts · great'],
    'betterThanLast': ['أفضل من رحلتك السابقة بـ', 'better than your last trip by'],
    'worseThanLast': ['أقل من رحلتك السابقة بـ', 'lower than your last trip by'],
    'sameAsLast': ['نفس مستوى رحلتك السابقة', 'Same as your last trip'],
    'noTripsHint': ['ابدأ أول رحلة وبيطلع تقييمك هنا', 'Start your first trip to see your score here'],
    'recording': ['تسجيل الرحلة', 'Recording'],
    'limit': ['الحد', 'Limit'],
    'brakeAccel': ['فرملة / تسارع', 'Brake / accel'],
    'offlineAlert': ['تنبيه صوتي · يعمل بدون إنترنت', 'Sound alert · works offline'],
    'tripDetails': ['تفاصيل الرحلة', 'Trip details'],
    'route': ['مسار الرحلة', 'Route'],
    'routeHint': ['من GPS · النقاط = أحداث', 'From GPS · dots = events'],
    'noRoute': ['لا يوجد مسار GPS لهذه الرحلة', 'No GPS route for this trip'],
    'speedOverTrip': ['السرعة خلال الرحلة', 'Speed during the trip'],
    'alertsTitle': ['التنبيهات', 'Alerts'],
    'weeklyReport': ['التقرير الأسبوعي', 'Weekly report'],
    'totalAlerts': ['مجموع التنبيهات', 'Total alerts'],
    'tripsCount': ['عدد الرحلات', 'Trips'],
    'totalDistance': ['المسافة الكلية', 'Total distance'],
    'weekTopSpeed': ['أعلى سرعة في الأسبوع', 'Top speed this week'],
    'prevWeek': ['الأسبوع السابق', 'Previous week'],
    'nextWeek': ['الأسبوع التالي', 'Next week'],
    'myScore': ['تقييمي', 'My score'],
    'languageLabel': ['اللغة', 'Language'],
    'soundAlerts': ['التنبيه الصوتي', 'Sound alerts'],
    'autoStart': ['بدء الرحلة تلقائيًا', 'Start trips automatically'],
    'sync': ['المزامنة', 'Sync'],
    'syncAllDone': ['كل الرحلات محفوظة في السحابة', 'All trips are backed up'],
    'syncPending': ['رحلات تنتظر الرفع', 'trips waiting to upload'],
    'syncNow': ['زامن الآن', 'Sync now'],
    'deleteAccount': ['حذف الحساب', 'Delete account'],
    'deleteConfirm': ['سيتم حذف حسابك ورحلاتك نهائيًا. متأكد؟', 'Your account and trips will be deleted for good. Are you sure?'],
    'delete': ['حذف', 'Delete'],
    'cancel': ['إلغاء', 'Cancel'],
    'version': ['وثيرة · الإصدار 1.0', 'WATHEERA · version 1.0'],
  };

  static String of(String key, Language lang) {
    final pair = _t[key];
    if (pair == null) return key;
    return lang == Language.arabic ? pair[0] : pair[1];
  }
}
