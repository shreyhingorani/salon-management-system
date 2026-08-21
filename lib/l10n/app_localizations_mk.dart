// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Macedonian (`mk`).
class AppLocalizationsMk extends AppLocalizations {
  AppLocalizationsMk([String locale = 'mk']) : super(locale);

  @override
  String get commonCancel => 'Откажи';

  @override
  String get commonSave => 'Зачувај';

  @override
  String get commonOk => 'ОК';

  @override
  String get commonDelete => 'Избриши';

  @override
  String get commonSend => 'Испрати';

  @override
  String get commonSignOut => 'Одјави се';

  @override
  String get commonTotal => 'Вкупно';

  @override
  String get commonNotSet => 'Не е поставено';

  @override
  String get commonNotAvailable => 'Н/А';

  @override
  String get commonUnknownCustomer => 'Непознат клиент';

  @override
  String get statusPending => 'На чекање';

  @override
  String get statusRescheduling => 'Презакажување';

  @override
  String get statusCompleted => 'Завршено';

  @override
  String get statusAbsent => 'Отсутен';

  @override
  String get statusCancelled => 'Откажано';

  @override
  String get statusRejected => 'Одбиено';

  @override
  String get actionApprove => 'Одобри';

  @override
  String get actionReject => 'Одбиј';

  @override
  String get actionComplete => 'Заврши';

  @override
  String get actionReschedule => 'Презакажи';

  @override
  String get weekdayMonShort => 'Пон';

  @override
  String get weekdayTueShort => 'Втор';

  @override
  String get weekdayWedShort => 'Сре';

  @override
  String get weekdayThuShort => 'Чет';

  @override
  String get weekdayFriShort => 'Пет';

  @override
  String get weekdaySatShort => 'Саб';

  @override
  String get weekdaySunShort => 'Нед';

  @override
  String get weekdayMonday => 'Понеделник';

  @override
  String get weekdayTuesday => 'Вторник';

  @override
  String get weekdayWednesday => 'Среда';

  @override
  String get weekdayThursday => 'Четврток';

  @override
  String get weekdayFriday => 'Петок';

  @override
  String get weekdaySaturday => 'Сабота';

  @override
  String get weekdaySunday => 'Неделник';

  @override
  String get brandName => 'Mon Chérie';

  @override
  String get brandTagline => 'ЛУКСУЗЕН САЛОН ЗА УБОВИНА';

  @override
  String get welcomeTagline => 'УБОВИНА И ВЕЛНЕС';

  @override
  String get welcomeTitle => 'Добредојдовте во Mon Chérie';

  @override
  String get welcomeSubtitle => 'Закажете термин во салонот со леснотија, откријте ги нашите услуги и препуштете ни го останатото.';

  @override
  String get welcomeGetStarted => 'Започни';

  @override
  String get authGoogleSignInFailed => 'Најавата преку Google не успеа. Ве молиме обидете се повторно.';

  @override
  String authGenericError(String error) {
    return 'Нешто тргна наопаку: $error';
  }

  @override
  String authWaitBeforePasswordReset(int seconds) {
    return 'Ве молиме почекајте $seconds секунди пред да побарате нов е-пошта за ресетирање лозинка.';
  }

  @override
  String get authEnterEmailFirst => 'Ве молиме прво внесете ја вашата е-пошта.';

  @override
  String get authEnterValidEmailPeriod => 'Внесете важечка е-пошта.';

  @override
  String get authAccountNotFoundTitle => 'Сметката не е пронајдена';

  @override
  String get authAccountNotFoundMessage => 'Нема регистрирана сметка со оваа е-пошта.';

  @override
  String get authPasswordResetTitle => 'Ресетирање лозинка';

  @override
  String get authPasswordResetMessage => 'Врската за ресетирање лозинка е испратена на вашата е-пошта.';

  @override
  String get authFixFollowing => 'Поправете го следново';

  @override
  String authValidationBullet(String message) {
    return '• $message';
  }

  @override
  String get authNameRequired => 'Името е задолжително';

