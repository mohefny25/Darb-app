import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const delegate = _AppLocalizationsDelegate();

  bool get isArabic => locale.languageCode == 'ar';

  String _t(String ar, String en) => isArabic ? ar : en;

  // ── General ──────────────────────────────────────────────────────────────
  String get appName => _t('درب', 'DARB');
  String get confirm => _t('تأكيد', 'Confirm');
  String get cancel => _t('إلغاء', 'Cancel');
  String get save => _t('حفظ', 'Save');
  String get edit => _t('تعديل', 'Edit');
  String get delete => _t('حذف', 'Delete');
  String get back => _t('رجوع', 'Back');
  String get next => _t('التالي', 'Next');
  String get done => _t('تم', 'Done');
  String get loading => _t('جاري التحميل...', 'Loading...');
  String get retry => _t('إعادة المحاولة', 'Retry');
  String get search => _t('بحث', 'Search');
  String get yes => _t('نعم', 'Yes');
  String get no => _t('لا', 'No');
  String get or => _t('أو', 'Or');
  String get error => _t('خطأ', 'Error');
  String get success => _t('تم بنجاح', 'Success');
  String get unknownError => _t('حدث خطأ غير متوقع', 'An unexpected error occurred');

  // ── Auth ─────────────────────────────────────────────────────────────────
  String get welcomeBack => _t('!أهلاً بعودتك', 'Welcome Back!');
  String get welcomeBackSubtitle => _t('سجّل دخولك لمتابعة رحلاتك', 'Sign in to continue your journey');
  String get createAccountSubtitle => _t('انضم إلينا وابدأ رحلتك الآن', 'Join us and start your journey');
  String get login => _t('تسجيل الدخول', 'Login');
  String get logout => _t('تسجيل الخروج', 'Logout');
  String get register => _t('إنشاء حساب', 'Create Account');
  String get email => _t('البريد الإلكتروني', 'Email');
  String get emailHint => _t('أدخل بريدك الإلكتروني', 'Enter your email');
  String get password => _t('كلمة المرور', 'Password');
  String get passwordHint => _t('٨ أحرف على الأقل', 'Min. 8 characters');
  String get confirmPassword => _t('تأكيد كلمة المرور', 'Confirm Password');
  String get forgotPassword => _t('نسيت كلمة المرور؟', 'Forgot password?');
  String get resetPassword => _t('إعادة تعيين كلمة المرور', 'Reset Password');
  String get dontHaveAccount => _t('ليس لديك حساب؟', "Don't have an account?");
  String get alreadyHaveAccount => _t('لديك حساب بالفعل؟', 'Already have an account?');
  String get phone => _t('رقم الهاتف', 'Phone Number');
  String get phoneHint => _t('أدخل رقم هاتفك', 'Enter your phone number');
  String get fullName => _t('الاسم الكامل', 'Full Name');
  String get fullNameHint => _t('أدخل اسمك الكامل', 'Enter your full name');

  // ── Profile ───────────────────────────────────────────────────────────────
  String get profile => _t('الملف الشخصي', 'Profile');
  String get editProfile => _t('تعديل الملف الشخصي', 'Edit Profile');
  String get personalInfo => _t('المعلومات الشخصية', 'Personal Info');
  String get name => _t('الاسم', 'Name');
  String get role => _t('الدور', 'Role');
  String get roleRider => _t('راكب', 'Rider');
  String get roleDriver => _t('سائق', 'Driver');
  String get memberSince => _t('عضو منذ', 'Member since');
  String get profileUpdated => _t('تم تحديث الملف الشخصي', 'Profile updated');

  // ── Ride ─────────────────────────────────────────────────────────────────
  String get rides => _t('الرحلات', 'Rides');
  String get newRide => _t('رحلة جديدة', 'New Ride');
  String get rideDetails => _t('تفاصيل الرحلة', 'Ride Details');
  String get pickupLocation => _t('موقع الانطلاق', 'Pickup Location');
  String get pickupHint => _t('أدخل موقع الانطلاق', 'Enter pickup location');
  String get destination => _t('الوجهة', 'Destination');
  String get destinationHint => _t('أدخل الوجهة', 'Enter destination');
  String get distance => _t('المسافة', 'Distance');
  String get price => _t('السعر', 'Price');
  String get requestRide => _t('طلب رحلة', 'Request Ride');
  String get cancelRide => _t('إلغاء الرحلة', 'Cancel Ride');
  String get rideHistory => _t('سجل الرحلات', 'Ride History');
  String get noRidesYet => _t('لا توجد رحلات بعد', 'No rides yet');

  // ── Ride Status ───────────────────────────────────────────────────────────
  String get statusSearching => _t('جاري البحث عن سائق...', 'Searching for a driver...');
  String get statusAccepted => _t('تم قبول الرحلة', 'Ride accepted');
  String get statusOnTheWay => _t('السائق في الطريق', 'Driver on the way');
  String get statusInProgress => _t('الرحلة جارية', 'Ride in progress');
  String get statusCompleted => _t('اكتملت الرحلة', 'Ride completed');
  String get statusCancelled => _t('تم إلغاء الرحلة', 'Ride cancelled');

  // ── Payment ───────────────────────────────────────────────────────────────
  String get payments => _t('المدفوعات', 'Payments');
  String get paymentHistory => _t('سجل المدفوعات', 'Payment History');
  String get totalAmount => _t('المبلغ الإجمالي', 'Total Amount');
  String get paymentMethod => _t('طريقة الدفع', 'Payment Method');
  String get cash => _t('نقداً', 'Cash');
  String get card => _t('بطاقة', 'Card');
  String get noPaymentsYet => _t('لا توجد مدفوعات بعد', 'No payments yet');

  // ── Rating ────────────────────────────────────────────────────────────────
  String get ratings => _t('التقييمات', 'Ratings');
  String get rateYourRide => _t('قيّم رحلتك', 'Rate your ride');
  String get rateDriver => _t('قيّم السائق', 'Rate the driver');
  String get yourRating => _t('تقييمك', 'Your Rating');
  String get submitRating => _t('إرسال التقييم', 'Submit Rating');
  String get addComment => _t('أضف تعليقاً (اختياري)', 'Add a comment (optional)');
  String get noRatingsYet => _t('لا توجد تقييمات بعد', 'No ratings yet');
  String get selectRatingFirst => _t('الرجاء تحديد عدد النجوم أولاً', 'Please select a star rating first');
  String get writeFeedbackHint => _t('اكتب تعليقك هنا...', 'Write your feedback here...');
  String get tagCleanVehicle => _t('سيارة نظيفة', 'Clean vehicle');
  String get tagGreatRoute => _t('مسار ممتاز', 'Great route');
  String get tagFriendlyService => _t('خدمة ودية', 'Friendly service');
  String get tagSafeDriver => _t('قيادة آمنة', 'Safe driving');
  String get tagProfessional => _t('محترف', 'Professional');

  // ── Navigation ────────────────────────────────────────────────────────────
  String get home => _t('الرئيسية', 'Home');
  String get map => _t('الخريطة', 'Map');
  String get history => _t('السجل', 'History');
  String get settings => _t('الإعدادات', 'Settings');

  // ── Settings ──────────────────────────────────────────────────────────────
  String get language => _t('اللغة', 'Language');
  String get arabic => _t('العربية', 'Arabic');
  String get english => _t('الإنجليزية', 'English');
  String get darkMode => _t('الوضع الداكن', 'Dark Mode');
  String get notifications => _t('الإشعارات', 'Notifications');
  String get about => _t('حول التطبيق', 'About');
  String get version => _t('الإصدار', 'Version');
  String get termsAndConditions => _t('الشروط والأحكام', 'Terms & Conditions');
  String get privacyPolicy => _t('سياسة الخصوصية', 'Privacy Policy');

  // ── Social Auth ───────────────────────────────────────────────────────────
  String get continueText => _t('متابعة', 'Continue');
  String get signUp => _t('إنشاء حساب', 'Sign Up');
  String get logIn => _t('تسجيل الدخول', 'Log In');
  String get orContinueWith => _t('أو تابع عبر', 'OR CONTINUE WITH');
  String get orSignUpWith => _t('أو سجّل عبر', 'OR SIGN UP WITH');
  String get google => _t('جوجل', 'Google');
  String get apple => _t('أبل', 'Apple');

  // ── Forgot Password ───────────────────────────────────────────────────────
  String get forgetPasswordTitle => _t('نسيت كلمة المرور', 'Forget Password');
  String get resetPasswordTitle => _t('إعادة تعيين كلمة المرور', 'Reset Password');
  String get resetPasswordSubtitle => _t('أدخل بريدك الإلكتروني لإعادة تعيين كلمة المرور', 'Enter your email address to reset your password');
  String get emailAddress => _t('البريد الإلكتروني', 'Email Address');
  String get emailAddressHint => _t('name@example.com', 'name@example.com');
  String get sendLink => _t('إرسال الرابط', 'Send Link');
  String get rememberedPassword => _t('تذكرت كلمة المرور؟', 'Remembered your password?');

  // ── OTP Verification ─────────────────────────────────────────────────────
  String get verification => _t('التحقق', 'Verification');
  String get checkYourEmail => _t('تحقق من بريدك الإلكتروني', 'Check your email');
  String get otpSentMessage => _t('لقد أرسلنا رمز التحقق إلى بريدك الإلكتروني', 'We have sent a verification code to your email');
  String get verify => _t('تحقق', 'Verify');
  String get didntReceiveCode => _t('لم تستلم الرمز؟', "Didn't receive the code?");
  String get resendCode => _t('إعادة إرسال الرمز', 'Resend Code');

  // ── New Password ──────────────────────────────────────────────────────────
  String get createNewPassword => _t('إنشاء كلمة مرور جديدة', 'Create a new password');
  String get createNewPasswordSubtitle => _t('أنشئ كلمة مرور جديدة يمكنك تذكرها', 'Create a new password that you can remember');
  String get newPassword => _t('كلمة المرور الجديدة', 'New Password');
  String get repeatPassword => _t('كرر كلمة المرور الجديدة', 'Repeat new password');
  String get eightPlusChars => _t('+٨ أحرف', '8+ characters');
  String get oneSymbol => _t('رمز واحد', '1 symbol');
  String get havingTrouble => _t('هل تواجه مشكلة؟', 'Having trouble?');
  String get contactSupport => _t('تواصل مع الدعم', 'Contact Support');

  // ── Login screen ──────────────────────────────────────────────────────────
  String get phoneOrEmail => _t('رقم الهاتف أو البريد الإلكتروني', 'Phone number or Email');
  String get phoneOrEmailHint => _t('مثال: +966 5XX XXX XXXX أو email@darb.co', 'e.g. +1 (555) 000-0000 or email@darb.co');
  String get enterPassword => _t('أدخل كلمة المرور', 'Enter your password');

  // ── Validation ────────────────────────────────────────────────────────────
  String get fieldRequired => _t('هذا الحقل مطلوب', 'This field is required');
  String get invalidEmail => _t('البريد الإلكتروني غير صالح', 'Invalid email address');
  String get passwordTooShort => _t('كلمة المرور قصيرة جداً', 'Password is too short');
  String get passwordsDoNotMatch => _t('كلمتا المرور غير متطابقتين', 'Passwords do not match');
  String get invalidPhone => _t('رقم الهاتف غير صالح', 'Invalid phone number');
  String get enterValidOtp => _t('أدخل رمز التحقق كاملاً', 'Please enter the complete verification code');

  // ── Notifications ─────────────────────────────────────────────────────────
  String get markAllRead => _t('تحديد الكل كمقروء', 'Mark all as read');
  String get noNotificationsYet => _t('لا توجد إشعارات بعد', 'No notifications yet');

  // ── Chat ─────────────────────────────────────────────────────────────────
  String get typeMessage => _t('اكتب رسالة...', 'Type a message...');
  String get activeNow => _t('نشط الآن', 'Active now');
  String get send => _t('إرسال', 'Send');

  // ── Active Ride ───────────────────────────────────────────────────────────
  String get onTheWay => _t('في الطريق', 'On the way');
  String get arrivingIn => _t('الوصول خلال', 'Arriving in');
  String get message => _t('رسالة', 'Message');
  String get call => _t('اتصال', 'Call');
  String get chat => _t('محادثة', 'Chat');
  String get liveTracking => _t('تتبع مباشر', 'LIVE');
  String get endTrip => _t('إنهاء الرحلة', 'End Trip');
  String get payment => _t('الدفع', 'Payment');
  String get driver => _t('السائق', 'Driver');

  // ── Ride Confirmation ─────────────────────────────────────────────────────
  String get confirmRide => _t('تأكيد الرحلة', 'Confirm Ride');
  String get driverNotes => _t('ملاحظات للسائق', 'Driver Notes');
  String get driverNotesHint => _t("أضف تعليقاً للسائق (مثال: 'انتظرني عند الزاوية')", "Add a note for the driver (e.g., 'Wait at the corner')");
  String get passengers => _t('الركاب', 'Passengers');
  String get estimatedDistance => _t('المسافة التقديرية', 'Est. Distance');
  String get estimatedTime => _t('الوقت التقديري', 'Est. Time');
  String get km => _t('كم', 'km');
  String get min => _t('دقيقة', 'min');

  // ── Active Ride – Quick Messages ──────────────────────────────────────────
  String get quickMsgWhereAreYou => _t('أين أنت؟', 'Where are you?');
  String get quickMsgHowLong => _t('كم دقيقة تبقى؟', 'How much longer?');
  String get quickMsgImWaiting => _t('أنا في انتظارك', "I'm waiting");
  String get quickMsgYouAreLate => _t('أنت متأخر', "You're late");
  String get quickMsgAreYouNear => _t('هل أنت قريب؟', 'Are you near?');
  String get messageSentToDriver => _t('تم إرسال الرسالة للسائق', 'Message sent to driver');
  String get trackingYourRide => _t('تتبع رحلتك', 'Tracking your ride');
  String get driverIsOnTheWay => _t('السائق في الطريق إليك', 'Driver is on the way');

  // ── Trip Completed ────────────────────────────────────────────────────────
  String get tripCompleted => _t('اكتملت الرحلة', 'Trip Completed');
  String get finalFare => _t('الأجرة النهائية', 'Final Fare');
  String get viewReceipt => _t('عرض الإيصال', 'View Receipt');
  String get howWasYourRide => _t('كيف كانت رحلتك؟', 'How was your ride?');
  String get whatWentWell => _t('ما الذي سار بشكل جيد؟', 'What went well?');

  // ── Profile extras ────────────────────────────────────────────────────────
  String get totalSpending => _t('إجمالي الإنفاق', 'Total Spending');
  String get inviteFriends => _t('دعوة الأصدقاء', 'Invite Friends');
  String get support => _t('الدعم', 'Support');
  String get accountSettings => _t('إعدادات الحساب', 'Account Settings');
  String get changePassword => _t('تغيير كلمة المرور', 'Change Password');
  String get paymentMethods => _t('طرق الدفع', 'Payment Methods');
  String get tapToChangePhoto => _t('اضغط للتغيير', 'Tap icon to change photo');
  String get emailVerificationSent => _t('تم إرسال رابط التحقق إلى بريدك الجديد', 'Verification link sent to your new email');
  String get passwordUpdated => _t('تم تغيير كلمة المرور بنجاح', 'Password changed successfully');
  String get emailChangeNote => _t('سيتم إرسال رابط تأكيد إلى بريدك الجديد', 'A confirmation link will be sent to your new email');

  // ── Location Picker ───────────────────────────────────────────────────────
  String get selectPickup => _t('اختر موقع الانطلاق', 'Select Pickup');
  String get selectDestination => _t('اختر الوجهة', 'Select Destination');
  String get confirmLocation => _t('تأكيد الموقع', 'Confirm Location');
  String get searchPlacesHint => _t('ابحث عن مكان...', 'Search for a place...');
  String get moveMapToSelect => _t('حرك الخريطة لتحديد موقعك', 'Move map to select location');
  String get myLocation => _t('موقعي', 'My Location');
  String get gettingLocation => _t('جارٍ تحديد موقعك...', 'Getting your location...');
  String get locationPermissionTitle => _t('إذن الموقع مطلوب', 'Location Permission Needed');
  String get locationPermissionMsg => _t('يحتاج التطبيق إلى الوصول لموقعك لإيجاد رحلات قريبة منك.', 'This app needs your location to find rides near you.');
  String get locationServiceDisabled => _t('خدمة الموقع معطلة', 'Location service is disabled');
  String get enableLocation => _t('تفعيل الموقع', 'Enable Location');
  String get openSettings => _t('فتح الإعدادات', 'Open Settings');
  String get whereToGo => _t('إلى أين؟', 'Where to go?');
  String get currentLocation => _t('موقعي الحالي', 'Current Location');

  // ── Home Quick Actions ────────────────────────────────────────────────────
  String get fastAndReliable => _t('سريع وموثوق', 'Fast & Reliable');
  String get sendAndReceive => _t('أرسل واستقبل', 'Send & Receive');
  String get bookAhead => _t('احجز مسبقاً', 'Book Ahead');
  String get enterDestinationFirst => _t('الرجاء إدخال الوجهة أولاً', 'Please enter a destination first');
  String get comingSoon => _t('قريباً', 'Coming Soon');

  // ── Splash ────────────────────────────────────────────────────────────────
  String get tagline => _t('رحلتك، بيدك', 'Your ride, your way');
  String get splashTagline => _t('رحلات موثوقة لكل وجهة', 'Reliable journeys for every destination');
  String get splashPreparingRide => _t('جاري تجهيز رحلتك', 'PREPARING YOUR RIDE');

  // ── Settings ──────────────────────────────────────────────────────────────
  String get changeLanguage => _t('تغيير اللغة', 'Change Language');
  String get switchToEnglish => _t('التبديل إلى الإنجليزية', 'Switch to English');
  String get switchToArabic => _t('التبديل إلى العربية', 'Switch to Arabic');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['ar', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      AppLocalizations(locale);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
