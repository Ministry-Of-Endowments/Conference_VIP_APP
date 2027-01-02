// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'المؤتمر الدولي';

  @override
  String get langToggle => 'English';

  @override
  String get langName => 'العربية';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navProgram => 'البرنامج';

  @override
  String get navLibrary => 'المكتبة';

  @override
  String get navAccount => 'حسابي';

  @override
  String get homeWelcome => 'أهلًا بكم في القاهرة · اليوم الأول';

  @override
  String get homeWelcomeSoon => 'نلتقي قريبًا في القاهرة';

  @override
  String get homeWelcomeDay2 => 'أهلًا بكم في القاهرة · اليوم الثاني';

  @override
  String get homeWelcomeAfter => 'شكرًا لمشاركتكم';

  @override
  String homeCountDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يوم',
      many: 'يومًا',
      few: 'أيام',
    );
    return '$_temp0';
  }

  @override
  String homeCountHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ساعة',
      few: 'ساعات',
    );
    return '$_temp0';
  }

  @override
  String homeCountMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'دقيقة',
      few: 'دقائق',
    );
    return '$_temp0';
  }

  @override
  String homeCountSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ثانية',
      few: 'ثوانٍ',
    );
    return '$_temp0';
  }

  @override
  String get homeStarted => 'تفضلوا';

  @override
  String get homeNow => 'الآن';

  @override
  String get homeConferenceOver => 'اختُتم المؤتمر';

  @override
  String get homeOverTitle => 'إلى لقاء قريب';

  @override
  String get homeRailClosing => 'الختام';

  @override
  String get homeGuestOfHonour => 'ضيف شرف · VIP';

  @override
  String get homeConferenceGuest => 'ضيف المؤتمر';

  @override
  String get homeYourDay => 'يومكم';

  @override
  String get homeAtYourService => 'في خدمتكم';

  @override
  String get homeManuscriptTitle =>
      'الجامع بين العلم والعمل النافع في صناعة الحيل';

  @override
  String get homeNextEvent => 'الفعالية التالية';

  @override
  String get homeEntryTicket => 'تذكرة الدخول';

  @override
  String get homeRailOpening => 'الافتتاح';

  @override
  String get homeRailYourTalk => 'كلمتكم';

  @override
  String get homeRailBookFair => 'معرض الكتاب';

  @override
  String get homeMyCar => 'سيارتي';

  @override
  String get homeRequestCar => 'طلب سيارة';

  @override
  String get homeMyTrip => 'رحلتي';

  @override
  String get homeFair => 'المعرض';

  @override
  String get homeStay => 'الإقامة';

  @override
  String get homeManuscriptEyebrow => 'من مخطوطات المخترعين';

  @override
  String get homeManuscriptAuthor => 'الجزري · ١٢٠٦م';

  @override
  String get ticketTitle => 'تذكرة الدخول';

  @override
  String get ticketAdding => 'جارٍ الإضافة…';

  @override
  String get ticketAddToWallet => 'إضافة إلى المحفظة';

  @override
  String get ticketOffline => 'التذكرة متاحة بدون إنترنت';

  @override
  String ticketShowAtGate(String invitation) {
    return 'اعرض الرمز عند البوابة · رقم الدعوة $invitation';
  }

  @override
  String get ticketHall => 'القاعة';

  @override
  String get ticketRow => 'الصف';

  @override
  String get ticketSeat => 'المقعد';

  @override
  String get ticketSeatNone => 'لم يُحدَّد مقعدكم بعد';

  @override
  String get ticketSeatFailed =>
      'تعذّر تحميل المقعد. اضغطوا للمحاولة مرة أخرى.';

  @override
  String get ticketOtherSeats => 'مقاعدكم الأخرى';

  @override
  String get ticketOrganizedBy => 'بتنظيم وزارة الأوقاف';

  @override
  String get ticketCouncil => 'المجلس الأعلى للشئون الإسلامية';

  @override
  String get ticketAdded => 'تمت الإضافة إلى المحفظة';

  @override
  String get idShort => 'هويتي';

  @override
  String get idOpen => 'عرض بطاقتي ورمز QR';

  @override
  String get idOrganization => 'الجهة';

  @override
  String get idNumber => 'رقم الضيف';

  @override
  String get idShowCode => 'اضغطوا على البطاقة لتكبير الرمز';

  @override
  String get idShowFace => 'اضغطوا على البطاقة لعرض بياناتكم';

  @override
  String get profileEyebrow => 'الملف الشخصي';

  @override
  String get profileTitle => 'بياناتي';

  @override
  String get profileContactInfo => 'بيانات التواصل';

  @override
  String get profileEdit => 'تعديل';

  @override
  String get profileStayPrefs => 'تفضيلات الإقامة';

  @override
  String get profilePrefMeal => 'حلال · نباتي';

  @override
  String get profilePrefHighFloor => 'طابق مرتفع';

  @override
  String get profilePrefCompanion => 'مرافق واحد';

  @override
  String get profileRequestEdit => 'طلب تعديل البيانات';

  @override
  String get profileCardEyebrow => 'بطاقة ضيف المؤتمر';

  @override
  String get profileShownAtGates => 'تُعرض عند البوابات';

  @override
  String get profilePhone => 'الهاتف';

  @override
  String get profileEmail => 'البريد الإلكتروني';

  @override
  String get profileCountry => 'الدولة';

  @override
  String get accountTitle => 'حسابي';

  @override
  String get accountMenuProfile => 'بياناتي الشخصية';

  @override
  String get accountMenuCertificate => 'إفادة المشاركة';

  @override
  String get accountMenuNotifications => 'الإشعارات';

  @override
  String get accountMenuContact => 'تواصل معنا';

  @override
  String get accountSignOut => 'تسجيل الخروج';

  @override
  String accountStatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يوم',
    );
    return '$_temp0';
  }

  @override
  String accountStatEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'فعاليات',
    );
    return '$_temp0';
  }

  @override
  String accountStatSpeeches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'كلمة',
    );
    return '$_temp0';
  }

  @override
  String get stayEyebrow => 'إقامتكم';

  @override
  String get stayNotSet => 'لم يُحدَّد بعد';

  @override
  String get stayNoneTitle => 'لم يُخصَّص فندق لكم بعد';

  @override
  String get stayNoneText => 'سيظهر هنا فور تخصيصه، ونخبركم بإشعار.';

  @override
  String get stayLoadFailed => 'تعذّر تحميل بيانات الإقامة.';

  @override
  String get stayRoomLater => 'سيُحدَّد رقم الغرفة لاحقًا';

  @override
  String get stayAwaiting => 'بانتظار الوصول';

  @override
  String get stayInHotel => 'متواجد بالفندق';

  @override
  String get stayLeft => 'غادر الفندق';

  @override
  String stayArrivedAt(String when) {
    return 'سُجّل وصولكم: $when';
  }

  @override
  String stayLeftAt(String when) {
    return 'سُجّلت مغادرتكم: $when';
  }

  @override
  String get stayCallHotel => 'اتصال بالفندق';

  @override
  String get staySupervisor => 'مسؤول إقامتكم';

  @override
  String get stayHotelServices => 'خدمات الفندق';

  @override
  String get stayCar => 'السيارة';

  @override
  String get stayMapButton => 'الموقع على الخريطة';

  @override
  String get stayYourRoom => 'غرفتكم';

  @override
  String get stayCheckInLabel => 'الوصول';

  @override
  String get stayCheckOutLabel => 'المغادرة';

  @override
  String get stayNights => 'الليالي';

  @override
  String get tripEyebrow => 'السفر والوصول';

  @override
  String get tripTitle => 'رحلتي';

  @override
  String get tripOnArrival => 'عند الوصول';

  @override
  String get tripArrivalFlight => 'رحلة الوصول';

  @override
  String get tripReturnFlight => 'رحلة العودة';

  @override
  String get tripPnr => 'رقم الحجز';

  @override
  String get tripTerminal => 'صالة القاهرة';

  @override
  String get tripStops => 'التوقفات';

  @override
  String get tripDirect => 'مباشرة';

  @override
  String get tripLocalTimes => 'المواعيد بالتوقيت المحلي لكل مطار';

  @override
  String get tripLegs => 'مراحل الرحلة';

  @override
  String get tripReception => 'في استقبالكم';

  @override
  String get tripOfficerResident => 'مسؤول المطار';

  @override
  String get tripOfficerLeader => 'القيادة المرافقة';

  @override
  String get tripTicket => 'تذكرة السفر';

  @override
  String get tripTicketFailed => 'تعذّر فتح التذكرة. حاولوا مرة أخرى.';

  @override
  String get tripNotSet => 'لم تُحدَّد بعد';

  @override
  String get tripNoneTitle => 'لم تُسجَّل رحلتكم بعد';

  @override
  String get tripNoneText => 'ستظهر هنا فور تسجيلها، ونخبركم بإشعار.';

  @override
  String get tripWayNoneTitle => 'لا توجد بيانات حاليًا';

  @override
  String get tripWayNoneText => 'ستظهر بيانات الرحلة هنا عند تسجيلها.';

  @override
  String get tripLoadFailed => 'تعذّر تحميل بيانات الرحلة.';

  @override
  String get tripStepReception => 'الاستقبال في المطار';

  @override
  String get tripStepReceptionSub => 'مندوب المؤتمر بانتظاركم';

  @override
  String get teamReceptionNotSet => 'لم يُعيَّن بعد';

  @override
  String get tripDeparture => 'الإقلاع';

  @override
  String get tripArrival => 'الوصول';

  @override
  String get tripDate => 'التاريخ';

  @override
  String get tripStepVip => 'استقبال كبار الزوار';

  @override
  String get tripStepCar => 'السيارة إلى الفندق';

  @override
  String tripStepCarSub(String plate, String driver) {
    return '$plate · السائق $driver';
  }

  @override
  String get tripStepCheckIn => 'تسجيل الدخول';

  @override
  String get compTitle => 'المرافقون';

  @override
  String get compSameFlight => 'على رحلتكم نفسها';

  @override
  String compOtherFlight(String flight) {
    return 'رحلة أخرى · $flight';
  }

  @override
  String get compAway => 'لا سفر في هذا الاتجاه';

  @override
  String get compFlightNotSet => 'لم تُسجَّل الرحلة بعد';

  @override
  String get compStay => 'الإقامة';

  @override
  String get compStayNotSet => 'لم تُحدَّد الإقامة بعد';

  @override
  String get compVisa => 'التأشيرة';

  @override
  String get compVisaNotSet => 'لم تُسجَّل بعد. تُسجَّل عند الوصول إلى المطار.';

  @override
  String get compVisaIssued => 'تم الإصدار';

  @override
  String get compVisaNotRequired => 'لا تحتاجون إلى تأشيرة';

  @override
  String get compVisaStuck => 'لم تكتمل. يُرجى مراجعة مسؤول الاستقبال.';

  @override
  String get compVisaOnArrival => 'تأشيرة عند الوصول';

  @override
  String get compVisaPrior => 'تأشيرة مسبقة';

  @override
  String compRoom(String room) {
    return 'غرفة $room';
  }

  @override
  String get compPlace => 'مكان الإقامة الفعلي';

  @override
  String get compReception => 'في الاستقبال بالمطار';

  @override
  String get compArrivalTicket => 'تذكرة الوصول';

  @override
  String get compReturnTicket => 'تذكرة العودة';

  @override
  String get compLoadFailed => 'تعذّر تحميل بيانات المرافق.';

  @override
  String get compGone => 'بيانات هذا المرافق لم تعد متاحة.';

  @override
  String get compMineTitle => 'رحلتي';

  @override
  String compMineHost(String name) {
    return 'برفقة $name';
  }

  @override
  String get compMineReception => 'في استقبالكم بالمطار';

  @override
  String get compMineLoadFailed => 'تعذّر تحميل بياناتكم.';

  @override
  String get compMineGone =>
      'بياناتكم غير متاحة الآن. يُرجى التواصل مع اللجنة المنظمة.';

  @override
  String get compNotifEmptyText => 'ستظهر هنا مستجدات رحلتكم وإقامتكم.';

  @override
  String get compStatusAwaiting => 'بانتظار الوصول';

  @override
  String get compStatusAirport => 'في المطار';

  @override
  String get compStatusCheckedOut => 'تمت مغادرة الفندق';

  @override
  String get compStatusLeft => 'تمت المغادرة من مصر';

  @override
  String get loginErrUsername => 'أدخلوا اسم المستخدم أو البريد الإلكتروني.';

  @override
  String get loginErrPassword => 'أدخلوا كلمة المرور.';

  @override
  String get loginErrUnexpected => 'تعذّر إتمام الدخول. حاولوا مرة أخرى.';

  @override
  String get loginTitle => 'الدخول بالدعوة الشخصية';

  @override
  String get loginUsernameLabel => 'اسم المستخدم أو البريد الإلكتروني';

  @override
  String get loginUsernameHint => 'كما ورد في رسالة الدعوة';

  @override
  String get loginPasswordLabel => 'كلمة المرور';

  @override
  String get loginChecking => 'جارٍ التحقق…';

  @override
  String get loginButton => 'الدخول';

  @override
  String get loginNoCredentials => 'لم تصلك بيانات الدخول؟';

  @override
  String get loginContactUs => 'تواصل معنا';

  @override
  String get brandConference => 'المؤتمر الدولي السابع والثلاثون';

  @override
  String get brandCouncil => 'للمجلس الأعلى للشؤون الإسلامية';

  @override
  String get brandTitle => 'المخترعون في الإسلام';

  @override
  String get brandTagline => 'عبقريات الماضي وصُنّاع المستقبل';

  @override
  String get brandDate => '٢٦ – ٢٧ يناير ٢٠٢٧ · القاهرة';

  @override
  String get serverTitle => 'عنوان الخادم';

  @override
  String get serverHint =>
      'مثال: http://192.168.1.20:5088 — اتركوه فارغًا للعودة إلى الافتراضي.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String serverSaved(String url) {
    return 'الخادم: $url';
  }

  @override
  String get serverInvalid => 'العنوان غير صالح. ابدؤوا بـ http:// أو https://';

  @override
  String get programAm => 'ص';

  @override
  String get programPm => 'م';

  @override
  String get programOpeningSession => 'الجلسة الافتتاحية';

  @override
  String get programMainHall => 'القاعة الرئيسية';

  @override
  String get programScientificSession1 => 'الجلسة العلمية الأولى';

  @override
  String get programLunchBreak => 'استراحة الغداء';

  @override
  String get programNileHall => 'قاعة النيل';

  @override
  String get programWorkshopDevices => 'ورشة عمل: الحيل والآلات';

  @override
  String get programHallB => 'القاعة ب';

  @override
  String get programBookFairVisit => 'زيارة معرض الكتاب';

  @override
  String get programEgyptExhibitionCenter => 'مركز مصر للمعارض';

  @override
  String get programScientificSession3 => 'الجلسة العلمية الثالثة';

  @override
  String get programScientificSession4 => 'الجلسة العلمية الرابعة';

  @override
  String get programClosingSession => 'الجلسة الختامية والتوصيات';

  @override
  String get programHonoringCeremony => 'حفل التكريم';

  @override
  String get programNow => 'يجري الآن';

  @override
  String get programYourTalk => 'كلمتكم';

  @override
  String get sessionTitle => 'تفاصيل الجلسة';

  @override
  String get sessionSpeakers => 'المتحدثون';

  @override
  String sessionSpeakerCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n متحدثًا',
      few: '$n متحدثين',
      two: 'متحدثان',
      one: 'متحدث واحد',
    );
    return '$_temp0';
  }

  @override
  String get sessionEntryTicket => 'تذكرة الدخول';

  @override
  String get sessionCarAfter => 'سيارة بعد الجلسة';

  @override
  String get sessionScientific => 'جلسة علمية';

  @override
  String get sessionDate => 'الثلاثاء ٢٦ يناير';

  @override
  String get sessionEndTime => '— ١٢:٣٠ ص';

  @override
  String get sessionChairLine => 'رئيس الجلسة: د. رامي الحسيني';

  @override
  String get sessionTalkLine => '١١:٢٠ ص · ١٠ دقائق · المنصة الرئيسية';

  @override
  String get sessionCountdown => '٢ س';

  @override
  String get sessionYourOrder => 'ترتيبكم بين المتحدثين';

  @override
  String get sessionFirst => 'الأول';

  @override
  String get sessionYouThird => 'أنتم · الثالث';

  @override
  String get sessionYou => 'أنتم';

  @override
  String get sessionSpeaker1Initial => 'ر';

  @override
  String get sessionSpeaker1Name => 'أ.د. رامي الحسيني';

  @override
  String get sessionSpeaker1Sub => 'رئيس الجلسة';

  @override
  String get sessionSpeaker2Initial => 'ع';

  @override
  String get sessionSpeaker2Name => 'د. عمر الشافعي';

  @override
  String get sessionSpeaker2Sub => 'بحث: فقه الأولويات في العصر الرقمي';

  @override
  String get sessionYourTalkSub => 'كلمة · ١٠ دقائق';

  @override
  String get sessionSpeaker4Initial => 'س';

  @override
  String get sessionSpeaker4Name => 'أ.د. سامي النجار';

  @override
  String get sessionSpeaker4Sub => 'بحث: مقاصد الشريعة والتنمية';

  @override
  String get libraryEyebrow => 'أبحاث المؤتمر';

  @override
  String get libraryTitle => 'المكتبة';

  @override
  String get libraryFeaturedTitle => 'كتاب أبحاث المؤتمر';

  @override
  String get libraryOnShelf => 'على الرف';

  @override
  String get libraryViewAll => 'عرض الكل';

  @override
  String get libraryNoResults => 'لا توجد نتائج';

  @override
  String get libraryFromConference => 'من المؤتمر';

  @override
  String get libraryTileRecs => 'توصيات المؤتمر';

  @override
  String get libraryTileCertificate => 'إفادتي';

  @override
  String get libraryTileHonorees => 'المكرَّمون';

  @override
  String get librarySearchHint => 'ابحث بالعنوان أو اسم الباحث';

  @override
  String libraryPapers(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n بحث مقبول',
      many: '$n بحثًا مقبولًا',
      few: '$n أبحاث مقبولة',
      two: 'بحثان مقبولان',
      one: 'بحث واحد مقبول',
    );
    return '$_temp0';
  }

  @override
  String get libraryReadNow => 'تصفحوا الأبحاث';

  @override
  String get libraryEmpty => 'لم تُنشر أبحاث بعد';

  @override
  String get libraryEmptyText => 'ستظهر الأبحاث المقبولة هنا.';

  @override
  String get libraryLoadFailed => 'تعذّر تحميل الأبحاث.';

  @override
  String get libraryNoFile => 'ملف هذا البحث غير متاح بعد.';

  @override
  String get libraryOpenFailed => 'تعذّر فتح البحث. حاولوا مرة أخرى.';

  @override
  String get libraryCoverLabel => 'أبحاث المؤتمر';

  @override
  String get readerDownloaded => 'تم تحميل البحث إلى الملفات';

  @override
  String get readerDownloading => 'جارٍ التحميل…';

  @override
  String get readerDownload => 'تحميل البحث (PDF)';

  @override
  String readerPageOf(String page, String total) {
    return 'صفحة $page من $total';
  }

  @override
  String get readerPaper1Title => 'فقه الأولويات في الخطاب المعاصر';

  @override
  String get readerPaper1Byline => 'د. سلمى الراشد · كلية الدراسات الإسلامية';

  @override
  String get readerPaper1Para1 =>
      'يتناول هذا البحث منهج ترتيب الأولويات في الخطاب الديني المعاصر، ويبيّن أثره في تقديم ما حقّه التقديم وتأخير ما حقّه التأخير، بما يحقق مقاصد الشريعة في حفظ الدين والنفس والعقل والنسل والمال.';

  @override
  String get readerPaper1Para2 =>
      'ويعرض الباحث نماذج تطبيقية من قضايا الأسرة والتعليم والعمل العام، مبيّنًا كيف يسهم فقه الموازنات في معالجة النوازل، وكيف يُبنى الخطاب على التيسير والوضوح دون إخلال بالثوابت.';

  @override
  String get readerPaper1Para3 =>
      'وتخلص الدراسة إلى أن تجديد الخطاب يبدأ من فهم الواقع فهمًا دقيقًا، ثم تنزيل الأحكام عليه تنزيلًا رشيدًا يراعي المآلات والأعراف واختلاف الأحوال.';

  @override
  String get readerPaper2Title => 'الاجتهاد المقاصدي وقضايا العصر';

  @override
  String get readerPaper2Byline => 'د. عمر الحسيني · مركز البحوث الشرعية';

  @override
  String get readerPaper2Para1 =>
      'تسعى هذه الورقة إلى بيان مكانة المقاصد في عملية الاجتهاد، وإبراز الضوابط التي تحفظ للنظر المقاصدي انضباطه، فلا يتحول إلى ذريعة لتعطيل النصوص أو تجاوزها.';

  @override
  String get readerPaper2Para2 =>
      'وتقف الورقة عند قضايا مستجدة في المعاملات المالية والتقنيات الحديثة، وتقترح إطارًا منهجيًا يجمع بين النص والمصلحة والواقع، ويستأنس بتجارب المجامع الفقهية.';

  @override
  String get readerPaper2Para3 =>
      'وتوصي بإنشاء وحدات بحثية مشتركة تُعنى بالدراسات البينية، وتربط بين المتخصصين في العلوم الشرعية والعلوم الإنسانية والتطبيقية.';

  @override
  String get readerPaper3Title => 'العلماء المسلمون وصناعة الآلة';

  @override
  String get readerPaper3Byline => 'د. ياسر النجار · قسم تاريخ العلوم';

  @override
  String get readerPaper3Para1 =>
      'يستعرض البحث إسهامات العلماء المسلمين في علم الحيل النافعة، ومنهم بديع الزمان الجزري الذي جمع بين العلم والعمل، فوصف آلاته وصفًا دقيقًا يمكّن من صنعها وإعادة بنائها.';

  @override
  String get readerPaper3Para2 =>
      'ويحلّل الباحث منهج التأليف في كتب الآلات، وكيف اعتمد على الرسم والتجربة والقياس، مما يكشف عن روح علمية مبكرة سبقت كثيرًا من النهضات اللاحقة.';

  @override
  String get readerPaper3Para3 =>
      'ويختم بالدعوة إلى إحياء هذا التراث في المناهج التعليمية، وربطه بمجالات الهندسة الحديثة والابتكار.';

  @override
  String get readerPaper4Title => 'الوسطية منهجًا للتعايش';

  @override
  String get readerPaper4Byline => 'د. هالة عبد الرحمن · كلية أصول الدين';

  @override
  String get readerPaper4Para1 =>
      'تبحث هذه الدراسة في مفهوم الوسطية بوصفه منهجًا جامعًا للفكر والسلوك، وتؤصّل له من نصوص الكتاب والسنة وأقوال الأئمة، وتبيّن أثره في بناء مجتمعات متماسكة.';

  @override
  String get readerPaper4Para2 =>
      'وتعالج الدراسة مظاهر الغلو والتفريط، وتقترح وسائل عملية لنشر ثقافة الحوار واحترام التنوع، عبر المؤسسات الدينية والتعليمية والإعلامية.';

  @override
  String get readerPaper4Para3 =>
      'وتنتهي إلى أن الوسطية ليست موقفًا توفيقيًا بين طرفين، بل هي العدل والخيرية التي وصف الله بها هذه الأمة.';

  @override
  String get recsFilterAll => 'الكل';

  @override
  String get recsFilterScientific => 'علمية';

  @override
  String get recsFilterCultural => 'ثقافية';

  @override
  String get recsFilterInstitutional => 'مؤسسية';

  @override
  String get recsItem1 =>
      'إنشاء قاعدة بيانات رقمية موحّدة لمخطوطات العلوم والآلات في الحضارة الإسلامية.';

  @override
  String get recsItem2 =>
      'إدراج سِيَر المخترعين المسلمين في المناهج الدراسية وربطها بالابتكار المعاصر.';

  @override
  String get recsItem3 =>
      'دعم إعادة بناء الآلات التاريخية ونماذجها العاملة في الجامعات ومراكز البحث.';

  @override
  String get recsItem4 =>
      'تأسيس جائزة سنوية باسم المؤتمر للمبتكرين الشباب في العالم الإسلامي.';

  @override
  String get recsSaved => 'تم حفظ وثيقة التوصيات';

  @override
  String get recsEyebrow => 'الجلسة الختامية · ٢٧ يناير';

  @override
  String get recsTitle => 'توصيات المؤتمر';

  @override
  String get recsDownload => 'تحميل الوثيقة PDF';

  @override
  String get recsShare => 'مشاركة';

  @override
  String get recsLinkCopied => 'تم نسخ رابط التوصيات';

  @override
  String get recsIssuedBy => 'توصية صدرت عن';

  @override
  String get recsConferenceName => 'المؤتمر الدولي السابع والثلاثين';

  @override
  String get recsConferenceTheme => '«المخترعون في الإسلام»';

  @override
  String recsItemCopied(String number) {
    return 'تم نسخ نص التوصية $number';
  }

  @override
  String get certEyebrow => 'وثيقة رسمية';

  @override
  String get certTitle => 'إفادة المشاركة';

  @override
  String get certDownload => 'فتح الإفادة (PDF)';

  @override
  String get certCouncil => 'المجلس الأعلى للشؤون الإسلامية';

  @override
  String get certHeading => 'إفادة مشاركة';

  @override
  String get certCertifies => 'صادرة باسم';

  @override
  String get certFor => 'عن البحث المقبول في المؤتمر الدولي السابع والثلاثين';

  @override
  String get certNone => 'لم تصدر إفادة بعد';

  @override
  String get certNoneText => 'تصدر الإفادات للباحثين المقبولة أبحاثهم.';

  @override
  String get certLoadFailed => 'تعذّر تحميل الإفادة.';

  @override
  String get certOpenFailed => 'تعذّر فتح الإفادة. حاولوا مرة أخرى.';

  @override
  String get teamEyebrow => 'على مدار الساعة';

  @override
  String get teamTitle => 'فريق خدمتكم';

  @override
  String teamCalling(String who) {
    return 'جارٍ الاتصال بـ$who';
  }

  @override
  String teamChatOpened(String who) {
    return 'تم فتح المحادثة مع $who';
  }

  @override
  String get teamWhoCoordinator => 'منسقكم';

  @override
  String get teamWhoDriver => 'السائق';

  @override
  String get teamWhoReception => 'الاستقبال';

  @override
  String get teamWhoOps => 'غرفة العمليات';

  @override
  String get teamOthers => 'باقي الفريق';

  @override
  String get teamDriverInitial => 'م';

  @override
  String get teamOpsInitial => 'ع';

  @override
  String teamDriverSub(String plate) {
    return 'السائق · سيارة $plate';
  }

  @override
  String get teamOpsName => 'غرفة العمليات';

  @override
  String get teamOpsSub => 'لكل الطلبات والاستفسارات';

  @override
  String get teamDriverLabel => 'السائق';

  @override
  String get teamReceptionLabel => 'الاستقبال';

  @override
  String get teamOpsLabel => 'العمليات';

  @override
  String get teamCoordinatorRole => 'منسقكم الشخصي';

  @override
  String get teamAvailableNow => 'متاح الآن';

  @override
  String get teamDirectContact => 'تواصل مباشر مع منسقكم';

  @override
  String get teamRepliesInMinutes => 'يرد خلال دقائق';

  @override
  String get chatEyebrow => 'التواصل';

  @override
  String get chatTitle => 'الدردشة';

  @override
  String get chatGeneralChip => 'عامة';

  @override
  String get chatOpsChip => 'مباشر';

  @override
  String get chatOpsPreview => 'للطلبات العاجلة والاستفسارات على مدار الساعة';

  @override
  String get chatCoordinatorChip => 'منسقكم';

  @override
  String get chatNote =>
      'الدردشة العامة تجمع ضيوف المؤتمر واللجنة المنظمة. تُراجع الرسائل من فريق المؤتمر، ويمكنكم كتم الإشعارات من الإعدادات.';

  @override
  String get opsTitle => 'غرفة العمليات';

  @override
  String get opsSubtitle => 'متاحة على مدار الساعة · يرد عادة خلال دقائق';

  @override
  String get opsReply1 => 'تم استلام رسالتكم، ويتابعها أحد أعضاء الفريق الآن.';

  @override
  String get opsReply2 =>
      'تم رفع الطلب إلى الجهة المختصة، وسنوافيكم بالتحديث خلال دقائق.';

  @override
  String get opsReply3 => 'شكرًا لكم. تمت إضافة الملاحظة إلى طلبكم.';

  @override
  String get opsGeneralTitle => 'الدردشة العامة للمؤتمر';

  @override
  String get opsGeneralSubtitle => 'ضيوف المؤتمر واللجنة المنظمة';

  @override
  String get opsCommittee => 'اللجنة المنظمة';

  @override
  String get opsGeneralReply1 =>
      'شكرًا لمشاركتكم، تمت مراجعة الرسالة من فريق المؤتمر.';

  @override
  String get opsGeneralReply2 =>
      'أهلًا بكم. سيُعلن عن أي تحديث في البرنامج هنا.';

  @override
  String get opsCoordinatorSubtitle => 'منسقكم الشخصي · متصل الآن';

  @override
  String get opsCoordinatorReply1 => 'حاضر، سأتابع ذلك فورًا وأوافيكم.';

  @override
  String get opsCoordinatorReply2 => 'أنا في الطريق إليكم، دقائق وأكون عندكم.';

  @override
  String get opsTypeStay => 'استفسار عن الإقامة';

  @override
  String get opsTypeTransport => 'استفسار عن النقل';

  @override
  String get opsTypeProgram => 'استفسار عن البرنامج';

  @override
  String get opsTypeSpecial => 'طلب خاص';

  @override
  String get opsQuickUrgent => 'طلب عاجل';

  @override
  String get opsQuickCar => 'مشكلة في السيارة';

  @override
  String get opsSeedOps1 =>
      'السلام عليكم، هل يمكن تمديد الإقامة ليلة إضافية بعد المؤتمر؟';

  @override
  String get opsSeedOps2 =>
      'وعليكم السلام معالي الضيف. تم رفع طلبكم إلى إدارة الفندق، وسنوافيكم بالرد خلال ساعة.';

  @override
  String get opsSeedOpsStatus => 'حالة الطلب: قيد المتابعة · رقم ٢٠٤';

  @override
  String opsSeedOps3(String room) {
    return 'تمت الموافقة على التمديد حتى ٢٩ يناير، $room كما هو.';
  }

  @override
  String get opsSeedGeneral1 => 'مرحبًا بضيوف المؤتمر الدولي السابع والثلاثين.';

  @override
  String get opsSeedGeneral2 =>
      'تبدأ الجلسة الافتتاحية ١٠:٠٠ ص بالقاعة الرئيسية';

  @override
  String get opsSeedCoordinator1 => 'متى تصل السيارة؟';

  @override
  String get opsSeedCoordinator2 => 'السيارة في انتظاركم عند البوابة ٢';

  @override
  String get opsTyping => 'يكتب الآن…';

  @override
  String get opsInquiryType => 'نوع الاستفسار';

  @override
  String get opsAttachUnavailable => 'إرفاق الملفات غير متاح في العرض التجريبي';

  @override
  String get opsComposerHint => 'اكتب رسالة…';

  @override
  String get contactEyebrow => 'نحن هنا لخدمتكم';

  @override
  String get contactTitle => 'تواصل معنا';

  @override
  String get contactHotlineTitle => 'الخط الساخن لكبار الزوار';

  @override
  String get contactHotlineHours => 'متاح ٢٤ ساعة طوال أيام المؤتمر';

  @override
  String get contactCallingHotline => 'جارٍ الاتصال بالخط الساخن ١٦٠٠٠';

  @override
  String get contactChannelsHeading => 'أو اختاروا القناة';

  @override
  String get contactOpsTitle => 'استفسار لغرفة العمليات';

  @override
  String get contactOpsSub => 'يُرد خلال ١٠ دقائق';

  @override
  String get contactCoordinatorTitle => 'منسقكم الشخصي';

  @override
  String get contactEmailTitle => 'البريد الإلكتروني';

  @override
  String get contactEmailCopied => 'تم نسخ البريد الإلكتروني';

  @override
  String get contactFaqTitle => 'أسئلة شائعة';

  @override
  String get contactFaq1Q => 'كيف أطلب سيارة لوجهة خاصة؟';

  @override
  String get contactFaq1A =>
      'من الشاشة الرئيسية اختاروا «طلب سيارة»، وحددوا الوجهة والموعد، وتتولى غرفة العمليات تخصيص أقرب سيارة.';

  @override
  String get contactFaq2Q => 'أين أجد مكان مقعدي؟';

  @override
  String get contactFaq2A =>
      'تظهر القاعة والصف ورقم المقعد في تذكرة الدخول وفي خريطة المقر، بعد تحديد مقعدكم.';

  @override
  String get contactFaq3Q => 'متى تصدر إفادة المشاركة؟';

  @override
  String get contactFaq3A =>
      'تصدر للباحثين المقبولة أبحاثهم، ويمكن فتحها بعد صدورها من قسم «إفادة المشاركة».';

  @override
  String get honoreesEyebrow => 'حفل التكريم · الجلسة الختامية';

  @override
  String get honoreesTitle => 'الشخصيات المكرمة';

  @override
  String get honoreesListHeading => 'المكرَّمون';

  @override
  String honoreesCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText شخصية',
    );
    return '$_temp0';
  }

  @override
  String get honoreesAwardCreativity => 'جائزة الإبداع';

  @override
  String get honoreesAwardLeadership => 'الريادة العلمية';

  @override
  String get honoreesAwardHeritage => 'خدمة التراث';

  @override
  String get honoreesSpecialChip => 'تكريم خاص';

  @override
  String get honoreesSpecialLetter => 'أ';

  @override
  String get honoreesSpecialName => 'أ.د. أحمد الفاروقي';

  @override
  String get honoreesSpecialOrg => 'رئيس جمعية تاريخ العلوم · مصر';

  @override
  String get honoreesSpecialCitation =>
      'تقديرًا لإسهامه في إحياء تراث المخترعين المسلمين';

  @override
  String honoreesCitation(String award) {
    return 'تقديرًا لعطائه في مجال $award';
  }

  @override
  String get honoree1Letter => 'م';

  @override
  String get honoree1Name => 'د. مازن الشريف';

  @override
  String get honoree1Org => 'مخترع · مصر';

  @override
  String get honoree2Letter => 'ع';

  @override
  String get honoree2Name => 'أ.د. عائشة البدري';

  @override
  String get honoree2Org => 'تاريخ العلوم · تونس';

  @override
  String get honoree3Letter => 'ف';

  @override
  String get honoree3Name => 'د. فهد العتيبي';

  @override
  String get honoree3Org => 'تحقيق المخطوطات · السعودية';

  @override
  String get honoree4Letter => 'ح';

  @override
  String get honoree4Name => 'م. حسن الأمين';

  @override
  String get honoree4Org => 'هندسة الآلات · السودان';

  @override
  String get honoree5Letter => 'س';

  @override
  String get honoree5Name => 'أ.د. سلمى النقيب';

  @override
  String get honoree5Org => 'تاريخ الطب · الأردن';

  @override
  String get honoree6Letter => 'ي';

  @override
  String get honoree6Name => 'د. يحيى الزهراني';

  @override
  String get honoree6Org => 'مكتبات المخطوطات · اليمن';

  @override
  String get fairEyebrow => 'زيارة مصاحبة · معرض القاهرة الدولي';

  @override
  String get fairTitle => 'معرض الكتاب';

  @override
  String get fairDateMonth => 'يناير';

  @override
  String get fairDateDay => '٢٦';

  @override
  String get fairDateWeekday => 'الثلاثاء';

  @override
  String get fairHeroTimePlace => '٤:٣٠ م · مركز مصر للمعارض';

  @override
  String get fairHeroTitle => 'جولة خاصة لضيوف المؤتمر';

  @override
  String get fairProgramHeading => 'برنامج الزيارة';

  @override
  String get fairStep1Title => 'الوصول والاستقبال';

  @override
  String get fairStep1Sub => 'بوابة كبار الزوار';

  @override
  String get fairStep2Title => 'جناح المجلس الأعلى';

  @override
  String get fairStep2Sub => 'إصدارات المؤتمر ومخطوطات مختارة';

  @override
  String get fairStep3Title => 'ركن المخترعين';

  @override
  String get fairStep3Sub => 'معرض نماذج آلات الجزري';

  @override
  String get fairStep4Title => 'العودة إلى الفندق';

  @override
  String get fairStep4Sub => 'السيارة بانتظاركم';

  @override
  String get fairGiftToast => 'ستُسلَّم الهدية في جناح المجلس';

  @override
  String get fairConfirm => 'تأكيد الحضور';

  @override
  String get fairConfirmedToast => 'تم تأكيد حضوركم الجولة';

  @override
  String get fairMap => 'الخريطة';

  @override
  String get fairConfirmed => 'تم تأكيد الحضور';

  @override
  String get fairGiftTitle => 'هدية المؤتمر';

  @override
  String get fairGiftDesc => 'نسخة من «الجامع بين العلم والعمل» بتحقيق المجلس';

  @override
  String get carReqMyRequests => 'طلباتي';

  @override
  String get carReqService => 'خدمة النقل';

  @override
  String get carReqWhereTo => 'إلى أين نأخذكم؟';

  @override
  String get carReqInfo =>
      'تراجع غرفة العمليات الطلب وتخصص أقرب سيارة متاحة، ويصلكم إشعار بالبيانات.';

  @override
  String get carReqSending => 'جارٍ الإرسال…';

  @override
  String get carReqConfirm => 'تأكيد الطلب';

  @override
  String get carReqDestination => 'الوجهة';

  @override
  String get carReqDestinationHint => 'مثال: فندق الماسة · المدخل الرئيسي';

  @override
  String get carReqMapsLink => 'رابط الوجهة على خرائط Google';

  @override
  String get carReqPaste => 'لصق';

  @override
  String get carReqDate => 'تاريخ الانتقال';

  @override
  String get carReqDateToday => 'اليوم';

  @override
  String get carReqStart => 'وقت البداية';

  @override
  String get carReqEnd => 'وقت النهاية';

  @override
  String get carReqChoose => 'اختيار';

  @override
  String get carReqOptional => 'اختياري';

  @override
  String get carReqNotesLabel => 'ملاحظات';

  @override
  String get carReqNotesHint => 'أي تفاصيل تساعد غرفة العمليات';

  @override
  String get carReqCairoTime => 'كل المواعيد بتوقيت القاهرة.';

  @override
  String get carReqErrDestination => 'اكتبوا الوجهة.';

  @override
  String get carReqErrMapsInvalid => 'هذا ليس رابطًا من خرائط Google.';

  @override
  String get carReqErrDatePast => 'لا يكون التاريخ في الماضي.';

  @override
  String get carReqErrStartRequired => 'اختاروا وقت البداية.';

  @override
  String get carReqErrStartPast => 'وقت البداية مضى، اختاروا وقتًا لاحقًا.';

  @override
  String get carReqErrAfterReturn =>
      'هذا الموعد بعد موعد رحلة عودتكم. اختاروا موعدًا قبلها.';

  @override
  String get carReqErrEndBeforeStart => 'يكون وقت النهاية بعد وقت البداية.';

  @override
  String get carReqErrSend => 'تعذّر إرسال الطلب. حاولوا مرة أخرى.';

  @override
  String get carReqErrNotReady => 'طلب السيارات غير متاح الآن.';

  @override
  String get reqSentTitle => 'طلب سيارة';

  @override
  String get reqSentHeadline => 'تم إرسال طلبكم';

  @override
  String get reqSentBody =>
      'تراجع غرفة العمليات طلبكم الآن، وسيصلكم إشعار ببيانات السيارة والسائق.';

  @override
  String get reqSentTrack => 'متابعة الطلب';

  @override
  String get reqSentBackHome => 'العودة إلى الرئيسية';

  @override
  String get reqSentRequestNo => 'رقم الطلب';

  @override
  String get reqSentStepReview => 'مراجعة الطلب';

  @override
  String get reqSentStepAssign => 'تخصيص السيارة';

  @override
  String get reqSentStepNotify => 'إشعار بالسائق';

  @override
  String get myReqSection => 'النقل والتنقلات';

  @override
  String get myReqTitle => 'طلباتي';

  @override
  String get myReqNewCar => 'طلب سيارة جديد';

  @override
  String myReqActiveNo(String no) {
    return 'طلب رقم $no';
  }

  @override
  String get myCarSection => 'سيارتكم المخصصة';

  @override
  String get myCarTitle => 'سيارتي';

  @override
  String get myCarCalling => 'جارٍ الاتصال بالسائق…';

  @override
  String get myCarChatOpened => 'تم فتح المحادثة مع السائق';

  @override
  String get myCarTrack => 'تتبع السيارة';

  @override
  String get myCarOtherDestination => 'طلب سيارة لوجهة أخرى';

  @override
  String get myCarPlateBand => 'مصر EGYPT';

  @override
  String get myCarDriverInitial => 'م';

  @override
  String get myCarDriverRole => 'سائقكم طوال أيام المؤتمر';

  @override
  String get carTrackTitle => 'تتبع السيارة';

  @override
  String get carTrackShareSpot => 'مشاركة موقع الانتظار';

  @override
  String get carTrackShared => 'تمت مشاركة موقع الانتظار مع السائق';

  @override
  String carTrackMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'دقيقة',
      few: 'دقائق',
      two: 'دقيقتان',
      one: 'دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get carTrackOnTheWay => 'في الطريق إليكم';

  @override
  String carTrackArrives(String time) {
    return 'تصل $time';
  }

  @override
  String get carTrackDistance => '٢٫٤ كم · عبر كورنيش النيل';

  @override
  String get carTrackManualNote => 'الموقع يُحدَّث يدويًا من غرفة العمليات';

  @override
  String get mapTitle => 'خريطة المقر';

  @override
  String get mapTabVenue => 'مقر المؤتمر';

  @override
  String get mapTabHotel => 'الفندق';

  @override
  String get mapTabExhibition => 'المعرض';

  @override
  String get mapComingSoon => 'الخريطة قريبًا';

  @override
  String get mapYourSeat => 'مقعدكم';

  @override
  String get mapMainHall => 'القاعة الرئيسية';

  @override
  String mapHall(String number) {
    return 'قاعة $number';
  }

  @override
  String get mapVipHall => 'قاعة كبار الزوار';

  @override
  String get mapLounge => 'الاستراحة والصلاة';

  @override
  String get accountMenuLightMode => 'الوضع الفاتح';

  @override
  String get accountMenuGlassMode => 'الوضع الزجاجي';

  @override
  String get bioFingerprint => 'البصمة';

  @override
  String get bioFaceId => 'بصمة الوجه';

  @override
  String bioLogin(String method) {
    return 'الدخول بواسطة $method';
  }

  @override
  String bioPromptTitle(String method) {
    return 'تفعيل الدخول بواسطة $method؟';
  }

  @override
  String bioPromptBody(String method) {
    return 'في المرة القادمة يمكنكم الدخول بواسطة $method دون كتابة كلمة المرور. يمكنكم إيقافها في أي وقت من «حسابي».';
  }

  @override
  String get bioEnable => 'تفعيل';

  @override
  String get bioNotNow => 'ليس الآن';

  @override
  String get bioReason => 'أكدوا هويتكم للدخول إلى التطبيق';

  @override
  String bioEnabled(String method) {
    return 'تم تفعيل الدخول بواسطة $method';
  }

  @override
  String bioDisabled(String method) {
    return 'تم إيقاف الدخول بواسطة $method';
  }

  @override
  String get bioExpired =>
      'للحفاظ على أمان حسابكم، سجّلوا الدخول هذه المرة بكلمة المرور.';

  @override
  String get bioLocked =>
      'محاولات كثيرة غير ناجحة. افتحوا قفل الهاتف بالرمز السري ثم حاولوا مرة أخرى.';

  @override
  String get bioFailed =>
      'تعذّر التحقق من الهوية. حاولوا مرة أخرى أو استخدموا كلمة المرور.';

  @override
  String get myReqFilterAll => 'الكل';

  @override
  String get myReqEmpty => 'لا توجد طلبات بعد. اطلبوا سيارة وستظهر هنا.';

  @override
  String get myReqEmptyFiltered => 'لا توجد طلبات بهذه الحالة.';

  @override
  String get myReqLoadFailed => 'تعذّر تحميل الطلبات.';

  @override
  String get myReqRetry => 'حاولوا مرة أخرى';

  @override
  String get reqStatusPending => 'في الانتظار';

  @override
  String get reqStatusUnderReview => 'قيد المراجعة';

  @override
  String get reqStatusApproved => 'تمت الموافقة';

  @override
  String get reqStatusRejected => 'مرفوض';

  @override
  String get reqStatusClosed => 'مغلق';

  @override
  String get reqStatusCancelled => 'ملغي';

  @override
  String get reqDetWhen => 'موعد الانتقال';

  @override
  String get reqDetOpenMap => 'فتح في خرائط Google';

  @override
  String get reqDetMapFailed => 'تعذّر فتح الرابط.';

  @override
  String get reqDetRejectReason => 'سبب الرفض';

  @override
  String get reqDetNoReason => 'لم تذكر غرفة العمليات سببًا.';

  @override
  String get reqDetOpsReply => 'رد غرفة العمليات';

  @override
  String get reqDetEta => 'الوقت المتوقع لوصول السيارة';

  @override
  String get reqDetCar => 'السيارة';

  @override
  String get reqDetPlate => 'اللوحة';

  @override
  String get reqDetDriver => 'السائق';

  @override
  String get reqDetDriverPhone => 'هاتف السائق';

  @override
  String get reqDetFinal => 'انتهى هذا الطلب ولا يمكن تعديله.';

  @override
  String get reqDetCancel => 'إلغاء الطلب';

  @override
  String get reqDetCancelling => 'جارٍ الإلغاء…';

  @override
  String get reqDetCancelTitle => 'إلغاء الطلب؟';

  @override
  String get reqDetCancelBody => 'لن تراجع غرفة العمليات هذا الطلب بعد إلغائه.';

  @override
  String get reqDetCancelKeep => 'تراجع';

  @override
  String get reqDetCancelConfirm => 'نعم، إلغاء';

  @override
  String get reqDetCancelled => 'تم إلغاء الطلب.';

  @override
  String get reqDetCancelFailed => 'تعذّر إلغاء الطلب. حاولوا مرة أخرى.';

  @override
  String get sessionEnded => 'انتهت جلستكم. سجّلوا الدخول مرة أخرى.';

  @override
  String get homeYourCar => 'سيارتك';

  @override
  String homeCarArrives(String time) {
    return 'تصل $time';
  }

  @override
  String get homeCallDriver => 'اتصال بالسائق';

  @override
  String get homeRideDetails => 'تفاصيل الطلب';

  @override
  String get carReqErrOpenExists =>
      'لديكم طلب سيارة مفتوح بالفعل. يمكنكم طلب سيارة جديدة بعد إغلاقه أو إلغائه.';

  @override
  String get carReqErrDestinationLong =>
      'الوجهة طويلة جدًا. اختصروها في ٥٠٠ حرف أو أقل.';

  @override
  String get carReqErrNotesLong => 'الملاحظات طويلة جدًا. اختصروها.';

  @override
  String get navSupport => 'الدعم';

  @override
  String get supEyebrow => 'نحن هنا لخدمتكم';

  @override
  String get supTitle => 'طلبات الدعم';

  @override
  String get supTypeCar => 'سيارة';

  @override
  String get supTypeStay => 'الإقامة';

  @override
  String get supTypeReception => 'الاستقبال';

  @override
  String get supTypeInquiry => 'استفسار';

  @override
  String get supYours => 'طلباتكم';

  @override
  String supOpen(String count) {
    return 'مفتوحة $count';
  }

  @override
  String supEnded(String count) {
    return 'منتهية $count';
  }

  @override
  String get supYou => 'أنتم';

  @override
  String get supTeam => 'فريق الدعم';

  @override
  String get supTeamOps => 'غرفة العمليات';

  @override
  String get supTeamStay => 'مسئول الإقامة';

  @override
  String get supTeamReception => 'مسئول الاستقبال';

  @override
  String get supHelp => 'كيف نساعدكم؟';

  @override
  String get supEmpty =>
      'اختاروا نوع الطلب من الأعلى. يصل إلى الفريق المختص مباشرة، وتتابعون الردود من هنا.';

  @override
  String get supNoneOpen => 'لا توجد طلبات مفتوحة.';

  @override
  String get supNoneEnded => 'لا توجد طلبات منتهية.';

  @override
  String get supNew => 'طلب جديد';

  @override
  String get supKind => 'نوع الطلب';

  @override
  String get supHint => 'اكتبوا طلبكم هنا…';

  @override
  String get supTextRequired => 'اكتبوا طلبكم أولًا.';

  @override
  String get supAttach => 'إرفاق صورة أو ملف';

  @override
  String get supAttachPhoto => 'صورة';

  @override
  String get supAttachFile => 'ملف';

  @override
  String get supNotify => 'يصلكم إشعار عند كل رد أو تغيير في حالة الطلب.';

  @override
  String get supSend => 'إرسال الطلب';

  @override
  String get supPickup => 'مكان الانطلاق';

  @override
  String get supPickupHint => 'مثال: فندق الماسة · المدخل الرئيسي';

  @override
  String supCarTo(String place) {
    return 'سيارة إلى $place';
  }

  @override
  String supFrom(String place) {
    return 'من: $place';
  }

  @override
  String get supFileType => 'يمكن إرفاق الصور وملفات PDF فقط.';

  @override
  String get supFileBig => 'حجم الملف أكبر من ٥ ميجابايت.';

  @override
  String get supFilePickFailed => 'تعذّر فتح الملف.';

  @override
  String get supAttachFailed => 'تعذّر إرفاق الملف. حاولوا مرة أخرى.';

  @override
  String get supAttachFailedSent =>
      'تم إرسال الطلب، لكن تعذّر إرفاق ملف. أرفقوه من هنا.';

  @override
  String get supNotStarted => 'لم يبدأ الفريق المراجعة بعد';

  @override
  String get supInReview => 'الفريق يراجع طلبكم';

  @override
  String supStepSent(String team) {
    return 'تم إرسال الطلب إلى $team';
  }

  @override
  String get supStepApproved => 'تمت الموافقة وتخصيص السيارة';

  @override
  String get supStepClosed => 'أُغلق الطلب';

  @override
  String get supStepRejected => 'رُفض الطلب';

  @override
  String get supStepCancelled => 'أُلغي الطلب';

  @override
  String get supStepInProgress => 'قيد التنفيذ';

  @override
  String get supAddDetails =>
      'يمكنكم إضافة أي تفاصيل هنا، وسيصلكم إشعار عند الرد.';

  @override
  String get supCarArrives => 'تصل السيارة';

  @override
  String supDriver(String name) {
    return 'السائق: $name';
  }

  @override
  String get supComment => 'اكتبوا تعليقًا…';

  @override
  String get supCommentFailed => 'تعذّر إرسال التعليق. حاولوا مرة أخرى.';

  @override
  String get supEndedNote => 'انتهى هذا الطلب ولا يمكن إضافة تعليقات.';

  @override
  String get supLoadFailed => 'تعذّر تحميل الطلب.';

  @override
  String get supErrChanged =>
      'تغيّر الطلب للتو. راجعوا حالته ثم حاولوا مرة أخرى.';

  @override
  String get supErrTransition => 'لم يعد هذا الإجراء متاحًا للطلب.';

  @override
  String get supErrSchedule =>
      'لديكم رحلة أخرى تمت الموافقة عليها في نفس الموعد.';

  @override
  String get supErrNotFound => 'لم يتم العثور على الطلب.';

  @override
  String get notifMarkAll => 'قراءة الكل';

  @override
  String get notifMarkFailed =>
      'تعذّر تعليم الإشعارات كمقروءة. حاولوا مرة أخرى.';

  @override
  String get notifEmpty => 'لا توجد إشعارات';

  @override
  String get notifEmptyText => 'ستظهر هنا مستجدات طلباتكم وسيارتكم.';

  @override
  String get notifLoadFailed => 'تعذّر تحميل الإشعارات.';

  @override
  String get calToday => 'اليوم';

  @override
  String get calMine => 'مواعيدي';

  @override
  String get calPrevMonth => 'الشهر السابق';

  @override
  String get calNextMonth => 'الشهر التالي';

  @override
  String get calPrevWeek => 'الأسبوع السابق';

  @override
  String get calNextWeek => 'الأسبوع التالي';

  @override
  String get calNoneDay => 'لا مواعيد في هذا اليوم';

  @override
  String calNearest(String day) {
    return 'أقرب موعد: $day';
  }

  @override
  String get calNoProgram => 'لم يُعلن برنامج المؤتمر بعد';

  @override
  String get calNoProgramText => 'ستظهر الجلسات والزيارات هنا فور إعلانها.';

  @override
  String calLoadFailed(String parts) {
    return 'تعذّر تحديث: $parts';
  }

  @override
  String calUpdatedAt(String time) {
    return 'آخر تحديث $time';
  }

  @override
  String get calSourceProgram => 'البرنامج';

  @override
  String get calSourceTrip => 'الرحلة';

  @override
  String get calSourceStay => 'الإقامة';

  @override
  String get calSourceCars => 'السيارات';

  @override
  String get calPlaceLater => 'يُحدد المكان لاحقًا';

  @override
  String calLeaves(String time) {
    return 'التحرك $time';
  }

  @override
  String get calEndsNextDay => 'ينتهي في اليوم التالي';

  @override
  String get calConflict => 'تعارض';

  @override
  String calConflictWith(String titles) {
    return 'يتعارض مع: $titles';
  }

  @override
  String calNight(String hotel, String n, String total) {
    return '$hotel · الليلة $n من $total';
  }

  @override
  String get calTimes => 'كل المواعيد بتوقيت القاهرة';

  @override
  String get calEnded => 'انتهى';

  @override
  String get calRoleChair => 'رئيس الجلسة';

  @override
  String get calRoleSpeaker => 'متحدث';

  @override
  String get calRoleResearcher => 'باحث';

  @override
  String get calRoleParticipant => 'مشارك';

  @override
  String get calYourPart => 'مشاركتكم';

  @override
  String get calAbout => 'عن الفعالية';

  @override
  String get calSpeakers => 'المتحدثون';

  @override
  String get calEventTitle => 'تفاصيل الموعد';

  @override
  String get calGone => 'لم يعد هذا الموعد متاحًا';

  @override
  String get calGoneText =>
      'ربما أُلغي أو نُقل. تجدون آخر المواعيد في التقويم.';

  @override
  String get calBack => 'رجوع';

  @override
  String get calEventFailed => 'تعذّر تحميل الموعد';

  @override
  String get calTypeOpening => 'جلسة افتتاحية';

  @override
  String get calTypeScientific => 'جلسة علمية';

  @override
  String get calTypeWorkshop => 'ورشة عمل';

  @override
  String get calTypeClosing => 'جلسة ختامية';

  @override
  String get calTypeVisit => 'زيارة';

  @override
  String get calTypeBookFair => 'ندوة بمعرض الكتاب';

  @override
  String get calTypeFieldVisit => 'زيارة ميدانية';

  @override
  String get calTypeEntertainment => 'زيارة ترفيهية';

  @override
  String calUntil(String time) {
    return 'حتى $time';
  }

  @override
  String calCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n موعدًا',
      few: '$n مواعيد',
      two: 'موعدان',
      one: 'موعد واحد',
    );
    return '$_temp0';
  }

  @override
  String get calCairoTime => 'بتوقيت القاهرة';

  @override
  String get navProgramFull => 'برنامج المؤتمر';

  @override
  String get progLoadFailed => 'تعذّر تحميل البرنامج';

  @override
  String get homeRailChair => 'رئاسة جلسة';

  @override
  String get homeRailTakeOff => 'الإقلاع';

  @override
  String get homeRailArrival => 'الوصول';

  @override
  String get homeRailDeparture => 'المغادرة';

  @override
  String get homeRailHotelIn => 'دخول الفندق';

  @override
  String get homeRailHotelOut => 'مغادرة الفندق';

  @override
  String get homeRailCar => 'سيارة';

  @override
  String get homeNoPlans => 'لا توجد مواعيد لكم بعد';

  @override
  String get homePlansFailed => 'تعذّر تحميل مواعيدكم';

  @override
  String get supRoleStay => 'مسئول الإقامة';

  @override
  String get supRoleReception => 'مسئول الاستقبال';

  @override
  String get supRoleCars => 'مسئول السيارات';

  @override
  String get supRoleCoordinator => 'منسق';

  @override
  String get supRoleFlights => 'مسئول الطيران';

  @override
  String get supRoleOps => 'غرفة العمليات';

  @override
  String get supRoleAdmin => 'إدارة المؤتمر';

  @override
  String get calCtxHotel => 'الفندق';

  @override
  String get calCtxOfficer => 'الاستقبال';

  @override
  String get calCtxCar => 'سيارتكم';

  @override
  String get calCtxNextCar => 'السيارة القادمة';

  @override
  String get calFilterAll => 'الكل';

  @override
  String get calFilterTransport => 'التنقل';

  @override
  String get calFilterProgram => 'البرنامج';

  @override
  String get calFilterMine => 'مشاركاتي';

  @override
  String get calNoneTransport => 'لا تنقلات في هذا اليوم';

  @override
  String get calNoneProgram => 'لا فعاليات في هذا اليوم';

  @override
  String get calNoneMine => 'لا مشاركات لكم في هذا اليوم';

  @override
  String calSeat(String seat) {
    return 'مقعد $seat';
  }

  @override
  String calRowSeat(String row, String seat) {
    return 'الصف $row · مقعد $seat';
  }

  @override
  String get calYourSeat => 'مقعدكم';

  @override
  String get homeRailTransit => 'ترانزيت';

  @override
  String get calPrivate => 'موعد خاص';

  @override
  String get calSourceAppointments => 'المواعيد الخاصة';

  @override
  String get calStatusNow => 'حالتكم الآن';

  @override
  String get calStatusAwaiting => 'في انتظار وصولكم';

  @override
  String get calStatusAirport => 'وصلتم المطار';

  @override
  String get calStatusToHotel => 'في الطريق إلى الفندق';

  @override
  String get calStatusHotel => 'في الفندق';

  @override
  String get calStatusHall => 'في القاعة';

  @override
  String get calStatusVisit => 'في زيارة';

  @override
  String get calStatusErrand => 'في مشوار خارجي';

  @override
  String get calStatusCheckedOut => 'غادرتم الفندق';

  @override
  String get calStatusLeft => 'غادرتم مصر';

  @override
  String get calAboutAppointment => 'عن الموعد';

  @override
  String get arrivalWelcome => 'أهلًا بكم في القاهرة';

  @override
  String get arrivalContinue => 'المسوا الشاشة للمتابعة';
}