  @override
  String get authNameTooLong => 'Името е премногу долго';

  @override
  String get authEmailRequired => 'Е-поштата е задолжителна';

  @override
  String get authEnterValidEmail => 'Внесете важечка е-пошта';

  @override
  String get authPasswordRequired => 'Лозинката е задолжителна';

  @override
  String get authPasswordTooShort => 'Лозинката мора да има најмалку 6 карактери';

  @override
  String get authErrorEmailInUse => 'Е-поштата веќе се користи';

  @override
  String get authErrorInvalidEmail => 'Неважечка е-пошта';

  @override
  String get authErrorWeakPassword => 'Лозинката е премногу слаба';

  @override
  String get authErrorUserNotFound => 'Нема пронајдено сметка со оваа е-пошта';

  @override
  String get authErrorWrongPassword => 'Погрешна лозинка';

  @override
  String get authErrorUserDisabled => 'Оваа сметка е оневозможена';

  @override
  String get authErrorInvalidCredential => 'Неважечка е-пошта или лозинка';

  @override
  String get authErrorGeneric => 'Нешто тргна наопаку. Обидете се повторно.';

  @override
  String get authVerifyYourEmailTitle => 'Верификувајте ја вашата е-пошта';

  @override
  String get authVerificationSentMessage => 'Испративме е-пошта за верификација на вашата адреса.\n\nВе молиме верификувајте ја вашата е-пошта пред да се најавите.\n\nДоколку не ја добиете пораката за неколку минути, проверете ги папките за Спам или Непосакувана пошта.';

  @override
  String get authEmailNotVerifiedTitle => 'Е-поштата не е верификувана';

  @override
  String get authEmailNotVerifiedMessage => 'Вашата е-пошта сè уште не е верификувана.\n\nВе молиме верификувајте ја вашата е-пошта пред да се најавите.\n\nДоколку не можете да ја најдете пораката, проверете во Спам или побарајте нова е-пошта за верификација.';

  @override
  String authWaitBeforeVerificationEmail(int seconds) {
    return 'Ве молиме почекајте $seconds секунди пред да побарате нова е-пошта за верификација.';
  }

  @override
  String get authResendEmail => 'Препрати е-пошта';

  @override
  String get authTooManyAttempts => 'Премногу неуспешни обиди за најава.\nВе молиме почекајте 30 секунди пред да обидете повторно.';

  @override
  String get authSignIn => 'Најава';

  @override
  String get authSignUp => 'Регистрација';

  @override
  String get authEnterYourName => 'Внесете го вашето име';

  @override
  String get authEmailLabel => 'Е-пошта';

  @override
  String get authChooseAPassword => 'Изберете лозинка';

  @override
  String get authPasswordLabel => 'Лозинка';

  @override
  String get authForgotPassword => 'Заборавена лозинка?';

  @override
  String get authContinueWithGoogle => 'Продолжи со Google';

  @override
  String get verifyEmailStillNotVerifiedTitle => 'Е-поштата сè уште не е верификувана';

  @override
  String get verifyEmailStillNotVerifiedMessage => 'Не можевме да потврдиме дека вашата е-пошта е верификувана.\n\nВе молиме отворете ја е-поштата за верификација и прво притиснете на врската.\n\nПотоа, вратете се тука и притиснете \"Верификував\" повторно.';

  @override
  String verifyEmailLinkMessage(String email) {
    return 'Испративме врска за верификација на $email.\n\nВе молиме верификувајте ја вашата е-пошта, а потоа притиснете \"Верификував\" подолу.\n\nДоколку не ја гледате, проверете во Спам.';
  }

  @override
  String get verifyEmailIveVerified => 'Верификував';

  @override
  String verifyEmailResendIn(int seconds) {
    return 'Препрати за $seconds с';
  }

  @override
  String get notifPermRequestFailedSnack => 'Не можевме да побараме пристап за известувања. Можете да го овозможите подоцна во поставките.';

  @override
  String get notifPermTitle => 'Останете информирани';

