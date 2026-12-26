// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Bativa360';

  @override
  String get sitesTitle => 'ورشاتي';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get languageFrench => 'Français';

  @override
  String get languageArabic => 'العربية';

  @override
  String get actionRetry => 'إعادة المحاولة';

  @override
  String get errorValidation => 'بعض المعلومات غير صحيحة. تحقق من الحقول.';

  @override
  String get errorDateInvalide =>
      'تاريخ غير صالح: اليوم والشهر والسنة إجبارية.';

  @override
  String get errorQuantiteInvalide => 'يجب أن تكون الكمية أكبر من الصفر.';

  @override
  String get errorCurseurInvalide =>
      'يجب إعادة المزامنة من البداية. إدخالاتك المعلقة محفوظة.';

  @override
  String get errorNonAuthentifie => 'انتهت الجلسة. أعد تسجيل الدخول.';

  @override
  String get errorIdentifiantsInvalides =>
      'اسم المستخدم أو كلمة المرور غير صحيحة، أو الحساب غير نشط. اتصل بالمسؤول.';

  @override
  String get errorRefreshInvalide =>
      'لم تعد جلستك صالحة. أعد تسجيل الدخول: إدخالاتك المعلقة محفوظة.';

  @override
  String get errorAccesRetire => 'تم سحب الوصول، اتصل بالمسؤول.';

  @override
  String get errorInterdit => 'ليس لديك صلاحية لتنفيذ هذا الإجراء.';

  @override
  String get errorIntrouvable => 'العنصر غير موجود.';

  @override
  String get errorConflitVersion =>
      'تم تعديل هذا العنصر في هذه الأثناء. أعد تحميله.';

  @override
  String get errorLotTropGrand => 'حجم الإرسال كبير جدا.';

  @override
  String get errorCodeChantierExistant => 'رمز الورشة موجود مسبقا.';

  @override
  String get errorZoneExistante => 'هذه المنطقة موجودة مسبقا في هذه الورشة.';

  @override
  String get errorChantierArchive =>
      'هذه الورشة مؤرشفة: لا يمكن إدخال أي بيانات.';

  @override
  String get errorCompteDesactive => 'هذا الحساب معطل.';

  @override
  String get errorMotDePasseFaible =>
      'كلمة المرور ضعيفة. اختر كلمة أطول وأكثر تنوعا.';

  @override
  String get errorMotDePasseAChanger =>
      'كلمة مرور مؤقتة: اختر كلمة المرور الخاصة بك قبل المتابعة.';

  @override
  String get errorEntiteNonSynchronisable =>
      'لا يمكن إرسال هذا النوع من الإدخال بعد.';

  @override
  String get errorTropDEssais => 'محاولات كثيرة، أعد المحاولة لاحقا.';

  @override
  String get errorTropDeRequetes => 'طلبات كثيرة، انتظر قليلا.';

  @override
  String get errorErreurInterne => 'خطأ في الخادم. أعد المحاولة لاحقا.';

  @override
  String get errorUniteObligatoire => 'الوحدة إجبارية.';

  @override
  String get errorUnitesIncompatibles => 'وحدات غير متوافقة: لا يمكن جمعها.';

  @override
  String get errorExpressionInvalide => 'عبارة القياس غير صالحة.';

  @override
  String get errorTransitionInterdite => 'تغيير الحالة هذا غير مسموح.';

  @override
  String get errorDemandeVerrouillee =>
      'تمت المصادقة على الطلب: لا يمكن تعديل الكمية والمادة. ألغِه وأنشئ طلباً جديداً.';

  @override
  String get errorDemandeNonOuverte => 'هذا الطلب لا يقبل تسليماً جديداً.';

  @override
  String get errorCommandeExistante => 'تم تقديم طلبية لهذا الطلب من قبل.';

  @override
  String get errorBonDeCommandePartage =>
      'يجمع سند الطلبية هذا طلبات أخرى: لا يتغيّر مورّده.';

  @override
  String get errorProduitDifferent => 'مادة التسليم ليست مادة الطلب.';

  @override
  String get errorQuantiteEntiereRequise => 'يجب إدخال عدد صحيح.';

  @override
  String get errorUniteNonAutorisee => 'هذه الوحدة غير مسموح بها لهذه المادة.';

  @override
  String get errorMasseSacObligatoire => 'حدد وزن الكيس لهذه المادة.';

  @override
  String get errorProduitExistant => 'هذه المادة موجودة مسبقاً.';

  @override
  String get errorFournisseurExistant => 'هذا المورّد موجود مسبقاً.';

  @override
  String get errorProduitInactif => 'هذه المادة معطّلة: اختر مادة أخرى.';

  @override
  String get errorFournisseurInactif => 'هذا المورّد معطّل.';

  @override
  String get errorZoneHorsChantier => 'هذه المنطقة لا تنتمي إلى هذه الورشة.';

  @override
  String get errorLivraisonDejaRattachee => 'هذا التسليم مرتبط بطلب آخر.';

  @override
  String get errorPhotosTropNombreuses =>
      'تم بلوغ العدد الأقصى للصور لهذا التسليم.';

  @override
  String get errorPhotoDejaEnvoyee => 'تم إرسال هذه الصورة من قبل.';

  @override
  String get errorFichierTropGros => 'الصورة كبيرة جداً.';

  @override
  String get errorTypeFichierRefuse => 'تُقبل صور JPEG فقط.';

  @override
  String get errorCaisseDejaOuverte =>
      'لدى هذا المسؤول صندوق مفتوح في هذه الورشة.';

  @override
  String get errorChefNonAffecte => 'رئيس الورشة غير معيَّن في هذه الورشة.';

  @override
  String get errorCaisseOuverteSurChantier =>
      'أغلق أولاً الصندوق المفتوح في هذه الورشة.';

  @override
  String get errorCaisseCloturee => 'هذا الصندوق مغلق.';

  @override
  String get errorTitulaireDesactive =>
      'حساب رئيس الورشة معطَّل: لا يمكنه استلام المبلغ.';

  @override
  String get errorJustificatifOuMotifObligatoire => 'أضف صورة أو سبباً.';

  @override
  String get errorAutoControleInterdit =>
      'لا يمكنك مراقبة عمليتك أو تأكيدها بنفسك.';

  @override
  String get errorClotureImpossible =>
      'تعذّر الإغلاق: الرصيد غير صفري أو توجد عملية بانتظار التأكيد أو مصروف بانتظار المراقبة.';

  @override
  String get errorMontantSuperieurAuDisponible =>
      'المبلغ يتجاوز المتاح في هذا الصندوق.';

  @override
  String get errorNetwork =>
      'لا يوجد اتصال. إدخالاتك محفوظة وسيتم إرسالها عند عودة الاتصال.';

  @override
  String get errorTimeout => 'الخادم بطيء في الرد. أعد المحاولة.';

  @override
  String get errorUnknown => 'حدث خطأ. أعد المحاولة.';

  @override
  String get actionCancel => 'إلغاء';

  @override
  String get actionConfirm => 'تأكيد';

  @override
  String get actionRefresh => 'تحديث';

  @override
  String get loginMotto => 'ما لم يُكتب لا وجود له.';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginUserName => 'اسم المستخدم';

  @override
  String get loginPassword => 'كلمة المرور';

  @override
  String get loginShowPassword => 'إظهار كلمة المرور';

  @override
  String get loginHidePassword => 'إخفاء كلمة المرور';

  @override
  String get loginSubmit => 'تسجيل الدخول';

  @override
  String get loginSubmitting => 'جارٍ تسجيل الدخول…';

  @override
  String get loginFieldRequired => 'حقل إجباري';

  @override
  String get loginFirstConnectionTitle => 'أول تسجيل دخول: الشبكة ضرورية';

  @override
  String get loginFirstConnectionBody =>
      'اتصل بالإنترنت لفتح جلستك. ستتوفر ورشاتك بعد ذلك بدون شبكة.';

  @override
  String get noticeSessionExpired =>
      'انتهت جلستك. أعد تسجيل الدخول: إدخالاتك المعلقة محفوظة.';

  @override
  String get passwordChangeTitle => 'كلمة مرور جديدة';

  @override
  String get passwordChangeIntro =>
      'كلمة مرورك مؤقتة. اختر كلمة مرور جديدة قبل المتابعة.';

  @override
  String get passwordCurrent => 'كلمة المرور المؤقتة';

  @override
  String get passwordNew => 'كلمة المرور الجديدة';

  @override
  String get passwordConfirm => 'تأكيد كلمة المرور الجديدة';

  @override
  String get passwordMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get passwordChangeSubmit => 'حفظ كلمة المرور';

  @override
  String get logoutTitle => 'تسجيل الخروج';

  @override
  String get logoutConfirmBody =>
      'ستغلق جلستك. ستُمحى بيانات الورشات من هذا الهاتف.';

  @override
  String get logoutConfirm => 'تسجيل الخروج';

  @override
  String logoutPendingTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إدخال لم يُرسل بعد',
      many: '$count إدخالاً لم يُرسل بعد',
      few: '$count إدخالات لم تُرسل بعد',
      two: 'إدخالان لم يُرسلا بعد',
      one: 'إدخال واحد لم يُرسل بعد',
      zero: 'لا توجد إدخالات غير مرسلة',
    );
    return '$_temp0';
  }

  @override
  String get logoutSendFirst => 'أرسل أولاً';

  @override
  String get logoutStay => 'البقاء متصلاً';

  @override
  String get logoutAnyway => 'تسجيل الخروج رغم ذلك';

  @override
  String get logoutAnywayTitle => 'تسجيل الخروج مع وجود إدخالات معلقة؟';

  @override
  String get logoutAnywayBody =>
      'تبقى على هذا الهاتف، ولن تُرسل إلا بعد إعادة تسجيل الدخول بنفس الحساب.';

  @override
  String get logoutSending => 'جارٍ الإرسال…';

  @override
  String get logoutSendFailed => 'لم يكتمل الإرسال. إدخالاتك محفوظة.';

  @override
  String get syncUpToDate => 'محدّث';

  @override
  String syncUpToDateAt(String when) {
    return 'محدّث · $when';
  }

  @override
  String get syncOffline => 'بدون اتصال';

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count في انتظار الإرسال',
      one: '1 في انتظار الإرسال',
    );
    return '$_temp0';
  }

  @override
  String get syncSyncing => 'جارٍ المزامنة…';

  @override
  String syncProblem(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count للمراجعة',
      one: '1 للمراجعة',
    );
    return '$_temp0';
  }

  @override
  String get syncProblemServer => 'مشكلة في المزامنة';

  @override
  String get syncAuthRequired => 'يلزم تسجيل الدخول من جديد';

  @override
  String syncWhenToday(String time) {
    return 'اليوم $time';
  }

  @override
  String syncStaleBanner(String when) {
    return 'بيانات بتاريخ $when';
  }

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String get syncDetailsHint => 'عرض الإدخالات في انتظار الإرسال';

  @override
  String get sitesEmpty => 'لا توجد ورشة معينة لك. اتصل بالمسؤول.';

  @override
  String get sitesPreparing => 'جارٍ تجهيز ورشاتك…';

  @override
  String sitesPreparingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم استلام $count عنصر',
      many: 'تم استلام $count عنصراً',
      few: 'تم استلام $count عناصر',
      two: 'تم استلام عنصرين',
      one: 'تم استلام عنصر واحد',
      zero: 'لم يتم استلام أي عنصر بعد',
    );
    return '$_temp0';
  }

  @override
  String get sitesFirstSyncOffline =>
      'لا توجد شبكة: لم تصل ورشاتك بعد. اتصل بالإنترنت لتجهيزها.';

  @override
  String get sitesSearchHint => 'بحث عن ورشة';

  @override
  String get sitesShowArchived => 'إظهار المؤرشفة';

  @override
  String get sitesNoResult => 'لا توجد ورشة مطابقة.';

  @override
  String get sitesCurrentBadge => 'الورشة الحالية';

  @override
  String get sitesArchivedBadge => 'مؤرشفة';

  @override
  String sitesDataFrom(String when) {
    return 'بيانات بتاريخ $when';
  }

  @override
  String get sitesChooseTitle => 'اختيار ورشة';

  @override
  String get sitesChooseRequired => 'اختر ورشتك قبل إجراء أي إدخال.';

  @override
  String get sitesCurrentRemoved =>
      'لم تعد ورشتك الحالية معينة لك. اختر ورشة أخرى.';

  @override
  String get siteInfoTitle => 'معلومات';

  @override
  String get siteType => 'نوع المشروع';

  @override
  String get siteTypeSchool => 'مدرسة';

  @override
  String get siteTypeHousing => 'سكنات';

  @override
  String get siteTypePublicFacility => 'مرفق عمومي';

  @override
  String get siteTypeOther => 'أخرى';

  @override
  String get siteWilaya => 'ولاية';

  @override
  String get siteCommune => 'بلدية';

  @override
  String get siteCoordinates => 'إحداثيات GPS';

  @override
  String get siteOwner => 'صاحب المشروع';

  @override
  String get siteContractNumber => 'رقم الصفقة';

  @override
  String get siteContractAmount => 'المبلغ';

  @override
  String get siteDelay => 'الأجل';

  @override
  String siteDelayDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يوماً',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get siteOds => 'أمر بالخدمة (بداية الأشغال)';

  @override
  String get siteEndDate => 'النهاية التعاقدية';

  @override
  String get siteToDefine => 'يحدد لاحقاً';

  @override
  String get siteZonesTitle => 'المناطق';

  @override
  String get siteNoZones => 'لا توجد مناطق في هذه الورشة.';

  @override
  String get siteMembersTitle => 'الأشخاص المعينون';

  @override
  String siteCreatedBy(String name, String when) {
    return 'أنشأه $name بتاريخ $when';
  }

  @override
  String siteUpdatedBy(String name, String when) {
    return 'عدّله $name بتاريخ $when';
  }

  @override
  String get siteNotFound => 'الورشة غير موجودة.';

  @override
  String get roleAdmin => 'المسؤول';

  @override
  String get roleDirection => 'الإدارة';

  @override
  String get roleConducteurTravaux => 'مسؤول متابعة الأشغال';

  @override
  String get roleAchats => 'المشتريات';

  @override
  String get roleChefChantier => 'رئيس الورشة';

  @override
  String get roleChefEquipe => 'رئيس الفريق';

  @override
  String get roomTypeClassroom => 'قسم';

  @override
  String get roomTypeCorridor => 'رواق';

  @override
  String get roomTypeCanteen => 'مطعم مدرسي';

  @override
  String get roomTypeRefectory => 'قاعة الأكل';

  @override
  String get roomTypeKitchen => 'مطبخ';

  @override
  String get roomTypeOffice => 'مكتب';

  @override
  String get roomTypeSanitary => 'مرافق صحية';

  @override
  String get roomTypeTechnicalRoom => 'محل تقني';

  @override
  String get roomTypeFacade => 'واجهة';

  @override
  String get roomTypeOther => 'أخرى';

  @override
  String get zonePendingBadge => 'في انتظار الإرسال';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String settingsVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get settingsAccount => 'الحساب';

  @override
  String get siteNewZone => 'منطقة جديدة';

  @override
  String get zoneAddButton => '+ منطقة';

  @override
  String get zoneAddTitle => 'إضافة منطقة';

  @override
  String get zoneBlock => 'بلوك';

  @override
  String get zoneBlockNew => 'بلوك جديد';

  @override
  String get zoneBlockNewLabel => 'اسم البلوك';

  @override
  String get zoneElevation => 'المنسوب';

  @override
  String get zoneElevationOther => 'منسوب آخر';

  @override
  String get zoneElevationNone => 'بدون منسوب';

  @override
  String get zoneElevationUnit => 'بالمتر';

  @override
  String get zoneElevationLabel => 'المنسوب (م)';

  @override
  String zoneElevationHelp(String min, String max) {
    return 'بالمتر، من $min إلى $max.';
  }

  @override
  String get zoneElevationInvalid => 'منسوب غير صالح: أرقام فقط (مثلاً 3,4).';

  @override
  String zoneElevationOutOfRange(String min, String max) {
    return 'يجب أن يكون المنسوب بين $min و $max م.';
  }

  @override
  String get zoneRoomType => 'نوع المحل';

  @override
  String get zoneRoomNone => 'بدون محل';

  @override
  String get zoneRoomNumber => 'الرقم';

  @override
  String get zoneRoomNumberMore => 'الرقم التالي';

  @override
  String get zoneRoomNumberLess => 'الرقم السابق';

  @override
  String get zoneRoomLabel => 'تسمية المحل';

  @override
  String get zoneRoomLabelRequired => 'حدد المحل.';

  @override
  String get zoneBlockRequired => 'اختر بلوكاً أو أنشئ بلوكاً جديداً.';

  @override
  String get zoneSave => 'حفظ';

  @override
  String get zoneSavedPending => 'تم حفظ المنطقة. في انتظار الإرسال.';

  @override
  String get zoneExists => 'هذه المنطقة موجودة مسبقاً.';

  @override
  String get zoneSearchHint => 'بحث (مثلاً «cl 02»)';

  @override
  String get zonePickerTitle => 'اختيار منطقة';

  @override
  String get zonePickerConfirm => 'تأكيد';

  @override
  String get zonePickerNone => 'غير محددة';

  @override
  String get zonePickerNoResult => 'لا توجد منطقة مطابقة.';

  @override
  String get pendingTitle => 'الإدخالات في انتظار الإرسال';

  @override
  String get pendingEmpty => 'لا شيء للإرسال. كل شيء محدّث.';

  @override
  String pendingSavedAt(String when) {
    return 'أُدخل بتاريخ $when';
  }

  @override
  String get pendingStatusPending => 'في انتظار الإرسال';

  @override
  String get pendingStatusSending => 'جارٍ الإرسال';

  @override
  String get pendingStatusToCheck => 'للمراجعة';

  @override
  String get pendingEntityZone => 'منطقة';

  @override
  String get pendingCorrect => 'تصحيح';

  @override
  String get pendingAbandon => 'إلغاء الإدخال';

  @override
  String get pendingAbandonTitle => 'إلغاء هذا الإدخال؟';

  @override
  String get pendingAbandonBody => 'سيُحذف من هذا الهاتف. هذا الإجراء نهائي.';

  @override
  String pendingReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get pendingSyncFailed => 'لم تكتمل المزامنة. إدخالاتك محفوظة.';

  @override
  String get requestStatusRequested => 'تم الطلب';

  @override
  String get requestStatusValidated => 'تمت المصادقة';

  @override
  String get requestStatusRejected => 'تم الرفض';

  @override
  String get requestStatusOrdered => 'تم تقديم الطلبية';

  @override
  String get requestStatusPartiallyDelivered => 'تسليم جزئي';

  @override
  String get requestStatusDelivered => 'تم التسليم';

  @override
  String get requestStatusReceived => 'تم الاستلام';

  @override
  String get requestStatusCancelled => 'ملغى';

  @override
  String get priorityNormal => 'عادية';

  @override
  String get priorityUrgent => 'مستعجلة';

  @override
  String get priorityBlocking => 'معطِّلة للورشة';

  @override
  String get deliveryStatusRecorded => 'مسجّلة';

  @override
  String get deliveryStatusCancelled => 'ملغاة';

  @override
  String get conformityConform => 'مطابق';

  @override
  String get conformityWithReserve => 'مع تحفظ';

  @override
  String get unitPiece => 'قطعة';

  @override
  String get unitLinearMeter => 'م.ط';

  @override
  String get unitSquareMeter => 'م²';

  @override
  String get unitCubicMeter => 'م³';

  @override
  String get unitKilogram => 'كغ';

  @override
  String get unitTonne => 'طن';

  @override
  String get unitBag => 'كيس';

  @override
  String get unitLiter => 'لتر';

  @override
  String get unitHour => 'ساعة';

  @override
  String get unitDay => 'يوم';

  @override
  String get unitManDay => 'يوم عمل';

  @override
  String get unitLumpSum => 'جزافي';

  @override
  String get productCategoryBinders => 'مواد رابطة';

  @override
  String get productCategorySteel => 'حديد';

  @override
  String get productCategoryMasonry => 'بناء';

  @override
  String get productCategoryAggregates => 'ركام';

  @override
  String get productCategoryAdmixtures => 'مواد مضافة';

  @override
  String get productCategoryFinishingWorks => 'أشغال التهيئة';

  @override
  String get productCategoryOther => 'أخرى';

  @override
  String get reasonAlreadyOrdered => 'تم طلبه من قبل';

  @override
  String get reasonStockSufficient => 'المخزون كافٍ في الورشة';

  @override
  String get reasonQuantityToReview => 'الكمية تحتاج مراجعة';

  @override
  String get reasonOverBudget => 'خارج الميزانية';

  @override
  String get reasonEntryError => 'خطأ في الإدخال';

  @override
  String get reasonNoLongerNeeded => 'لم تعد هناك حاجة';

  @override
  String get reasonDuplicate => 'تكرار';

  @override
  String get reasonSupplierUnavailable => 'المورّد غير متاح';

  @override
  String get reasonPriceRefused => 'تم رفض السعر';

  @override
  String get reasonSupplierWillNotDeliver => 'لن يسلّم المورّد المتبقي';

  @override
  String get reasonQuantitySufficient => 'الكمية كافية';

  @override
  String get reasonDoubleEntry => 'إدخال مزدوج';

  @override
  String get reasonQuantityError => 'خطأ في الكمية';

  @override
  String get reasonRefusedAtReception => 'مرفوض عند الاستلام';

  @override
  String get reasonQuantityMissing => 'كمية ناقصة';

  @override
  String get reasonDamagedProduct => 'مادة تالفة';

  @override
  String get reasonWrongProduct => 'مادة خاطئة';

  @override
  String get reasonOther => 'أخرى';

  @override
  String get materialNumberPending => 'الرقم قيد الانتظار';

  @override
  String get materialToConfirm => 'بانتظار التأكيد';

  @override
  String materialOverdueDays(String days) {
    return 'متأخر بـ $days يوم';
  }

  @override
  String get requestsTitle => 'طلبات المواد';

  @override
  String get requestNew => 'طلب جديد';

  @override
  String get requestNewShort => '+ طلب';

  @override
  String get requestsOpen => 'الطلبات';

  @override
  String get approvalsTitle => 'للمصادقة';

  @override
  String get approvalsEmpty => 'لا توجد طلبات للمصادقة.';

  @override
  String get requestsViewToFollow => 'قيد المتابعة';

  @override
  String get requestsViewReceived => 'المنتهية';

  @override
  String get requestsViewClosed => 'المرفوضة والملغاة';

  @override
  String get requestsViewArchived => 'المؤرشفة';

  @override
  String get requestsMine => 'طلباتي';

  @override
  String get requestsAll => 'الكل';

  @override
  String get requestsEmpty => 'لا توجد طلبات هنا.';

  @override
  String get requestsSearchHint => 'بحث (DEM-014، إسمنت…)';

  @override
  String get requestPendingSend => 'بانتظار الإرسال';

  @override
  String get requestNeedsCheck => 'للمراجعة';

  @override
  String requestNeededBy(String date) {
    return 'لتاريخ $date';
  }

  @override
  String get requestFormProduct => 'المادة';

  @override
  String get requestFormSearchHint => 'ابحث عن مادة';

  @override
  String get requestFormNoProduct => 'لم يتم العثور على مادة.';

  @override
  String get requestFormTopProducts => 'الأكثر طلبًا';

  @override
  String get requestFormOtherProduct => 'مادة أخرى';

  @override
  String get requestFormFreeName => 'اسم المادة';

  @override
  String get requestFormFreeNameInvalid => 'أدخل من 3 إلى 100 حرف.';

  @override
  String get requestFormQuantity => 'الكمية';

  @override
  String get requestFormUnit => 'الوحدة';

  @override
  String get requestFormZone => 'المنطقة';

  @override
  String get requestFormZoneOther => 'منطقة أخرى';

  @override
  String get requestFormNeededBy => 'لتاريخ';

  @override
  String get requestFormTomorrow => 'غدًا';

  @override
  String requestFormInDays(String days) {
    return '+ $days أيام';
  }

  @override
  String get requestFormNextWeek => 'الأسبوع القادم';

  @override
  String get requestFormOtherDate => 'تاريخ آخر';

  @override
  String get requestFormPriority => 'درجة الاستعجال';

  @override
  String get requestFormNote => 'ملاحظة (اختياري)';

  @override
  String get requestFormSend => 'إرسال';

  @override
  String get requestFormSendAnother => 'إرسال وإضافة مادة إلى الطلب';

  @override
  String get requestDetailOtherLines => 'المواد الأخرى في الطلب';

  @override
  String get requestFormPastDate => 'هذا التاريخ مضى بالفعل.';

  @override
  String get requestFormSendAnyway => 'إرسال على أي حال';

  @override
  String requestFormDuplicate(String number) {
    return 'الطلب $number مفتوح بالفعل لهذه المادة ولهذه المنطقة.';
  }

  @override
  String get requestFormSeeDuplicate => 'عرض الطلب';

  @override
  String get requestFormOtherRequest => 'إنه طلب آخر';

  @override
  String get requestSaved => 'تم حفظ الطلب. بانتظار الإرسال.';

  @override
  String get requestEditTitle => 'تصحيح الطلب';

  @override
  String get requestEditSave => 'حفظ';

  @override
  String get requestEditNothing => 'لا توجد تعديلات.';

  @override
  String get requestEditProductLocked =>
      'لا يمكن تصحيح المادة: ألغِ الطلب ثم أنشئه من جديد.';

  @override
  String get requestEditBusy =>
      'هذا الإدخال قيد الإرسال. أعد المحاولة بعد لحظة.';

  @override
  String get requestDetailHistory => 'السجل';

  @override
  String requestDetailRequestedBy(String name) {
    return 'طلبها $name';
  }

  @override
  String get requestDetailZone => 'المنطقة';

  @override
  String get requestDetailNote => 'ملاحظة';

  @override
  String get requestDetailReason => 'السبب';

  @override
  String get requestDetailReceived => 'المستلم';

  @override
  String get requestDetailRemaining => 'المتبقي';

  @override
  String get requestDetailVariance => 'الفرق';

  @override
  String requestDetailDuplicate(String number) {
    return 'قد يكون مكررًا للطلب $number';
  }

  @override
  String get requestDetailNotFound => 'لم يعد هذا الطلب على هذا الهاتف.';

  @override
  String requestDetailSavedAt(String when) {
    return 'أُدخل في $when';
  }

  @override
  String get requestZoneNone => 'غير محددة';

  @override
  String get requestActionEdit => 'تصحيح';

  @override
  String get requestActionCancel => 'إلغاء الطلب';

  @override
  String get requestCancelTitle => 'هل تريد إلغاء هذا الطلب؟';

  @override
  String get requestCancelConfirm => 'إلغاء الطلب';

  @override
  String get requestCancelKeep => 'الإبقاء على الطلب';

  @override
  String get requestReasonTitle => 'السبب';

  @override
  String get requestReasonNoteLabel => 'وضّح السبب';

  @override
  String get requestReasonNoteRequired => 'وضّح السبب (أخرى).';

  @override
  String get requestReasonRequired => 'اختر سببًا.';

  @override
  String get requestActionQueued => 'تم الحفظ. بانتظار الإرسال.';

  @override
  String get requestActionAlreadyQueued =>
      'هناك إجراء بانتظار الإرسال لهذا الطلب بالفعل.';

  @override
  String get approvalApprove => 'مصادقة';

  @override
  String get approvalReject => 'رفض';

  @override
  String get approvalAdjust => 'كمية أخرى';

  @override
  String get approvalAdjustTitle => 'المصادقة بكمية أخرى';

  @override
  String get approvalAdjustConfirm => 'المصادقة على هذه الكمية';

  @override
  String get approvalPending => 'المصادقة بانتظار الإرسال';

  @override
  String get approvalRejectTitle => 'رفض الطلب';

  @override
  String get approvalRejectConfirm => 'رفض';

  @override
  String get historyCreated => 'تم إنشاء الطلب';

  @override
  String get historyEdited => 'تم تعديل الطلب';

  @override
  String get historyApproved => 'تمت المصادقة';

  @override
  String get historyQuantityAdjusted => 'تم تعديل الكمية';

  @override
  String get historyRejected => 'تم الرفض';

  @override
  String get historyCancelled => 'تم الإلغاء';

  @override
  String get historyReceived => 'تم الاستلام';

  @override
  String historyStatusChange(String fromStatus, String toStatus) {
    return 'من $fromStatus إلى $toStatus';
  }

  @override
  String historyBy(String name) {
    return 'بواسطة $name';
  }

  @override
  String get fieldQuantity => 'الكمية';

  @override
  String get fieldZone => 'المنطقة';

  @override
  String get fieldNeededBy => 'لتاريخ';

  @override
  String get fieldPriority => 'درجة الاستعجال';

  @override
  String get fieldNote => 'ملاحظة';

  @override
  String get fieldProduct => 'المادة';

  @override
  String fieldChange(String field, String newValue, String oldValue) {
    return '$field: من $oldValue إلى $newValue';
  }

  @override
  String get fieldEmpty => 'فارغ';

  @override
  String get pendingEntityRequest => 'طلب مادة';

  @override
  String get pendingView => 'عرض';

  @override
  String get conflictTitle => 'للمراجعة';

  @override
  String get conflictIntro => 'يحتفظ الخادم بنسخته. لا يُحذف شيء قبل أن تختار.';

  @override
  String get conflictYourVersion => 'نسختك';

  @override
  String get conflictServerVersion => 'نسخة الخادم';

  @override
  String conflictFieldsInDisagreement(String fields) {
    return 'الحقول المتعارضة: $fields';
  }

  @override
  String conflictYourAction(String action) {
    return 'إجراؤك: $action';
  }

  @override
  String get conflictActionApprove => 'مصادقة';

  @override
  String get conflictActionReject => 'رفض';

  @override
  String get conflictActionCancel => 'إلغاء';

  @override
  String get conflictActionReceive => 'استلام';

  @override
  String get cashConflictActionResubmit => 'إعادة الإرسال';

  @override
  String get cashConflictActionMove => 'النقل إلى صندوق آخر';

  @override
  String get cashConflictActionConfirm => 'تأكيد';

  @override
  String get cashConflictActionDispute => 'الاعتراض';

  @override
  String get cashConflictActionRemovePhoto => 'إزالة مستند';

  @override
  String conflictServerStatus(String status) {
    return 'الحالة على الخادم: $status';
  }

  @override
  String get conflictKeepServer => 'الاحتفاظ بنسخة الخادم';

  @override
  String get conflictRedo => 'إعادة تعديلي';

  @override
  String get conflictCreateNew => 'إنشاء طلب جديد بقيمي';

  @override
  String get conflictCorrect => 'تصحيح إدخالي';

  @override
  String get conflictKeepServerTitle => 'هل تحتفظ بنسخة الخادم؟';

  @override
  String get conflictKeepServerBody =>
      'سيُحذف إدخالك من هذا الهاتف. هذا الإجراء نهائي.';

  @override
  String get conflictGone => 'لم يعد هذا الإدخال بحاجة إلى مراجعة.';

  @override
  String get deliveriesTitle => 'التسليمات';

  @override
  String get toReceiveTitle => 'للاستلام';

  @override
  String get toReceptionTitle => 'للمعاينة والقبول';

  @override
  String get homeDeliveriesTitle => 'التسليمات والاستلام';

  @override
  String get toReceiveEmpty => 'لا توجد طلبيات للاستلام.';

  @override
  String get toReceiveSearchHint => 'بحث (مورّد، مادة، DEM-014)';

  @override
  String toReceiveExpectedOn(String date) {
    return 'موعد التسليم $date';
  }

  @override
  String get toReceiveNoDate => 'موعد التسليم غير محدد';

  @override
  String toReceiveRemaining(String quantity) {
    return 'المتبقي: $quantity';
  }

  @override
  String get toReceiveWithoutRequest => 'تسليم بدون طلب';

  @override
  String get receiveFilterAll => 'الكل';

  @override
  String get receiveFilterToday => 'اليوم';

  @override
  String get receiveFilterWeek => 'هذا الأسبوع';

  @override
  String get receiveFilterLate => 'متأخرة';

  @override
  String get toReceptionEmpty => 'لا توجد طلبات للمعاينة والقبول.';

  @override
  String get toReceptionAction => 'تأكيد الاستلام';

  @override
  String receiveNowPrompt(String number) {
    return '$number تم تسليمها. هل تؤكد الاستلام الآن؟';
  }

  @override
  String get receiveNowYes => 'تأكيد الاستلام';

  @override
  String get receiveNowLater => 'لاحقًا';

  @override
  String get deliveryNewTitle => 'استلام تسليم';

  @override
  String get deliveryNoRequestTitle => 'تسليم بدون طلب';

  @override
  String get deliveryEditTitle => 'تصحيح التسليم';

  @override
  String get deliveryFormSupplier => 'المورّد';

  @override
  String get deliveryFormOtherSupplier => 'مورّد آخر';

  @override
  String get deliveryFormSupplierName => 'اسم المورّد';

  @override
  String get deliveryFormSupplierInvalid => 'أدخل من 3 إلى 100 حرف.';

  @override
  String get deliveryFormQuantity => 'الكمية المستلمة';

  @override
  String get deliveryFormDate => 'تاريخ التسليم';

  @override
  String get deliveryFormToday => 'اليوم';

  @override
  String get deliveryFormYesterday => 'أمس';

  @override
  String get deliveryFormOtherDate => 'تاريخ آخر';

  @override
  String get deliveryFormNote => 'رقم وصل التسليم (اختياري)';

  @override
  String get deliveryFormConformity => 'المطابقة';

  @override
  String get deliveryFormReserveReason => 'سبب التحفظ';

  @override
  String get deliveryFormReserveNote => 'وضّح التحفظ';

  @override
  String get deliveryFormReserveRequired => 'اختر سبب التحفظ.';

  @override
  String get deliveryFormPhotos => 'صور وصل التسليم';

  @override
  String get deliveryFormSave => 'حفظ التسليم';

  @override
  String get deliveryFormBeforeRequest => 'هذا التاريخ سابق للطلب.';

  @override
  String deliveryAnnouncePartial(String quantity) {
    return 'تسليم جزئي: سيتبقى $quantity';
  }

  @override
  String get deliveryAnnounceComplete => 'تسليم كامل';

  @override
  String deliveryAnnounceSurplus(String quantity, String percent) {
    return 'زيادة قدرها +$quantity (+$percent %)';
  }

  @override
  String deliveryDuplicateNote(String number) {
    return 'هذا الوصل مسجّل مسبقًا: $number.';
  }

  @override
  String get deliveryDuplicateSee => 'عرض التسليم';

  @override
  String get deliveryDuplicateOther => 'إنه تسليم آخر';

  @override
  String get deliverySaved => 'تم حفظ التسليم. بانتظار الإرسال.';

  @override
  String get deliveryProductLocked => 'المادة هي مادة الطلب.';

  @override
  String get deliveryProductNeeded => 'اختر المادة.';

  @override
  String get photoAdd => 'تصوير وصل التسليم';

  @override
  String get photoRetake => 'إعادة التصوير';

  @override
  String get photoKeep => 'الاحتفاظ';

  @override
  String photoMax(String max) {
    return '$max صور كحد أقصى.';
  }

  @override
  String photoCountLabel(String count) {
    return 'الصور: $count';
  }

  @override
  String get photoErrorNotImage => 'هذا الملف ليس صورة JPEG.';

  @override
  String get photoErrorTooLarge => 'هذه الصورة ثقيلة جدًا. أعد تصويرها.';

  @override
  String get photoErrorUnreadable => 'الصورة غير مقروءة. أعد تصويرها.';

  @override
  String get photoErrorNoCamera => 'لا توجد كاميرا متاحة.';

  @override
  String get photoPendingSend => 'صورة بانتظار الإرسال';

  @override
  String photoPendingSendCount(String count) {
    return 'صور بانتظار الإرسال ($count)';
  }

  @override
  String get photoUploaded => 'تم إرسالها';

  @override
  String get photoShow => 'عرض الصورة';

  @override
  String get photoHide => 'إخفاء';

  @override
  String get photoNeedsNetwork => 'يلزم اتصال بالشبكة لعرض الصورة.';

  @override
  String get photoNotFound => 'الصورة غير موجودة.';

  @override
  String photoFileProblem(String reason) {
    return 'ملف يحتاج إلى مراجعة: $reason';
  }

  @override
  String get photoAbandon => 'التخلي عن الصورة';

  @override
  String get photoAbandonBody =>
      'ستُحذف هذه الصورة من هذا الهاتف. هذا الإجراء نهائي.';

  @override
  String get deliveriesEmpty => 'لا توجد تسليمات هنا.';

  @override
  String get deliveriesSearchHint => 'بحث (LIV-006، إسمنت…)';

  @override
  String get deliveriesFilterAll => 'الكل';

  @override
  String get deliveriesFilterUnattached => 'غير مرتبطة';

  @override
  String get deliveriesFilterReserve => 'مع تحفظ';

  @override
  String get deliveriesFilterNoteMissing => 'الوصل مفقود';

  @override
  String get deliveryUnattachedBadge => 'غير مرتبطة';

  @override
  String get deliveryNoteMissingBadge => 'الوصل مفقود';

  @override
  String get deliveryDetailNotFound => 'لم يعد هذا التسليم على هذا الهاتف.';

  @override
  String get deliveryDetailQuantity => 'الكمية';

  @override
  String get deliveryDetailInRequest => 'ما يعادلها في الطلب';

  @override
  String get deliveryDetailSupplier => 'المورّد';

  @override
  String get deliveryDetailRequest => 'الطلب';

  @override
  String get deliveryDetailDate => 'تاريخ التسليم';

  @override
  String get deliveryDetailNote => 'وصل رقم';

  @override
  String get deliveryDetailReserve => 'التحفظ';

  @override
  String get deliveryDetailCancelReason => 'سبب الإلغاء';

  @override
  String get deliveryDetailUnattachedReason => 'سبب عدم الارتباط';

  @override
  String get deliveryDetailPhotos => 'صور الوصل';

  @override
  String get deliveryDetailNoPhotos => 'لا توجد صور.';

  @override
  String deliveryDetailSavedAt(String when) {
    return 'أُدخل في $when';
  }

  @override
  String get deliveryActionEdit => 'تصحيح';

  @override
  String get deliveryActionCancel => 'إلغاء التسليم';

  @override
  String get deliveryCancelTitle => 'هل تريد إلغاء هذا التسليم؟';

  @override
  String get deliveryCancelConfirm => 'إلغاء التسليم';

  @override
  String get deliveryAttachInfo =>
      'لربط هذا التسليم بطلب يلزم اتصال بالشبكة: افعل ذلك من المكتب أو عند توفر الاتصال.';

  @override
  String get unattachedNoRequestChosen => 'لم يُختر أي طلب';

  @override
  String get unattachedRequestNotOpen => 'لم يعد الطلب مفتوحًا';

  @override
  String get unattachedRequestMissing => 'الطلب غير موجود';

  @override
  String get requestDetailDeliveries => 'التسليمات';

  @override
  String get requestDetailSupplier => 'المورّد';

  @override
  String requestDetailExpected(String date) {
    return 'التسليم المتوقع في $date';
  }

  @override
  String get requestActionReceive => 'استلام تسليم';

  @override
  String get requestActionReception => 'تأكيد الاستلام';

  @override
  String get supplierCall => 'الاتصال بالمورّد';

  @override
  String get supplierCallNeedsNetwork => 'يلزم اتصال بالشبكة لعرض الرقم.';

  @override
  String get supplierCallNoNumber => 'لا يوجد رقم مسجّل لهذا المورّد.';

  @override
  String supplierCallTitle(String name) {
    return 'المورّد: $name';
  }

  @override
  String get supplierCallDial => 'اتصال';

  @override
  String get supplierCallClose => 'إغلاق';

  @override
  String get supplierCallNoApp => 'تعذّر فتح تطبيق الهاتف.';

  @override
  String get historyDeliveryRegistered => 'تم تسجيل التسليم';

  @override
  String get historyDeliveryEdited => 'تم تصحيح التسليم';

  @override
  String get historyDeliveryCancelled => 'تم إلغاء التسليم';

  @override
  String get historyDeliveryAttached => 'تم ربط التسليم';

  @override
  String get historyStatusRecomputed => 'أُعيد حساب الحالة';

  @override
  String get historyPhotoAdded => 'أُضيفت صورة';

  @override
  String get historyOrdered => 'تم الطلب لدى المورّد';

  @override
  String get fieldDeliveryDate => 'تاريخ التسليم';

  @override
  String get fieldDeliveryNote => 'وصل رقم';

  @override
  String get fieldConformity => 'المطابقة';

  @override
  String get fieldReserveReason => 'سبب التحفظ';

  @override
  String get fieldReserveNote => 'ملاحظة التحفظ';

  @override
  String get fieldOrderNumber => 'سند الطلبية';

  @override
  String get historySubStatusChanged => 'تغيّرت الحالة الفرعية';

  @override
  String get fieldSubStatus => 'الحالة الفرعية';

  @override
  String get errorSousStatutExistant =>
      'توجد حالة فرعية بنفس الاسم لهذه الحالة.';

  @override
  String get errorSousStatutUtilise =>
      'هذه الحالة الفرعية مستعملة في طلبات: عطّلها.';

  @override
  String get errorSousStatutIncompatible =>
      'هذه الحالة الفرعية لا تطابق حالة الطلب.';

  @override
  String get errorSousStatutInactif => 'هذه الحالة الفرعية معطّلة.';

  @override
  String get pendingEntityDelivery => 'تسليم';

  @override
  String get pendingEntityPhoto => 'صورة الوصل';

  @override
  String get conflictRequestNotComplete =>
      'لم يعد الطلب مكتملًا: لم تُسجَّل معاينتك وقبولك.';

  @override
  String get conflictDeliveryCancelled => 'أُلغي هذا التسليم في هذه الأثناء.';

  @override
  String get conflictDeliveryRequestClosed =>
      'تم قبول استلام الطلب مسبقًا: لا يمكن تعديل تسليماته.';

  @override
  String conflictServerDeliveryStatus(String status) {
    return 'حالة التسليم على الخادم: $status';
  }

  @override
  String conflictYourPhoto(String when) {
    return 'صورة وصل التُقطت في $when';
  }

  @override
  String get pendingPhotosTitle => 'صور بانتظار الإرسال';

  @override
  String get pendingPhotosRefused => 'رفض الخادم هذه الصورة';

  @override
  String get errorErreurTemporaire =>
      'الخادم مشغول لحظة. لم يُسجَّل شيء: أعد المحاولة.';

  @override
  String get historyUnavailableOffline => 'السجل غير متاح دون اتصال.';

  @override
  String get errorModeleExistant => 'يوجد نموذج بنفس الاسم.';

  @override
  String allDeliveredAction(String number) {
    return 'تم تسليم الكل ($number)';
  }

  @override
  String allDeliveredTitle(String number) {
    return 'تم تسليم الكل · $number';
  }

  @override
  String get allDeliveredIntro =>
      'الكميات الباقية مملوءة مسبقا: صحّح الفوارق وأزل علامة ما لم يصل. لتسجيل تحفظ، سجّل تسليم كل طلب على حدة.';

  @override
  String allDeliveredSave(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حفظ $count تسليم',
      many: 'حفظ $count تسليما',
      few: 'حفظ $count تسليمات',
      two: 'حفظ تسليمين',
      one: 'حفظ التسليم',
    );
    return '$_temp0';
  }

  @override
  String allDeliveredSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم حفظ $count تسليم. في انتظار الإرسال.',
      many: 'تم حفظ $count تسليما. في انتظار الإرسال.',
      few: 'تم حفظ $count تسليمات. في انتظار الإرسال.',
      two: 'تم حفظ تسليمين. في انتظار الإرسال.',
      one: 'تم حفظ التسليم. في انتظار الإرسال.',
    );
    return '$_temp0';
  }

  @override
  String get requestDetailOrderNumber => 'سند الطلبية';

  @override
  String get requestActionDuplicate => 'نسخ الطلب';

  @override
  String get cashBoxesTitle => 'صناديقي';

  @override
  String get cashBoxesEmpty => 'لا يوجد صندوق في الوقت الحالي.';

  @override
  String get cashBoxStatusOpen => 'مفتوح';

  @override
  String get cashBoxStatusClosed => 'مغلق';

  @override
  String get cashBoxBalanceLabel => 'الرصيد';

  @override
  String get cashBoxAvailableLabel => 'المتاح';

  @override
  String get cashMarkNegative => 'رصيد سالب';

  @override
  String get cashMarkOverdraft => 'تجاوز السحب';

  @override
  String get cashMarkLowBalance => 'رصيد منخفض';

  @override
  String get cashMarkPendingConfirmation => 'تسليم بانتظار التأكيد';

  @override
  String get cashMarkHolderDisabled => 'حساب معطَّل';

  @override
  String get cashNewExpense => 'مصروف جديد';

  @override
  String get cashExpenseStatusSubmitted => 'مرسلة';

  @override
  String get cashExpenseStatusNeedsInfo => 'بانتظار التصحيح';

  @override
  String get cashExpenseStatusApproved => 'مقبولة';

  @override
  String get cashExpenseStatusRejected => 'مرفوضة';

  @override
  String get cashExpenseStatusCancelled => 'ملغاة';

  @override
  String get cashTransferKindFunding => 'تسليم مستلم';

  @override
  String get cashTransferKindReturn => 'استرجاع';

  @override
  String get cashTransferStatusAwaitingConfirmation => 'بانتظار التأكيد';

  @override
  String get cashTransferStatusConfirmed => 'مؤكدة';

  @override
  String get cashTransferStatusDisputed => 'متنازع عليها';

  @override
  String get cashTransferStatusCancelled => 'ملغاة';

  @override
  String get cashReasonVendorWithoutReceipt => 'مورد بدون فاتورة';

  @override
  String get cashReasonPrivateTransporter => 'ناقل خاص';

  @override
  String get cashReasonReceiptLost => 'فقدان الإيصال';

  @override
  String get cashReasonPaidInHand => 'دفع يداً بيد';

  @override
  String get cashReasonEntryError => 'خطأ في الإدخال';

  @override
  String get cashReasonDuplicate => 'تكرار';

  @override
  String get cashReasonGoodsReturned => 'إرجاع البضاعة';

  @override
  String get cashReasonWrongBox => 'صندوق خاطئ';

  @override
  String get cashReasonWrongAmount => 'مبلغ خاطئ';

  @override
  String get cashReasonNothingReceived => 'لم يتم استلام أي شيء';

  @override
  String get cashReasonOther => 'أخرى';

  @override
  String get cashBoxDetailExpensesTitle => 'المصاريف';

  @override
  String get cashBoxDetailTransfersTitle => 'التسليمات والاسترجاعات';

  @override
  String get cashExpensesEmpty => 'لا توجد مصاريف.';

  @override
  String get cashTransfersEmpty => 'لا يوجد تسليم.';

  @override
  String get cashExpenseFormTitle => 'مصروف جديد';

  @override
  String get cashExpenseFormAmount => 'المبلغ';

  @override
  String get cashExpenseFormAmountInvalid =>
      'أدخل مبلغاً صحيحاً بالدينار الجزائري.';

  @override
  String get cashExpenseFormDate => 'التاريخ';

  @override
  String get cashExpenseFormCategory => 'الفئة';

  @override
  String get cashExpenseFormCategoryRequired => 'اختر فئة.';

  @override
  String get cashExpenseFormBeneficiary => 'المستفيد';

  @override
  String get cashExpenseFormBeneficiaryRequired =>
      'أدخل الشخص الذي تم الدفع له.';

  @override
  String get cashExpenseFormNote => 'ملاحظة';

  @override
  String get cashExpenseFormNoteRequired => 'الملاحظة إلزامية لهذه الفئة.';

  @override
  String get cashExpenseFormPhotos => 'الإثبات';

  @override
  String get cashExpenseFormTakePhoto => 'تصوير الإثبات';

  @override
  String get cashExpenseFormNoPhoto => 'بدون إثبات';

  @override
  String get cashExpenseFormNoProofReason => 'سبب عدم وجود إثبات';

  @override
  String get cashExpenseFormNoProofReasonRequired => 'أضف صورة أو اختر سبباً.';

  @override
  String get cashExpenseFormSave => 'حفظ';

  @override
  String get cashExpenseSavedPending => 'تم حفظ المصروف. في انتظار الإرسال.';

  @override
  String get cashExpensePhotoLabel => 'إثبات المصروف';

  @override
  String cashExpenseTooManyPhotos(int max) {
    return 'عدد كبير جداً من الصور (الحد الأقصى $max).';
  }

  @override
  String get cashExpenseFormEditTitle => 'تصحيح المصروف';

  @override
  String get cashExpenseActionCorrect => 'تصحيح';

  @override
  String get cashExpenseActionCancel => 'إلغاء';

  @override
  String get cashExpenseActionResubmit => 'إعادة الإرسال';

  @override
  String get cashExpenseActionAddPhoto => 'إضافة إثبات';

  @override
  String get cashExpenseCancelReasonTitle => 'سبب الإلغاء';

  @override
  String get cashExpenseCancelConfirm => 'إلغاء المصروف';

  @override
  String get cashExpenseCancelled => 'تم إلغاء المصروف. في انتظار الإرسال.';

  @override
  String get cashExpenseResubmitTitle => 'إعادة إرسال المصروف';

  @override
  String get cashExpenseResubmitHint => 'اشرح التصحيح الذي قمت به';

  @override
  String get cashExpenseResubmitRequired => 'اشرح التصحيح الذي قمت به.';

  @override
  String get cashExpenseResubmitted =>
      'تم إعادة إرسال المصروف. في انتظار الإرسال.';

  @override
  String get cashExpenseReviewNoteLabel => 'سبب مدير الأعمال';

  @override
  String get cashExpenseHolderReplyLabel => 'ردك';

  @override
  String get cashExpensePhotosTitle => 'الإثباتات';

  @override
  String get cashExpenseNoPhotos => 'لا يوجد إثبات.';

  @override
  String get cashExpenseAlreadyQueued => 'بانتظار الإرسال فعلاً.';

  @override
  String get cashExpensePhotoAdded => 'تمت إضافة الإثبات. في انتظار الإرسال.';

  @override
  String get cashNewReturn => 'استرجاع جديد';

  @override
  String get cashPaymentModeCash => 'نقدًا';

  @override
  String get cashPaymentModeCheque => 'شيك';

  @override
  String get cashPaymentModeBankTransfer => 'حوالة بنكية';

  @override
  String get cashTransferPaymentModeLabel => 'طريقة الدفع';

  @override
  String get cashTransferReferenceLabel => 'المرجع';

  @override
  String get cashTransferActionConfirm => 'تأكيد';

  @override
  String get cashTransferActionDispute => 'الطعن';

  @override
  String get cashTransferActionCancel => 'إلغاء';

  @override
  String get cashTransferConfirmed => 'تم تأكيد التغذية.';

  @override
  String get cashTransferDisputeTitle => 'سبب الطعن';

  @override
  String get cashTransferDisputeConfirm => 'الطعن';

  @override
  String get cashTransferDisputed => 'تم تسجيل الطعن. في انتظار الإرسال.';

  @override
  String get cashTransferCancelTitle => 'إلغاء الاسترجاع';

  @override
  String get cashTransferCancelHint => 'اشرح سبب الإلغاء';

  @override
  String get cashTransferCancelRequired => 'اشرح سبب الإلغاء.';

  @override
  String get cashTransferCancelled => 'تم إلغاء الاسترجاع. في انتظار الإرسال.';

  @override
  String get cashReturnFormTitle => 'استرجاع جديد';

  @override
  String get cashReturnFormPaymentModeRequired => 'اختر طريقة الدفع.';

  @override
  String get cashReturnSavedPending => 'تم تسجيل الاسترجاع. في انتظار الإرسال.';

  @override
  String get teamOnlineOnly =>
      'المساحات والعمال: يلزم اتصال بالشبكة. المناطق المعروضة محفوظة على الهاتف.';

  @override
  String get zoneWholeBlock => 'الكتلة كاملة';

  @override
  String zoneBlockCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منطقة',
      many: '$count منطقة',
      few: '$count مناطق',
      two: 'منطقتان',
      one: 'منطقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get zoneArchivedBadge => 'مؤرشفة';

  @override
  String get zoneShowMore => 'عرض المزيد';

  @override
  String get zoneAssignWorker => 'إضافة عامل';

  @override
  String get zoneNoWorker => 'لا يوجد عامل في هذه المنطقة.';

  @override
  String get taskStatusPlanned => 'قادم';

  @override
  String get taskStatusInProgress => 'قيد التنفيذ';

  @override
  String get taskStatusDone => 'منتهٍ';

  @override
  String get taskStatusAccepted => 'مُستلَم';

  @override
  String get taskStatusCancelled => 'ملغى';

  @override
  String get taskProgressAction => 'التقدّم';

  @override
  String get taskCompleteAction => 'إنهاء';

  @override
  String get taskProgressTitle => 'تقدّم العمل';

  @override
  String get taskProgressSaved => 'تم حفظ التقدّم.';

  @override
  String get taskCompleteTitle => 'إنهاء هذا العمل؟';

  @override
  String get taskCompleteBody => 'سيُسجَّل منتهياً بتاريخ اليوم.';

  @override
  String get taskCompleted => 'تم إنهاء العمل.';

  @override
  String get taskAssignTitle => 'إسناد عمل';

  @override
  String get taskWorker => 'العامل';

  @override
  String get taskTrade => 'المهنة';

  @override
  String get taskUnit => 'الوحدة';

  @override
  String get taskQuantity => 'الكمية';

  @override
  String get taskPlannedDate => 'التاريخ المقرّر';

  @override
  String get taskWorkerRequired => 'اختر عاملاً.';

  @override
  String get taskTradeRequired => 'اختر مهنة.';

  @override
  String get taskQuantityInvalid => 'أدخل كمية أكبر من 0.';

  @override
  String get taskCreated => 'تم إسناد العمل.';

  @override
  String get taskNoWorkerYet => 'لا يوجد عامل في هذه الورشة: قم بتوظيف عامل.';

  @override
  String get workersTitle => 'العمال';

  @override
  String get workersOnSite => 'في هذه الورشة';

  @override
  String get workersNone => 'لا يوجد عامل معيَّن في هذه الورشة.';

  @override
  String get workersToRecruit => 'عمال للتوظيف';

  @override
  String get workersNoneToRecruit => 'لا يوجد عامل آخر متاح.';

  @override
  String get workersSearchHint => 'بحث عن عامل';

  @override
  String get workerRecruit => 'توظيف';

  @override
  String get workerRecruited => 'تم تعيين العامل في الورشة.';

  @override
  String get workerNew => 'عامل جديد';

  @override
  String get workerFullName => 'الاسم الكامل';

  @override
  String get workerPhone => 'الهاتف (اختياري)';

  @override
  String get workerTrades => 'المهن';

  @override
  String get workerNameRequired => 'أدخل الاسم.';

  @override
  String get workerTradesRequired => 'اختر مهنة واحدة على الأقل.';

  @override
  String get workerCreated => 'تم إنشاء العامل وتعيينه في الورشة.';

  @override
  String get workerEdit => 'تعديل العامل';

  @override
  String get workerUpdated => 'تم تعديل العامل.';

  @override
  String get workerRemove => 'إزالة';

  @override
  String get workerRemoved => 'تمت إزالة العامل من الورشة.';

  @override
  String get teamSave => 'حفظ';

  @override
  String get teamNeedsNetwork => 'هذا الإجراء يتطلب اتصالاً بالشبكة.';

  @override
  String get roomTypeFloor => 'طابق';

  @override
  String get roomTypeApartment => 'شقة';

  @override
  String get roomTypeBedroom => 'غرفة';

  @override
  String get structureCreateBlock => 'إنشاء بناية (طوابق، شقق…)';

  @override
  String get structureAddChildren => 'إضافة مناطق فرعية';

  @override
  String get structureTitleBlock => 'بناية جديدة';

  @override
  String get structureTitleChildren => 'مناطق فرعية';

  @override
  String structureInside(String zone) {
    return 'داخل: $zone';
  }

  @override
  String get structureBlockName => 'اسم البناية';

  @override
  String get structureBlockHint => 'مثال: بناية أ';

  @override
  String get structureBlockRequired => 'اسم البناية إلزامي.';

  @override
  String structureLevel(int n) {
    return 'المستوى $n';
  }

  @override
  String get structureType => 'نوع المنطقة';

  @override
  String get structureCount => 'العدد';

  @override
  String get structureStartNumber => 'الرقم الأول';

  @override
  String get structureArea => 'مساحة كل منطقة (م²)';

  @override
  String get structureElevationStart => 'منسوب الأولى (م)';

  @override
  String get structureElevationStep => 'الفرق بين منطقتين (م)';

  @override
  String get structureMoreOptions => 'الأرقام والمناسيب';

  @override
  String get structureAddLevel => 'إضافة مستوى بالداخل';

  @override
  String get structureAddSibling => 'إضافة منطقة في نفس المستوى (رواق، دش…)';

  @override
  String get structureSameLevel => 'في نفس مستوى السابق';

  @override
  String get structureNewType => 'نوع منطقة جديد (رواق، دش، مراحيض…)';

  @override
  String get structureRemoveLevel => 'حذف هذا المستوى';

  @override
  String structureTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سيتم إنشاء $count منطقة',
      many: 'سيتم إنشاء $count منطقة',
      few: 'سيتم إنشاء $count مناطق',
      two: 'سيتم إنشاء منطقتين',
      one: 'سيتم إنشاء منطقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get structureTooMany =>
      'عدد المناطق كبير: 1000 كحد أقصى في المرة الواحدة.';

  @override
  String get structureInvalid => 'تحقق من الأعداد والمساحات والمناسيب.';

  @override
  String get structureSave => 'إنشاء المناطق';

  @override
  String structureCreated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم إنشاء $count منطقة',
      many: 'تم إنشاء $count منطقة',
      few: 'تم إنشاء $count مناطق',
      two: 'تم إنشاء منطقتين',
      one: 'تم إنشاء منطقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get structureAlreadyDone => 'هذه المناطق منشأة من قبل.';

  @override
  String get structureNeedsNetwork =>
      'إنشاء هيكل المناطق يتطلب اتصالاً بالشبكة.';

  @override
  String zoneChildCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منطقة فرعية',
      many: '$count منطقة فرعية',
      few: '$count مناطق فرعية',
      two: 'منطقتان فرعيتان',
      one: 'منطقة فرعية واحدة',
    );
    return '$_temp0';
  }

  @override
  String get zoneContents => 'المحتوى';

  @override
  String get zoneNoChildren => 'لا توجد مناطق فرعية بعد.';

  @override
  String get zoneOpen => 'فتح';

  @override
  String get roomTypeNew => 'نوع جديد';

  @override
  String get roomTypeNewTitle => 'نوع محل جديد';

  @override
  String get roomTypeNameFr => 'الاسم بالفرنسية';

  @override
  String get roomTypeNameAr => 'الاسم بالعربية (اختياري)';

  @override
  String get roomTypeNameRequired => 'الاسم بالفرنسية إلزامي.';

  @override
  String get roomTypeCreate => 'إنشاء النوع';

  @override
  String get errorCategorieExistante => 'توجد فئة بنفس الاسم.';

  @override
  String get errorCategorieSysteme =>
      'فئة النظام هذه لا تُعطَّل وتتطلب دائمًا شخصًا.';

  @override
  String get cashCategoriesManage => 'إدارة الفئات';

  @override
  String get cashCategoriesTitle => 'فئات المصاريف';

  @override
  String get cashCategoryNew => 'فئة جديدة';

  @override
  String get cashCategoryEditTitle => 'تعديل الفئة';

  @override
  String get cashCategoryNameFr => 'الاسم بالفرنسية';

  @override
  String get cashCategoryNameAr => 'الاسم بالعربية (اختياري)';

  @override
  String get cashCategoryRequiresPerson => 'الشخص المدفوع له إلزامي';

  @override
  String get cashCategoryRequiresNote => 'الملاحظة إلزامية';

  @override
  String get cashCategorySave => 'حفظ';

  @override
  String get cashCategoryDisable => 'تعطيل';

  @override
  String get cashCategoryEnable => 'إعادة التفعيل';

  @override
  String get cashCategoryInactive => 'معطّلة';

  @override
  String get cashCategorySystem => 'فئة النظام';

  @override
  String get cashCategoryNeedsNetwork =>
      'يلزم الاتصال بالإنترنت لإدارة الفئات.';

  @override
  String get cashCategoryNameRequired => 'الاسم إلزامي.';

  @override
  String get cashOpenButton => 'صندوق جديد';

  @override
  String get cashOpenTitle => 'فتح صندوق';

  @override
  String get cashOpenHolder => 'رئيس الورشة';

  @override
  String get cashOpenSite => 'الورشة';

  @override
  String get cashOpenAmount => 'المبلغ الأول المسلَّم';

  @override
  String get cashOpenThreshold => 'حد «الرصيد المنخفض» (اختياري)';

  @override
  String get cashOpenSubmit => 'فتح الصندوق';

  @override
  String get cashOpenNoHolder => 'لا يوجد رئيس ورشة لديه ورشة بلا صندوق مفتوح.';

  @override
  String get cashOpenClosed => 'فتح الصناديق مغلق على هذا الخادم.';

  @override
  String get cashOpenHolderRequired => 'اختر رئيس ورشة.';

  @override
  String get cashOpenSiteRequired => 'اختر ورشة.';

  @override
  String get cashOpenThresholdInvalid =>
      'أدخل حدًا صحيحًا بالدينار (0 أو أكثر).';

  @override
  String get cashOpenNeedsNetwork => 'يلزم الاتصال بالإنترنت لفتح صندوق.';

  @override
  String cashOpenDone(String box, String name) {
    return 'تم فتح الصندوق $box ($name). على الرئيس تأكيد الاستلام.';
  }

  @override
  String get roomTypeNeedsNetwork => 'إنشاء نوع محل يتطلب اتصالاً بالشبكة.';

  @override
  String get errorTypeLocalExistant => 'يوجد نوع محل بهذا الاسم مسبقا.';

  @override
  String get zoneArea => 'المساحة';

  @override
  String get zoneAreaLabel => 'المساحة (اختيارية)';

  @override
  String get zoneAreaHelp => 'بالمتر المربع، برقمين بعد الفاصلة على الأكثر.';

  @override
  String get zoneAreaInvalid =>
      'المساحة أكبر من 0، برقمين بعد الفاصلة على الأكثر.';

  @override
  String get zonePreview => 'معاينة';

  @override
  String get zoneDuplicate => 'نسخ';

  @override
  String get zoneDelete => 'حذف';

  @override
  String get zoneDuplicateTitleBlock => 'نسخ الكتلة';

  @override
  String get zoneDuplicateTitleZone => 'نسخ المنطقة';

  @override
  String get zoneDuplicateBlockName => 'اسم الكتلة الجديدة';

  @override
  String get zoneDuplicateBlockHint => 'مثال: كتلة ب';

  @override
  String get zoneDuplicateBlockRequired => 'اسم الكتلة الجديدة إلزامي.';

  @override
  String get zoneDuplicateCount => 'عدد النسخ (من 1 إلى 50)';

  @override
  String get zoneDuplicateElevation => 'منسوب النسخة (م، اختياري)';

  @override
  String get zoneDuplicateInvalid => 'تحقق من عدد النسخ ومن المنسوب.';

  @override
  String zoneDuplicateContains(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ستُنسخ معها $count منطقة فرعية.',
      many: 'ستُنسخ معها $count منطقة فرعية.',
      few: 'ستُنسخ معها $count مناطق فرعية.',
      two: 'ستُنسخ معها منطقتان فرعيتان.',
      one: 'ستُنسخ معها منطقة فرعية واحدة.',
      zero: 'لا توجد مناطق فرعية للنسخ.',
    );
    return '$_temp0';
  }

  @override
  String get zoneDuplicateSave => 'نسخ';

  @override
  String zoneDuplicated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نُسخت $count منطقة',
      many: 'نُسخت $count منطقة',
      few: 'نُسخت $count مناطق',
      two: 'نُسخت منطقتان',
      one: 'نُسخت منطقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get zoneNeedsNetwork => 'نسخ منطقة أو حذفها يتطلب اتصالاً بالشبكة.';

  @override
  String get zoneDeleteTitle => 'حذف هذه المنطقة؟';

  @override
  String zoneDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ستُحذف المنطقة ومناطقها الفرعية ($count).',
      many: 'ستُحذف المنطقة ومناطقها الفرعية ($count).',
      few: 'ستُحذف المنطقة ومناطقها الفرعية ($count).',
      two: 'ستُحذف المنطقة ومنطقتاها الفرعيتان.',
      one: 'ستُحذف المنطقة ومنطقتها الفرعية.',
      zero: 'ستُحذف المنطقة.',
    );
    return '$_temp0 ذلك ممكن ما دام العمل لم يبدأ؛ بعد ذلك يجب أرشفتها.';
  }

  @override
  String get zoneDeleted => 'تم حذف المنطقة';

  @override
  String get errorZoneUtilisee =>
      'هذه المنطقة مستعملة بالفعل (أشغال أو طلبات): قم بأرشفتها بدل حذفها.';

  @override
  String get attendanceTitle => 'تسجيل الحضور';

  @override
  String get attendancePresent => 'حاضر';

  @override
  String get attendanceAbsent => 'غائب';

  @override
  String get attendanceHalfDay => 'نصف يوم';

  @override
  String get attendanceLate => 'متأخر';

  @override
  String attendanceToday(String date) {
    return 'اليوم · $date';
  }

  @override
  String get attendancePreviousDay => 'اليوم السابق';

  @override
  String get attendanceNextDay => 'اليوم التالي';

  @override
  String attendanceDaySummary(String absent, String halfDay, String late) {
    return 'الغائبون: $absent · أنصاف الأيام: $halfDay · المتأخرون: $late';
  }

  @override
  String attendanceMonthSummary(String absent, String halfDay, String late) {
    return 'هذا الشهر — الغياب: $absent · أنصاف الأيام: $halfDay · التأخر: $late';
  }

  @override
  String get attendanceNoteAdd => 'إضافة السبب';

  @override
  String get attendanceNoteTitle => 'السبب';

  @override
  String get attendanceToCheck => 'يجب التحقق: لم يُعتمد إدخال هذا الهاتف';

  @override
  String attendanceRecordedBy(String name) {
    return 'أبلغ عنه $name';
  }

  @override
  String get attendanceEmpty =>
      'لا يوجد أشخاص في هذه الورشة. قم بالمزامنة أو عيّن العمال.';

  @override
  String get pendingEntityAttendance => 'تسجيل الحضور';

  @override
  String get zoneEdit => 'تعديل';

  @override
  String get zoneEditTitle => 'تعديل المنطقة';

  @override
  String get zoneUpdated => 'تم تعديل المنطقة.';

  @override
  String get phoneCall => 'اتصال';

  @override
  String phoneCallTooltip(String name) {
    return 'الاتصال بـ $name';
  }

  @override
  String get phoneCallNoApp => 'لا يوجد تطبيق يمكنه إجراء المكالمة.';

  @override
  String get tasksTitle => 'المهام وأشغال العمال';

  @override
  String get tasksTabTasks => 'المهام';

  @override
  String get tasksTabReport => 'أشغال كل عامل';

  @override
  String get taskNew => 'مهمة جديدة';

  @override
  String taskEditTitle(String number) {
    return 'تعديل المهمة $number';
  }

  @override
  String get taskEmpty => 'لا توجد أي مهمة.';

  @override
  String get taskNoResults => 'لا توجد مهمة تطابق التصفية.';

  @override
  String get taskFilterZone => 'المنطقة';

  @override
  String get taskFilterAllZones => 'كل المناطق';

  @override
  String get taskFilterWorker => 'العامل';

  @override
  String get taskFilterAllWorkers => 'كل العمال';

  @override
  String get taskFilterAllStatuses => 'الكل';

  @override
  String get taskFiltersReset => 'إعادة تعيين التصفية';

  @override
  String taskPlannedOn(String date) {
    return 'مبرمجة في $date';
  }

  @override
  String taskDoneOn(String date) {
    return 'انتهت في $date';
  }

  @override
  String get taskActionStart => 'بدء';

  @override
  String get taskActionAccept => 'استلام';

  @override
  String get taskActionCancel => 'إلغاء المهمة';

  @override
  String get taskActionRemove => 'إزالة العامل';

  @override
  String get taskActionStop => 'إيقاف';

  @override
  String get taskActionEdit => 'تعديل';

  @override
  String get taskLoadMore => 'عرض المزيد';

  @override
  String get taskPaid => 'مدفوعة';

  @override
  String taskPaidPartial(int value) {
    return 'مدفوعة بنسبة $value %';
  }

  @override
  String get taskInPayslip => 'مدرجة في كشف الأجر';

  @override
  String get taskZonesLabel => 'المناطق (يمكن اختيار عدة مناطق)';

  @override
  String get taskZoneLabel => 'المنطقة';

  @override
  String get taskZonesPick => 'اختر المناطق';

  @override
  String get taskZonesSearch => 'ابحث عن منطقة';

  @override
  String get taskZonesNone => 'لا توجد منطقة';

  @override
  String taskZonesChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منطقة مختارة',
      many: '$count منطقة مختارة',
      few: '$count مناطق مختارة',
      two: 'منطقتان مختارتان',
      one: 'منطقة واحدة مختارة',
    );
    return '$_temp0';
  }

  @override
  String get taskZonesRequired => 'اختر منطقة واحدة على الأقل.';

  @override
  String taskQuantityFor(String zone) {
    return 'الكمية · $zone';
  }

  @override
  String taskAreaHint(String area) {
    return 'مساحة المنطقة: $area م²';
  }

  @override
  String get taskAlreadyDone => 'الشغل منته';

  @override
  String get taskCompletedOn => 'تاريخ الانتهاء';

  @override
  String get taskNote => 'ملاحظة (اختيارية)';

  @override
  String get taskWorkerWillJoin => 'سيضاف هذا الشخص إلى هذه الورشة.';

  @override
  String get taskOtherWorkers => 'عمال آخرون';

  @override
  String get taskSiteWorkers => 'في هذه الورشة';

  @override
  String taskSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'سجلت $count مهمة.',
      many: 'سجلت $count مهمة.',
      few: 'سجلت $count مهام.',
      two: 'سجلت مهمتان.',
      one: 'سجلت مهمة واحدة.',
    );
    return '$_temp0';
  }

  @override
  String get taskUpdated => 'تم تعديل المهمة.';

  @override
  String get taskStarted => 'بدأت المهمة.';

  @override
  String get taskCompletedMsg => 'انتهت المهمة.';

  @override
  String get taskAccepted => 'تم استلام المهمة.';

  @override
  String get taskCancelled => 'ألغيت المهمة.';

  @override
  String get taskRemoved => 'أزيل العامل من المهمة.';

  @override
  String taskCompleteDateHelp(String number) {
    return 'تاريخ انتهاء المهمة $number';
  }

  @override
  String get taskAcceptTitle => 'استلام المهمة؟';

  @override
  String taskAcceptBody(String number) {
    return 'لن يمكن تعديل المهمة $number.';
  }

  @override
  String taskCancelTitle(String number) {
    return 'إلغاء المهمة $number';
  }

  @override
  String taskStopTitle(String number) {
    return 'إيقاف المهمة $number';
  }

  @override
  String get taskCancelReason => 'السبب (إجباري)';

  @override
  String taskRemoveTitle(String name) {
    return 'إزالة $name من المهمة؟';
  }

  @override
  String taskRemoveBody(String number) {
    return 'المهمة $number لم تبدأ بعد: تتم إزالة العامل من المنطقة. تبقى ظاهرة كملغاة.';
  }

  @override
  String get taskRemoveReason => 'أزيل العامل قبل البدء';

  @override
  String get taskOnlineOnly =>
      'تُقرأ المهام وتُسجَّل عند توفر الاتصال بالشبكة.';

  @override
  String get reportAllSite => 'كل الورشة';

  @override
  String get reportMonth => 'الشهر';

  @override
  String get reportHelp =>
      'تحسب فقط المهام المنتهية أو المستلمة، بتاريخ انتهائها.';

  @override
  String get reportEmpty => 'لا يوجد أي شغل منته في هذه الفترة.';

  @override
  String get reportTotal => 'مجموع الورشة في هذه الفترة';

  @override
  String get reportDone => 'المنجز';

  @override
  String reportAccepted(String value) {
    return 'منه مستلم $value';
  }

  @override
  String reportTaskZoneCount(int tasks, int zones) {
    return '$tasks مهام · $zones مناطق';
  }

  @override
  String get reportPickMonth => 'اختر الشهر';

  @override
  String get unitsTitle => 'وحدات القياس';

  @override
  String get unitsHelp =>
      'عدّل الأسماء والرموز المعروضة. رموز الوحدات والتحويلات (كيس، كغ، طن) لا تتغير.';

  @override
  String get unitsOnlineOnly => 'إدارة الوحدات تتطلب اتصالاً بالشبكة.';

  @override
  String get unitEditTitle => 'تعديل الوحدة';

  @override
  String get unitNameFr => 'الاسم (بالفرنسية)';

  @override
  String get unitNameAr => 'الاسم (بالعربية، اختياري)';

  @override
  String get unitSymbolFr => 'الرمز (بالفرنسية)';

  @override
  String get unitSymbolAr => 'الرمز (بالعربية، اختياري)';

  @override
  String get unitNameRequired => 'الاسم إلزامي.';

  @override
  String get unitSymbolRequired => 'الرمز إلزامي.';

  @override
  String get unitSaved => 'تم تعديل الوحدة.';

  @override
  String get unitActivated => 'تم تفعيل الوحدة.';

  @override
  String get unitDeactivated => 'تم تعطيل الوحدة: لم تعد مقترحة عند الإدخال.';

  @override
  String get unitInactiveBadge => 'معطّلة';

  @override
  String get errorUniteExistante => 'توجد وحدة بهذا الاسم من قبل.';

  @override
  String get attendanceMonthTitle => 'ملخص الشهر';

  @override
  String get attendancePreviousMonth => 'الشهر السابق';

  @override
  String get attendanceNextMonth => 'الشهر التالي';

  @override
  String get attendanceMonthNoMarks =>
      'لا توجد إشعارات هذا الشهر: الجميع حاضرون.';

  @override
  String get cashFollowTitle => 'متابعة الصناديق';

  @override
  String get cashFollowBoxesTab => 'الصناديق';

  @override
  String get cashFollowControlTab => 'للمراقبة';

  @override
  String get cashFollowIncludeClosed => 'إظهار الصناديق المغلقة';

  @override
  String get cashFollowEmpty => 'لا يوجد صندوق.';

  @override
  String get cashFollowNothingToControl => 'لا يوجد مصروف للمراقبة.';

  @override
  String get cashFollowMore => 'عرض المزيد';

  @override
  String cashFollowTotals(int count) {
    return 'المجموع ($count صندوق مفتوح)';
  }

  @override
  String get cashFollowReceived => 'المستلم';

  @override
  String get cashFollowSpent => 'المصروف';

  @override
  String get cashFollowReturned => 'المُرجَع';

  @override
  String get cashFollowRejected => 'المرفوض';

  @override
  String cashFollowToControl(int count) {
    return 'للمراقبة ($count)';
  }

  @override
  String get cashFollowLastOperation => 'آخر عملية';

  @override
  String get cashFollowPendingTransfers => 'التسليمات الجارية';

  @override
  String get cashFollowLedger => 'السجل';

  @override
  String get cashFollowLedgerEmpty => 'لا توجد عملية.';

  @override
  String get cashFollowBalanceAfter => 'الرصيد بعدها';

  @override
  String get cashFollowHolder => 'رئيس الورشة';

  @override
  String get cashFollowHolderReply => 'رد رئيس الورشة';

  @override
  String get cashFollowReason => 'السبب';

  @override
  String get cashFollowReviewNote => 'ملاحظة المراقبة';

  @override
  String get cashFollowApprove => 'قبول';

  @override
  String get cashFollowApproved => 'تم قبول المصروف.';

  @override
  String get cashFollowRequestInfo => 'طلب استكمال';

  @override
  String get cashFollowRequestInfoNote => 'ما الذي يجب استكماله؟';

  @override
  String get cashFollowRequestInfoDone => 'تم طلب الاستكمال.';

  @override
  String get cashFollowReject => 'رفض';

  @override
  String get cashFollowRejectIntro =>
      'يعود المبلغ إلى رصيد رئيس الورشة ويبقى مسؤولًا عنه.';

  @override
  String get cashFollowRejectDone => 'تم رفض المصروف.';

  @override
  String get cashFollowUndo => 'إلغاء المراقبة';

  @override
  String get cashFollowUndoNote => 'لماذا تلغي المراقبة؟';

  @override
  String get cashFollowUndone => 'أُلغيت المراقبة.';

  @override
  String get cashReasonUnjustified => 'غير مبرَّر';

  @override
  String get cashReasonNotAllowed => 'مصروف غير مسموح به';

  @override
  String get cashExpenseMarkLargeAmount => 'مبلغ كبير';

  @override
  String get cashExpenseMarkNoProof => 'بدون وصل';

  @override
  String get cashExpenseMarkPhotoPending => 'الصورة قيد الانتظار';

  @override
  String get cashExpenseMarkPossibleDuplicate => 'تكرار محتمل';

  @override
  String get cashExpenseMarkOld => 'قديم';

  @override
  String get cashFollowFund => 'تغذية';

  @override
  String get cashFollowFundTitle => 'تغذية الصندوق';

  @override
  String get cashFollowFundAmount => 'المبلغ المسلَّم';

  @override
  String cashFollowFundDone(String number, String amount) {
    return 'تم تسجيل التغذية $number ($amount). على الرئيس تأكيد الاستلام.';
  }

  @override
  String get cashFollowHolderDisabled => 'الرئيس معطَّل: لا يمكن تغذية صندوقه.';

  @override
  String get cashFollowObservedReturn => 'تسجيل إرجاع';

  @override
  String get cashFollowObservedReturnTitle => 'إرجاع مسجَّل';

  @override
  String get cashFollowObservedReturnNote => 'لماذا لم يتمكن الرئيس من تسجيله؟';

  @override
  String cashFollowObservedReturnDone(String number, String amount) {
    return 'تم تسجيل الإرجاع $number ($amount).';
  }

  @override
  String get cashFollowTransferDate => 'تاريخ التسليم';

  @override
  String get cashFollowTransferDateFuture =>
      'لا يمكن أن يكون التاريخ في المستقبل.';

  @override
  String get cashFollowNoteRequired => 'الملاحظة إلزامية.';

  @override
  String get cashFollowNeedsNetwork => 'يلزم اتصال بالشبكة لهذه العملية.';

  @override
  String get cashFollowThreshold => 'حد «الرصيد المنخفض»';

  @override
  String get cashFollowThresholdHelp => 'اتركه فارغًا لعدم وضع حد.';

  @override
  String get cashFollowThresholdDone => 'تم حفظ الحد.';

  @override
  String get cashFollowClose => 'إغلاق الصندوق';

  @override
  String cashFollowCloseIntro(String name) {
    return 'هل تريد إغلاق صندوق $name؟ سيصبح للقراءة فقط.';
  }

  @override
  String get cashFollowCloseBlocked => 'لا يمكن الإغلاق حاليًا:';

  @override
  String cashFollowCloseBalance(String amount) {
    return 'الرصيد المتبقي: $amount';
  }

  @override
  String cashFollowClosePending(String list) {
    return 'تحويلات قيد المعالجة: $list';
  }

  @override
  String cashFollowCloseToControl(String list) {
    return 'مصاريف بانتظار المراقبة: $list';
  }

  @override
  String get cashFollowCloseReady =>
      'لا شيء يمنع الإغلاق: الرصيد صفر ولا شيء بانتظار التأكيد أو المراقبة.';

  @override
  String get cashFollowCloseDone => 'تم إغلاق الصندوق.';

  @override
  String get cashFollowFundingCancel => 'إلغاء التغذية';

  @override
  String get cashFollowFundingCancelNote => 'لماذا تلغي هذه التغذية؟';

  @override
  String get cashFollowFundingCancelDone => 'تم إلغاء التغذية.';

  @override
  String get cashFollowReturnConfirm => 'تأكيد الاستلام';

  @override
  String get cashFollowReturnConfirmDone => 'تم تأكيد الإرجاع.';

  @override
  String get cashFollowReturnDispute => 'الطعن في الإرجاع';

  @override
  String get cashFollowReturnDisputeNote => 'لماذا تطعن في هذا الإرجاع؟';

  @override
  String get cashFollowReturnDisputeDone => 'تم الطعن في الإرجاع.';

  @override
  String get cashFollowReturnCancel => 'إلغاء الإرجاع';

  @override
  String get cashFollowReturnCancelNote => 'لماذا تلغي هذا الإرجاع؟';

  @override
  String get cashFollowReturnCancelDone => 'تم إلغاء الإرجاع.';

  @override
  String get cashAdvancesTitle => 'تسبيقات الشهر';

  @override
  String get cashAdvancesHelp =>
      'للمساعدة على تسجيل الخصم من كشف الأجور: لا يُخصم شيء تلقائيًا. التسبيقات المرفوضة تُعرض على حدة.';

  @override
  String get cashAdvancesSearch => 'بحث عن شخص';

  @override
  String get cashAdvancesEmpty => 'لا توجد تسبيقات هذا الشهر.';

  @override
  String cashAdvancesRejected(String amount) {
    return 'المرفوضة: $amount';
  }

  @override
  String get cashAdvancesTotalAll => 'مجموع الشهر';

  @override
  String get cashAdvancesPreviousMonth => 'الشهر السابق';

  @override
  String get cashAdvancesNextMonth => 'الشهر التالي';

  @override
  String get errorPrixProduitManquant =>
      'لا يوجد سعر لهذا المنتج بهذه الوحدة: أضفه في بطاقته.';

  @override
  String get errorProduitHorsCatalogue =>
      'هذا المنتج ليس في الكتالوج: اربطه به أولًا.';

  @override
  String get errorPrixModifie =>
      'تغيّر المبلغ منذ المعاينة: تحقق منه ثم أعد المحاولة.';

  @override
  String get errorIdentifiantExistant => 'اسم الدخول هذا مستعمل من قبل.';

  @override
  String get errorDernierAdministrateur => 'غير ممكن: هذا آخر مدير نشط.';

  @override
  String get errorRoleExistant => 'اسم الدور هذا مستعمل من قبل.';

  @override
  String get errorRoleVerrouille => 'لا يمكن تعديل صلاحيات دور المدير.';

  @override
  String get errorTypeLocalUtilise =>
      'نوع المحل هذا مستعمل أو مقدَّم افتراضيًا: عطّله بدل حذفه.';

  @override
  String get errorTypeOuvrageExistant => 'نوع المنشأة هذا موجود من قبل.';

  @override
  String get errorTypeOuvrageUtilise =>
      'نوع المنشأة هذا مستعمل: عطّله بدل حذفه.';

  @override
  String get errorPrixUniteExistant => 'لهذه الوحدة سعر افتراضي من قبل.';

  @override
  String get errorMetierExistant => 'هذه المهنة موجودة من قبل.';

  @override
  String get errorMetierInactif => 'هذه المهنة معطّلة.';

  @override
  String get errorTiersInactif => 'هذا الشخص معطّل.';

  @override
  String get errorOuvrierNonAffecte => 'هذا الشخص غير معيَّن في هذا الورشة.';

  @override
  String get errorMetierNonAttribue => 'هذا الشخص لا يملك هذه المهنة.';

  @override
  String get errorZoneArchivee => 'هذه المنطقة مؤرشفة.';

  @override
  String get errorTacheVerrouillee =>
      'هذه المهمة مستلمة أو ملغاة: لا يمكن تعديلها.';

  @override
  String get errorTacheDejaPayee => 'هذه المهمة مدرجة في كشف أجور.';

  @override
  String get errorPaieNonConfiguree => 'أجر هذا الشخص غير مضبوط.';

  @override
  String get errorPourcentageInvalide => 'النسبة لا تتوافق مع الحصص المدفوعة.';

  @override
  String get errorTarifManquant => 'لا يوجد سعر وحدة لهذه المهنة وهذه الوحدة.';

  @override
  String get errorFichePayee => 'كشف الأجور هذا مدفوع: لا يمكن تعديله.';

  @override
  String get errorMontantInvalide => 'الخصومات تتجاوز المبلغ المستحق.';

  @override
  String get toOrderTitle => 'للطلب';

  @override
  String get toOrderEmpty => 'لا توجد طلبات للطلب.';

  @override
  String toOrderSelected(String count) {
    return '$count محدَّد';
  }

  @override
  String get toOrderOrder => 'اطلب';

  @override
  String get toOrderSplit => 'وزّع حسب المورّد المعتاد';

  @override
  String get toOrderClear => 'إلغاء التحديد';

  @override
  String get toOrderLimit => '50 طلبًا كحد أقصى لكل طلبية.';

  @override
  String toOrderNeededBy(String date) {
    return 'الحاجة بتاريخ $date';
  }

  @override
  String get orderTitle => 'طلب شراء';

  @override
  String get orderSplitTitle => 'طلب حسب المورّد المعتاد';

  @override
  String get orderIntro =>
      'تُطلب الطلبات المحدَّدة بسند واحد لكل ورشة ولكل مورّد.';

  @override
  String get orderSupplier => 'المورّد';

  @override
  String get orderSupplierFallback => 'المورّد البديل';

  @override
  String get orderSupplierRequired => 'اختر مورّدًا.';

  @override
  String get orderSupplierLast => 'آخر مورّد استُعمل لهذه المنتجات.';

  @override
  String get orderToChoose => 'المورّد يُختار';

  @override
  String get orderDate => 'تاريخ الطلب';

  @override
  String get orderExpectedDate => 'التسليم المتوقع';

  @override
  String get orderNoDate => 'بلا تاريخ';

  @override
  String get orderExpectedBeforeOrder => 'لا يمكن أن يسبق التسليم الطلب.';

  @override
  String get orderPurchaseNumber => 'رقم السند الخارجي (اختياري)';

  @override
  String get orderNote => 'ملاحظة (اختيارية)';

  @override
  String orderPriceLabel(String unit) {
    return 'سعر الوحدة ($unit)';
  }

  @override
  String get orderPriceInvalid => 'أدخل سعرًا صحيحًا بالدينار.';

  @override
  String orderLineAmount(String amount) {
    return 'المبلغ: $amount';
  }

  @override
  String orderTotal(String amount) {
    return 'المجموع: $amount';
  }

  @override
  String orderMissingPrices(String count) {
    return '$count سطر بلا سعر';
  }

  @override
  String orderLate(String numbers) {
    return 'تسليم بعد تاريخ الحاجة: $numbers';
  }

  @override
  String orderConfirm(String count) {
    return 'اطلب $count طلب';
  }

  @override
  String orderSplitConfirm(String count) {
    return 'إنشاء $count سند';
  }

  @override
  String get orderPreviewError => 'تعذّر حساب المبالغ.';

  @override
  String get orderRemoveRefused => 'إزالة الطلبات المرفوضة';

  @override
  String get orderDoneTitle => 'السندات المنشأة';

  @override
  String orderCreated(String number, String requests) {
    return 'تم إنشاء السند $number ($requests).';
  }

  @override
  String get orderOpenPurchaseOrder => 'فتح السند';

  @override
  String get orderNeedsNetwork => 'يلزم اتصال بالشبكة للطلب.';

  @override
  String purchaseOrderTitle(String number) {
    return 'سند الطلب $number';
  }

  @override
  String get purchaseOrderSite => 'الورشة';

  @override
  String get purchaseOrderLines => 'الطلبات المطلوبة';

  @override
  String purchaseOrderTotal(String amount) {
    return 'المجموع: $amount';
  }

  @override
  String get purchaseOrderCopy => 'نسخ النص';

  @override
  String get purchaseOrderCopied => 'تم نسخ النص.';

  @override
  String get purchaseOrderWhatsapp => 'إرسال عبر واتساب';

  @override
  String purchaseOrderShareHeader(String number, String date) {
    return 'سند الطلب $number بتاريخ $date';
  }

  @override
  String purchaseOrderShareSite(String site) {
    return 'الورشة: $site';
  }

  @override
  String purchaseOrderShareLine(String product, String quantity) {
    return '- $product، الكمية: $quantity';
  }

  @override
  String purchaseOrderShareExpected(String date) {
    return 'التسليم المتوقع بتاريخ $date';
  }

  @override
  String get orderEditAction => 'تعديل الطلبية';

  @override
  String orderEditTitle(String number) {
    return 'الطلبية $number';
  }

  @override
  String get orderEditSave => 'حفظ الطلبية';

  @override
  String get orderEditDone => 'تم تعديل الطلبية';

  @override
  String get orderEditNothing => 'لم يتغير شيء.';

  @override
  String get orderEditOnline =>
      'يلزم الاتصال بالشبكة لتعديل الطلبية أو إلغائها.';

  @override
  String get orderEditPriceHint =>
      'السعر الجديد يعيد حساب مبلغ الطلبية وتسليماتها.';

  @override
  String get orderCancelAction => 'إلغاء الطلبية';

  @override
  String get orderCancelTitle => 'إلغاء الطلبية';

  @override
  String get orderCancelConfirm => 'إلغاء الطلبية';

  @override
  String get orderCancelDone =>
      'تم إلغاء الطلبية: يعود الطلب إلى حالة «تمت المصادقة».';

  @override
  String get siteFormCreateTitle => 'مشروع جديد';

  @override
  String get siteFormEditTitle => 'تعديل المشروع';

  @override
  String get siteFormCode => 'رمز المشروع';

  @override
  String get siteFormCodeHelp => 'فريد ولا يمكن تغييره لاحقا (مثال: ECO-001).';

  @override
  String get siteFormCodeSuggest => 'اقتراح رمز';

  @override
  String get siteFormCodeInvalid =>
      'من 3 إلى 30 حرفا: أحرف كبيرة وأرقام وشرطات.';

  @override
  String get siteFormName => 'اسم المشروع';

  @override
  String get siteFormNameAr => 'الاسم بالعربية (اختياري)';

  @override
  String get siteFormRequired => 'حقل إجباري.';

  @override
  String get siteFormNumberInvalid => 'رقم غير صالح.';

  @override
  String get siteFormDelayInvalid => 'عدد صحيح من الأيام، 1 على الأقل.';

  @override
  String get siteFormDelayLabel => 'الأجل (بالأيام)';

  @override
  String get siteFormOdsDate => 'تاريخ أمر الخدمة للانطلاق';

  @override
  String get siteFormNoDate => 'بدون تاريخ';

  @override
  String get siteFormLatitude => 'خط العرض';

  @override
  String get siteFormLongitude => 'خط الطول';

  @override
  String get siteFormCoordinatesTogether => 'خط العرض وخط الطول يُدخلان معا.';

  @override
  String get siteFormChoose => 'اختيار';

  @override
  String get siteFormSave => 'حفظ المشروع';

  @override
  String get siteFormCreate => 'إنشاء المشروع';

  @override
  String get siteFormCreated => 'تم إنشاء المشروع';

  @override
  String get siteFormUpdated => 'تم تعديل المشروع';

  @override
  String get siteFormOnline => 'يلزم الاتصال بالشبكة لإدارة المشاريع.';

  @override
  String get siteFormNothing => 'لم يتغير شيء.';

  @override
  String get siteFormReloaded =>
      'تم تعديل هذا المشروع في هذه الأثناء: أُعيد تحميل القيم، راجعها ثم احفظ.';

  @override
  String get siteActionEdit => 'تعديل المشروع';

  @override
  String get siteActionMembers => 'إدارة الأشخاص المعيّنين';

  @override
  String get siteActionArchive => 'أرشفة المشروع';

  @override
  String get siteActionRestore => 'استعادة المشروع';

  @override
  String siteArchiveMessage(String name) {
    return 'يصبح المشروع $name للقراءة فقط. يمكنك استعادته لاحقا.';
  }

  @override
  String get siteArchiveDone => 'تمت أرشفة المشروع';

  @override
  String get siteRestoreDone => 'تمت استعادة المشروع';

  @override
  String get siteMembersManageTitle => 'الأشخاص المعيّنون';

  @override
  String get siteMembersAdd => 'تعيين شخص';

  @override
  String get siteMembersSearch => 'البحث عن حساب';

  @override
  String get siteMembersNone => 'لا أحد معيّن.';

  @override
  String get siteMembersNoneToAdd => 'لا يوجد حساب نشط آخر للتعيين.';

  @override
  String get siteMembersRemoveTitle => 'سحب هذا الشخص؟';

  @override
  String siteMembersRemoveMessage(String name) {
    return '$name لن يرى هذا المشروع بعد الآن.';
  }

  @override
  String get siteMembersRemove => 'سحب';

  @override
  String get siteMembersAssigned => 'تم تعيين الشخص';

  @override
  String get siteMembersRemoved => 'تم سحب الشخص';

  @override
  String get siteTypesTitle => 'أنواع المشاريع';

  @override
  String get siteTypesNew => 'نوع جديد';

  @override
  String get siteTypesEditTitle => 'تعديل النوع';

  @override
  String get siteTypesNameFr => 'الاسم بالفرنسية';

  @override
  String get siteTypesNameAr => 'الاسم بالعربية (اختياري)';

  @override
  String get siteTypesNameRequired => 'الاسم إجباري.';

  @override
  String get siteTypesInactive => 'معطّل';

  @override
  String get siteTypesSystem => 'نوع أساسي';

  @override
  String get siteTypesActivate => 'إعادة التفعيل';

  @override
  String get siteTypesDeactivate => 'تعطيل';

  @override
  String get siteTypesDelete => 'حذف';

  @override
  String siteTypesDeleteMessage(String name) {
    return 'حذف النوع $name؟ يجب ألا يستعمله أي مشروع.';
  }

  @override
  String get siteTypesSaved => 'تم حفظ النوع';

  @override
  String get siteTypesDeleted => 'تم حذف النوع';

  @override
  String get siteTypesEmpty => 'لا توجد أنواع مشاريع.';

  @override
  String get catalogOnline => 'يلزم الاتصال بالشبكة لإدارة الكتالوج.';

  @override
  String get catalogProducts => 'المواد';

  @override
  String get catalogSuppliers => 'الموردون';

  @override
  String get catalogLoadMore => 'عرض المزيد';

  @override
  String get productsSearch => 'البحث عن مادة';

  @override
  String get productsAllCategories => 'كل الفئات';

  @override
  String get productsStateAll => 'الكل';

  @override
  String get productsStateActive => 'النشطة';

  @override
  String get productsStateInactive => 'المعطّلة';

  @override
  String get productsMissingPrice => 'بدون سعر';

  @override
  String get productsEmpty => 'لا توجد مواد.';

  @override
  String get productsNew => 'مادة جديدة';

  @override
  String get productsEdit => 'تعديل المادة';

  @override
  String get productsActivate => 'إعادة التفعيل';

  @override
  String get productsDeactivate => 'تعطيل';

  @override
  String get productsActivated => 'تمت إعادة تفعيل المادة';

  @override
  String get productsDeactivated => 'تم تعطيل المادة';

  @override
  String get productsInactiveBadge => 'معطّلة';

  @override
  String productPrice(String price, String unit) {
    return '$price دج / $unit';
  }

  @override
  String get productNoPrice => 'السعر مطلوب';

  @override
  String get productFormCreateTitle => 'مادة جديدة';

  @override
  String get productFormNameFr => 'الاسم بالفرنسية';

  @override
  String get productFormNameAr => 'الاسم بالعربية (اختياري)';

  @override
  String get productFormNameArHelp => 'بدون اسم عربي يظهر الاسم الفرنسي.';

  @override
  String get productFormCategory => 'الفئة';

  @override
  String get productFormUnits => 'الوحدات المسموحة';

  @override
  String get productFormDefaultUnit => 'الوحدة الافتراضية';

  @override
  String get productFormBagMass => 'كتلة الكيس (كغ)';

  @override
  String get productFormBagMassHelp =>
      '50 للإسمنت CPJ 42,5. إجبارية مع وحدة «كيس».';

  @override
  String get productFormPrices => 'الأسعار (دج)';

  @override
  String get productFormPricesHelp =>
      'الطلبية تنسخ هذا السعر؛ تغييره هنا لا يعدّل أي طلبية قائمة.';

  @override
  String productFormPriceFor(String unit) {
    return 'السعر بوحدة $unit';
  }

  @override
  String productFormPriceConverted(String units) {
    return 'يُحوَّل تلقائيا إلى: $units.';
  }

  @override
  String get productFormNameRequired => 'اسم المادة إجباري.';

  @override
  String get productFormUnitsRequired => 'اختر وحدة واحدة على الأقل.';

  @override
  String get productFormDefaultRequired => 'اختر الوحدة الافتراضية.';

  @override
  String get productFormPriceRequired => 'أدخل السعر.';

  @override
  String get productFormPriceInvalid =>
      'سعر غير صالح (رقمان عشريان على الأكثر، أكبر من 0).';

  @override
  String get productFormBagMassInvalid =>
      'يجب أن تكون كتلة الكيس أكبر من 0 (ثلاثة أرقام عشرية على الأكثر).';

  @override
  String get productFormSave => 'حفظ المادة';

  @override
  String get productFormCreate => 'إنشاء المادة';

  @override
  String get productFormCreated => 'تم إنشاء المادة';

  @override
  String get productFormUpdated => 'تم تعديل المادة';

  @override
  String get productFormReloaded =>
      'تم تعديل هذه المادة في هذه الأثناء: أُعيد تحميل القيم، راجعها ثم احفظ.';

  @override
  String get productFormBagMassChangeTitle => 'تغيير كتلة الكيس؟';

  @override
  String productFormBagMassChangeMessage(String mass) {
    return 'الكميات المدخلة لا تتغير. تُعاد حسابات تحويل الكيس والكغ والطن للطلبات المفتوحة بالكتلة الجديدة ($mass كغ) ويحتفظ السجل بالقيمة القديمة.';
  }

  @override
  String get productFormBagMassChangeConfirm => 'تغيير الكتلة';

  @override
  String get suppliersSearch => 'البحث عن مورد';

  @override
  String get suppliersEmpty => 'لا يوجد موردون.';

  @override
  String get suppliersNew => 'مورد جديد';

  @override
  String get suppliersEdit => 'تعديل المورد';

  @override
  String get suppliersActivated => 'تمت إعادة تفعيل المورد';

  @override
  String get suppliersDeactivated => 'تم تعطيل المورد';

  @override
  String supplierProductsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مواد',
      one: 'مادة واحدة',
      zero: 'لا مواد',
    );
    return '$_temp0';
  }

  @override
  String get supplierFormName => 'اسم المورد';

  @override
  String get supplierFormPhone => 'الهاتف (اختياري)';

  @override
  String get supplierFormPhoneHelp =>
      'الصيغة الجزائرية: 05 أو 06 أو 07 متبوعة بـ 8 أرقام.';

  @override
  String get supplierFormProducts => 'المواد الموردة (اختياري)';

  @override
  String get supplierFormChooseProducts => 'اختيار المواد';

  @override
  String get supplierFormSearchProducts => 'البحث في المواد';

  @override
  String get supplierFormNameRequired => 'اسم المورد إجباري.';

  @override
  String get supplierFormPhoneInvalid =>
      'رقم غير صالح: 05 أو 06 أو 07 متبوعة بـ 8 أرقام.';

  @override
  String get supplierFormCreated => 'تم إنشاء المورد';

  @override
  String get supplierFormUpdated => 'تم تعديل المورد';

  @override
  String get supplierFormReloaded =>
      'تم تعديل هذا المورد في هذه الأثناء: أُعيد تحميل القيم، راجعها ثم احفظ.';

  @override
  String get supplierFormSave => 'حفظ المورد';

  @override
  String get supplierFormCreate => 'إنشاء المورد';

  @override
  String get supplierFormDone => 'تم';
}