  @override
  String get notifPermSubtitle => 'Добивајте инстант известувања за вашите термини за да не пропуштите важна промена.';

  @override
  String get notifPermFeatureApprovedTitle => 'Терминот е одобрен';

  @override
  String get notifPermFeatureApprovedSubtitle => 'Ќе ве известиме штом вашиот термин ќе биде потврден.';

  @override
  String get notifPermFeatureRescheduleTitle => 'Барања за презакажување';

  @override
  String get notifPermFeatureRescheduleSubtitle => 'Бидете први што ќе дознаете доколку има промена во распоредот.';

  @override
  String get notifPermFeatureRemindersTitle => 'Потсетници';

  @override
  String get notifPermFeatureRemindersSubtitle => 'Ќе ве потсетиме пред вашиот термин за да бидете подготвени.';

  @override
  String get notifPermAllowButton => 'Овозможи известувања';

  @override
  String get notifPermMaybeLater => 'Можеби подоцна';

  @override
  String get notifPermPrivacyNote => 'Испраќаме известувања само за вашите термини.';

  @override
  String get mainServiceLabel => 'Услуга';

  @override
  String get mainAlreadyHaveAppointmentTitle => 'Веќе имате закажано термин';

  @override
  String get mainAlreadyHaveAppointmentMessage => 'Веќе имате активен термин. Ве молиме завршете го или откажете го пред да закажете друг.';

  @override
  String get mainServiceAlreadyInCart => 'Услугата е веќе во кошничката';

  @override
  String get mainServiceAddedToCart => 'Услугата е додадена во кошничката';

  @override
  String get mainGreetingHey => 'Здраво';

  @override
  String get mainOurServices => 'Наши услуги';

  @override
  String get mainFindUsHere => 'Најдете нè тука';

  @override
  String get mainBookAppointmentOnline => 'Закажете термин онлајн';

  @override
  String mainOpenLabel(String time) {
    return 'Отворено: $time';
  }

  @override
  String mainCloseLabel(String time) {
    return 'Затворено: $time';
  }

  @override
  String get mainGalleryTitle => 'Поглед од внатре';

  @override
  String get adminSalonGallery => 'Галерија на салонот';

  @override
  String get adminGalleryInstructions => 'Додадете точно 3 фотографии за да го прикажете вашиот салон. Допрете на слот за да додадете или замените фотографија.';

  @override
  String get adminGalleryUploadFailed => 'Не можевме да ја прикачиме фотографијата. Обидете се повторно.';

  @override
  String get mainBookYourAppointment => 'Закажи термин';

  @override
  String get mainPopularServices => 'Популарни услуги';

  @override
  String get mainExploreAllServices => 'Разгледајте ги сите услуги';

  @override
  String get cartPenaltySuspendMessage => 'Откажувањето на овој термин привремено ќе ја суспендира вашата можност за правење нови резервации.';

  @override
  String get cartPenaltyWarnMessage => 'Откажувањето на овој термин може да влијае на статусот на вашата сметка. Чести доцни откажувања може да доведат до привремена суспензија.';

  @override
  String get cartCancelAppointmentTitle => 'Откажи го терминот?';

  @override
  String get cartKeepBooking => 'Задржи ја резервацијата';

  @override
  String get cartConfirmCancellation => 'Потврди откажување';

  @override
  String get cartTitle => 'Кошничка';

  @override
  String get cartSubmitNewTime => 'Испрати ново време';

  @override
  String get cartSendRequest => 'Испрати барање';

  @override
  String get cartEmptyPlaceholder => 'Хммм....';

  @override
  String get cartReschedulingRequiredTitle => 'Потребно е презакажување';

  @override
  String get cartMessageFromSalon => 'Порака од салонот:';

  @override
  String get cartSalonRequestedNewTime => 'Салонот побара ново време за терминот.';

  @override
  String get cartChooseNewDateTime => 'Ве молиме изберете нов датум и време подолу.';

  @override
  String get cartAppointmentApproved => 'Вашиот термин е одобрен!';

  @override
  String get cartSelectedItems => 'Избрани ставки';

  @override
  String get cartErrorCalculatingTotal => 'Грешка при пресметување на вкупната сума';

  @override
  String get cartDateLabel => 'Датум';

  @override
  String get cartSelectDate => 'Избери датум';

  @override
  String get cartTimeLabel => 'Време';

  @override
  String get cartSelectTime => 'Избери време';

  @override
  String get cartSelectBothDateTime => 'Ве молиме изберете и датум и време';

  @override
  String get cartNewTimeSentForApproval => 'Вашето ново време за терминот е испратено на одобрување.';

  @override
  String get cartConfirm => 'Потврди';

  @override
  String get cartAppointmentCancelledSuccess => 'Терминот е успешно откажан.';

  @override
  String get cartBookingTemporarilyUnavailableTitle => 'Закажувањето е привремено недостапно';

  @override
  String cartBookAgainOn(String date) {
    return 'Можете повторно да закажете на $date.';
  }

  @override
  String get cartRequestCooldownTitle => 'Почекајте';

  @override
  String cartRequestCooldownMessage(String time) {
    return 'Неодамна испративте барање за термин. Почекајте уште $time пред да испратите ново барање.';
  }

  @override
  String cartRequestTryAgainIn(String time) {
    return 'Обидете се повторно за $time';
  }

  @override
  String get guestBannerTitle => 'Прелистувате како гостин';

  @override
  String get guestBannerMessage => 'Најавете се за да резервирате термин и да добивате известувања за вашите термини.';

  @override
  String get guestBannerSignIn => 'Најави се';

  @override
  String get guestSignInTitle => 'Најавете се за да продолжите';

  @override
  String get guestSignInMessage => 'Потребна ви е сметка за да резервирате термин. Најавете се за да продолжите.';

  @override
  String get guestCartTitle => 'Најавете се за да продолжите';

  @override
  String get guestCartMessage => 'Вашата кошничка за термин е достапна откако ќе се најавите.';

  @override
  String get notificationBannerTitle => 'Бидете информирани';

  @override
  String get notificationBannerMessage => 'Бидете информирани кога вашиот термин е одобрен, презакажан или откажан.';

  @override
  String get notificationBannerButton => 'Овозможи известувања';

  @override
  String get notificationBannerMessageWeb => 'Известувањата се блокирани за оваа страница. Кликнете на иконата за катанец до адресната лента и дозволете известувања, потоа освежете ја страницата.';

  @override
  String get findUsUnableToOpenLink => 'Не може да се отвори оваа врска.';

  @override
  String get findUsBusinessHours => 'Работно време';

  @override
  String get findUsLocationNotSetTitle => 'Локацијата сè уште не е поставена';

  @override
  String get findUsLocationNotSetMessage => 'Локацијата на салонот ќе се појави тука откако ќе се конфигурира.';

  @override
  String get findUsContactNotConfigured => 'Дополнителните методи за контакт сè уште не се конфигурирани.';

  @override
  String get findUsDirectionsPlaceholder => 'Насоките ќе се појават тука откако ќе се конфигурира локацијата на салонот.';

  @override
  String get findUsTitle => 'Најдете нè тука';

  @override
  String get findUsLoadError => 'Не можевме да ги вчитаме информациите во моментов. Ве молиме обидете се повторно подоцна.';

  @override
  String get findUsPhone => 'Телефон';

  @override
  String get findUsWhatsapp => 'WhatsApp';

  @override
  String get findUsInstagram => 'Instagram';

  @override
  String get findUsFacebook => 'Facebook';

  @override
  String get findUsVisitFacebookPage => 'Посетете ја нашата Facebook страница';

  @override
  String get findUsMap => 'Мапа';

  @override
  String get findUsDirections => 'Насоки';

  @override
  String get findUsOpenInGoogleMaps => 'Отвори во Google Maps';

  @override
  String get findUsCopyAddress => 'Копирај адреса';

  @override
  String get findUsAddressCopied => 'Адресата е копирана во клипборд';

  @override
  String get findUsContact => 'Контакт';

  @override
  String get adminNotificationBannerMessage => 'Бидете во тек со нови резервации, промени и откажувања.';

  @override
  String get adminNotificationBannerMessageWeb => 'Дозволете известувања за важни новости од салонот.';

  @override
  String get adminMainSignOutTitle => 'Одјави се';

  @override
  String get adminMainSignOutConfirm => 'Дали сте сигурни дека сакате да се одјавите?';

  @override
  String get adminMainDashboardTitle => 'Админ контролна табла';

  @override
  String get adminMainDashboardSubtitle => 'Управувајте со резервации, услуги и поставки за салонот.';

  @override
  String get adminMainRequestsTitle => 'Барања';

  @override
  String get adminMainRequestsSubtitle => 'Прегледајте ги барањата од клиентите';

  @override
  String get adminMainServicesTitle => 'Услуги';

  @override
  String get adminMainServicesSubtitle => 'Управувајте со услугите на салонот';

  @override
  String get adminMainSettingsTitle => 'Поставки';

  @override
  String get adminMainSettingsSubtitle => 'Управувајте со преференците на салонот';

  @override
  String get adminMainScheduleTitle => 'Распоред';

  @override
  String get adminMainScheduleSubtitle => 'Управувајте со денешните термини';

  @override
  String get adminSelectWorkingDays => 'Изберете работни денови';

  @override
  String get adminSelectService => 'Изберете услуга';

  @override
  String get adminTapToSetLocation => 'Допрете за да поставите локација';

  @override
  String get adminLocationSelected => 'Локацијата е избрана';

  @override
  String adminEnterFieldHint(String label) {
    return 'Внесете $label';
  }

  @override
  String get adminNotAddedYet => 'Сè уште не е додадено';

  @override
  String get adminTitle => 'Админ';

  @override
  String get adminConfigNotFound => 'Администраторската конфигурација не е пронајдена.';

  @override
  String get adminNoOpeningTimeSet => 'Не е поставено време на отворање';

  @override
  String get adminNoClosingTimeSet => 'Не е поставено време на затворање';

  @override
  String adminBookingWindowDaysLabel(int days) {
    return '$days дена';
  }

  @override
  String get adminSetAdvanceBookingWindow => 'Поставете прозорец за однапред закажување';

  @override
  String get adminBusinessHours => 'Работно време';

  @override
  String get adminOpening => 'Отворање';

  @override
  String get adminClosing => 'Затворање';

  @override
  String get adminHowFarAheadCanBook => 'Колку однапред можат клиентите да закажуваат?';

  @override
  String get adminAdvanceBookingWindowDays => 'Прозорец за однапред закажување (Денови)';

  @override
  String get adminEnterNumberOfDays => 'Внесете број на денови';

  @override
  String get adminOffDays => 'Нереравни денови';

  @override
  String get adminDateAlreadyAddedTitle => 'Датумот е веќе додаден';

  @override
  String get adminDateAlreadyAddedMessage => 'Избраниот датум е веќе на листата на неработни денови.';

  @override
  String get adminNoOffDaysAdded => 'Нема додадено неработни денови — допрете за да додадете';

  @override
  String get adminTapToAddMore => 'Допрете за да додадете повеќе';

  @override
  String get adminWorkingDays => 'Работни денови';

  @override
  String get adminNoWorkingDaysSet => 'Нема поставено работни денови — допрете за да изберете';

  @override
  String get adminPopularServices => 'Популарни услуги';

  @override
  String get adminSalonLocation => 'Локација на салонот';

  @override
  String get adminContactAndSocial => 'Контакт и социјални мрежи';

  @override
  String get adminPhoneNumber => 'Телефонски број';

  @override
  String get adminWhatsappNumber => 'WhatsApp број';

  @override
  String get adminInstagram => 'Instagram';

  @override
  String get adminInstagramUsername => 'Instagram корисничко име';

  @override
  String get adminSelectSalonLocation => 'Изберете локација на салонот';

  @override
  String get servicesAlreadyActiveBookingTitle => 'Веќе имате активна резервација';

  @override
  String get servicesAlreadyActiveBookingMessage => 'Ве молиме почекајте додека да заврши или откажете ја пред да додавате нови услуги.';

  @override
  String get servicesAddCategory => 'Додај категорија';

  @override
  String get servicesRenameCategory => 'Преименувај категорија';

  @override
  String get servicesCategoryNameHint => 'Име на категорија';

  @override
  String get servicesDeleteCategoryTitle => 'Избриши категорија';

  @override
  String servicesDeleteCategoryMessage(String categoryName) {
    return 'Бришењето на \"$categoryName\" ќе ги отстрани сите услуги во неа. Оваа акција не може да се врати.';
  }

  @override
  String get servicesCategoryActions => 'Акции за категорија';

  @override
  String get servicesAddService => 'Додај услуга';

  @override
  String get servicesServiceActions => 'Акции за услуга';

  @override
  String get servicesEditService => 'Уреди услуга';

  @override
  String get servicesDeleteService => 'Избриши услуга';

  @override
  String get servicesServiceNameHint => 'Име на услугата';

  @override
  String get servicesPriceOptionalHint => 'Цена (оставете празно за опции)';

  @override
  String get servicesOptions => 'Опции';

  @override
  String get servicesAddOption => 'Додај опција';

  @override
  String get servicesOptionNameHint => 'Име на опцијата';

  @override
  String get servicesPriceHint => 'Цена';

  @override
  String servicesDeleteServiceConfirm(String itemName) {
    return 'Дали сте сигурни дека сакате да го избришете \"$itemName\"? Оваа акција не може да се врати.';
  }

  @override
  String get servicesManageServices => 'Услуги';

  @override
  String get servicesOurServices => 'Наши услуги';

  @override
  String get servicesAlreadyInCart => 'Веќе е во кошничката';

  @override
  String get servicesAddedToCart => 'Додадено во кошничката';

  @override
  String get reqListNothingToShow => 'Нема ништо за прикажување тука во моментов';

  @override
  String get reqListAppointments => 'Термини';

  @override
  String get reqListRequests => 'Барања';

  @override
  String get reqListScheduled => 'Закажани';

  @override
  String get reqListRecords => 'Записи';

  @override
  String get reqListNoAppointmentsYet => 'Сè уште нема термини';

  @override
  String get reqListNoRequests => 'Нема барања';

  @override
  String get reqListNoScheduledAppointments => 'Нема закажани термини';

  @override
  String get reqListNoRecordsFound => 'Не се пронајдени записи';

  @override
  String get reqListRequestedServices => 'Побарани услуги';

  @override
  String get reqListRejectAppointmentTitle => 'Одбиј го терминот?';

  @override
  String get reqListRejectAppointmentConfirm => 'Дали сте сигурни дека сакате да го одбиете овој термин? Оваа акција не може да се врати.';

  @override
  String get reqListWantToRescheduleTitle => 'Сакате да го презакажете ова барање?';

  @override
  String get reqListRescheduleHint => 'Објаснете зошто треба да се презакаже терминот и предложете алтернативни времиња.';

  @override
  String get scheduleTitle => 'Распоред';

  @override
  String get scheduleServicesLabel => 'Услуги';

  @override
  String get scheduleNoServiceDetails => 'Нема достапни детали за услугата.';

  @override
  String get scheduleSalonIsClosed => 'Салонот е затворен';

  @override
  String get scheduleScheduledHoliday => 'Закажан празник';

  @override
  String get scheduleRegularOffDay => 'Редовен неработен ден';

  @override
  String get scheduleNoAppointmentsTitle => 'Нема термини';

  @override
  String get scheduleNoAppointmentsMessage => 'Нема активни резервации за овој датум.';

  @override
  String get scheduleNow => 'СЕГА';

  @override
  String get pushAppointmentUpdateTitle => 'Ажурирање на терминот';

  @override
  String get pushAppointmentRejectedMessage => 'Вашето барање за термин не беше прифатено.';
}
