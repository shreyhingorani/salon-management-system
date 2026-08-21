import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_mk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('mk')
  ];

  /// Generic cancel button label used across dialogs
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Generic save button label used across dialogs
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Generic OK/acknowledge button label
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// Generic delete button label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// Generic send button label
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get commonSend;

  /// Sign out button/menu label
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get commonSignOut;

  /// Label preceding a total price
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get commonTotal;

  /// Placeholder shown when a value has not been configured
  ///
  /// In en, this message translates to:
  /// **'Not Set'**
  String get commonNotSet;

  /// Placeholder shown when a value is not available
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get commonNotAvailable;

  /// Fallback name when customer name is missing
  ///
  /// In en, this message translates to:
  /// **'Unknown Customer'**
  String get commonUnknownCustomer;

  /// Appointment status: pending
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// Appointment status: awaiting reschedule response
  ///
  /// In en, this message translates to:
  /// **'Rescheduling'**
  String get statusRescheduling;

  /// Appointment status: completed
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// Appointment status: customer was absent
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get statusAbsent;

  /// Appointment status: cancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// Appointment status: rejected by salon
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// Button: approve an appointment request
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get actionApprove;

  /// Button: reject an appointment request
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get actionReject;

  /// Button: mark appointment as completed
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get actionComplete;

  /// Button: reschedule an appointment
  ///
  /// In en, this message translates to:
  /// **'Reschedule'**
  String get actionReschedule;

  /// No description provided for @weekdayMonShort.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get weekdayMonShort;

  /// No description provided for @weekdayTueShort.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get weekdayTueShort;

  /// No description provided for @weekdayWedShort.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get weekdayWedShort;

  /// No description provided for @weekdayThuShort.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get weekdayThuShort;

  /// No description provided for @weekdayFriShort.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get weekdayFriShort;

  /// No description provided for @weekdaySatShort.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get weekdaySatShort;

  /// No description provided for @weekdaySunShort.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get weekdaySunShort;

  /// No description provided for @weekdayMonday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get weekdayMonday;

  /// No description provided for @weekdayTuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get weekdayTuesday;

  /// No description provided for @weekdayWednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get weekdayWednesday;

  /// No description provided for @weekdayThursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get weekdayThursday;

  /// No description provided for @weekdayFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get weekdayFriday;

  /// No description provided for @weekdaySaturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get weekdaySaturday;

  /// No description provided for @weekdaySunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get weekdaySunday;

  /// App / salon brand name
  ///
  /// In en, this message translates to:
  /// **'Mon Chérie'**
  String get brandName;

  /// Tagline shown under brand name on sign-in screen
  ///
  /// In en, this message translates to:
  /// **'LUXURY BEAUTY SALON'**
  String get brandTagline;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'BEAUTY & WELLNESS'**
  String get welcomeTagline;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Mon Chérie'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Book salon appointments effortlessly, discover our services, and let us take care of the rest.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get welcomeGetStarted;

  /// No description provided for @authGoogleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google sign-in failed. Please try again.'**
  String get authGoogleSignInFailed;

  /// Generic error message with technical detail appended
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String authGenericError(String error);

  /// No description provided for @authWaitBeforePasswordReset.
  ///
  /// In en, this message translates to:
  /// **'Please wait {seconds} seconds before requesting another password reset email.'**
  String authWaitBeforePasswordReset(int seconds);

  /// No description provided for @authEnterEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email address first.'**
  String get authEnterEmailFirst;

  /// Shown as a standalone validation error (with period)
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get authEnterValidEmailPeriod;

  /// No description provided for @authAccountNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Account Not Found'**
  String get authAccountNotFoundTitle;

  /// No description provided for @authAccountNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'No account is registered with this email address.'**
  String get authAccountNotFoundMessage;

  /// No description provided for @authPasswordResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Password Reset'**
  String get authPasswordResetTitle;

  /// No description provided for @authPasswordResetMessage.
  ///
  /// In en, this message translates to:
  /// **'A password reset link has been sent to your email address.'**
  String get authPasswordResetMessage;

  /// Header shown above a list of form validation errors
  ///
  /// In en, this message translates to:
  /// **'Fix the following'**
  String get authFixFollowing;

  /// One bulleted validation error line
  ///
  /// In en, this message translates to:
  /// **'• {message}'**
  String authValidationBullet(String message);

  /// No description provided for @authNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get authNameRequired;

  /// No description provided for @authNameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name is too long'**
  String get authNameTooLong;

  /// No description provided for @authEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get authEmailRequired;

  /// Inline field validation error (no trailing period)
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get authEnterValidEmail;

  /// No description provided for @authPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get authPasswordRequired;

  /// No description provided for @authPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get authPasswordTooShort;

  /// No description provided for @authErrorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'Email is already in use'**
  String get authErrorEmailInUse;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found with this email'**
  String get authErrorUserNotFound;

  /// No description provided for @authErrorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get authErrorWrongPassword;

  /// No description provided for @authErrorUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled'**
  String get authErrorUserDisabled;

  /// No description provided for @authErrorInvalidCredential.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password'**
  String get authErrorInvalidCredential;

  /// No description provided for @authErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get authErrorGeneric;

  /// Dialog/screen title used both after signup and on the standalone verify-email screen
  ///
  /// In en, this message translates to:
  /// **'Verify Your Email'**
  String get authVerifyYourEmailTitle;

  /// No description provided for @authVerificationSentMessage.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a verification email to your email address.\n\nPlease verify your email before signing in.\n\nIf you don\'t receive the email within a few minutes, check your Spam or Junk folder.'**
  String get authVerificationSentMessage;

  /// No description provided for @authEmailNotVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Email Not Verified'**
  String get authEmailNotVerifiedTitle;

  /// No description provided for @authEmailNotVerifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your email address hasn\'t been verified yet.\n\nPlease verify your email before signing in.\n\nIf you can\'t find the verification email, check your Spam or Junk folder or request a new verification email.'**
  String get authEmailNotVerifiedMessage;

  /// No description provided for @authWaitBeforeVerificationEmail.
  ///
  /// In en, this message translates to:
  /// **'Please wait {seconds} seconds before requesting another verification email.'**
  String authWaitBeforeVerificationEmail(int seconds);

  /// Button to resend the verification email
  ///
  /// In en, this message translates to:
  /// **'Resend Email'**
  String get authResendEmail;

  /// No description provided for @authTooManyAttempts.
  ///
  /// In en, this message translates to:
  /// **'Too many failed sign-in attempts.\nPlease wait 30 seconds before trying again.'**
  String get authTooManyAttempts;

  /// Tab/toggle label for sign-in mode
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get authSignIn;

  /// Tab/toggle label for sign-up mode
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get authSignUp;

  /// Name field hint text
  ///
  /// In en, this message translates to:
  /// **'Enter Your Name'**
  String get authEnterYourName;

  /// Email field hint text
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmailLabel;

  /// Password field hint text shown during sign-up
  ///
  /// In en, this message translates to:
  /// **'Choose A Password'**
  String get authChooseAPassword;

  /// Password field hint text shown during sign-in
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get authForgotPassword;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @verifyEmailStillNotVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Email Still Not Verified'**
  String get verifyEmailStillNotVerifiedTitle;

  /// No description provided for @verifyEmailStillNotVerifiedMessage.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm that your email has been verified yet.\n\nPlease open the verification email and tap the verification link first.\n\nAfter that, return here and tap \"I\'ve Verified\" again.'**
  String get verifyEmailStillNotVerifiedMessage;

  /// No description provided for @verifyEmailLinkMessage.
  ///
  /// In en, this message translates to:
  /// **'We\'ve sent a verification link to {email}.\n\nPlease verify your email, then tap \"I\'ve Verified\" below.\n\nIf you don\'t see it, check your Spam or Junk folder.'**
  String verifyEmailLinkMessage(String email);

  /// Button confirming the user has completed email verification
  ///
  /// In en, this message translates to:
  /// **'I\'ve Verified'**
  String get verifyEmailIveVerified;

  /// Countdown shown on the resend button while it is disabled
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds} s'**
  String verifyEmailResendIn(int seconds);

  /// No description provided for @notifPermRequestFailedSnack.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t request notification access. You can enable it later in settings.'**
  String get notifPermRequestFailedSnack;

  /// No description provided for @notifPermTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay in the Loop'**
  String get notifPermTitle;

  /// No description provided for @notifPermSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get notified instantly about your appointments so you never miss an important update.'**
  String get notifPermSubtitle;

  /// No description provided for @notifPermFeatureApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment Approved'**
  String get notifPermFeatureApprovedTitle;

  /// No description provided for @notifPermFeatureApprovedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll let you know as soon as your appointment is confirmed.'**
  String get notifPermFeatureApprovedSubtitle;

  /// No description provided for @notifPermFeatureRescheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Reschedule Requests'**
  String get notifPermFeatureRescheduleTitle;

  /// No description provided for @notifPermFeatureRescheduleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Be the first to know if there\'s a change in your schedule.'**
  String get notifPermFeatureRescheduleSubtitle;

  /// No description provided for @notifPermFeatureRemindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notifPermFeatureRemindersTitle;

  /// No description provided for @notifPermFeatureRemindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll remind you before your appointment so you\'re all set.'**
  String get notifPermFeatureRemindersSubtitle;

  /// No description provided for @notifPermAllowButton.
  ///
  /// In en, this message translates to:
  /// **'Allow Notifications'**
  String get notifPermAllowButton;

  /// No description provided for @notifPermMaybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get notifPermMaybeLater;

  /// No description provided for @notifPermPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'We only send notifications about your appointments.'**
  String get notifPermPrivacyNote;

  /// Small label shown above a service name
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get mainServiceLabel;

  /// No description provided for @mainAlreadyHaveAppointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'You Already Have an Appointment'**
  String get mainAlreadyHaveAppointmentTitle;

  /// No description provided for @mainAlreadyHaveAppointmentMessage.
  ///
  /// In en, this message translates to:
  /// **'You already have an active appointment. Please complete or cancel it before booking another.'**
  String get mainAlreadyHaveAppointmentMessage;

  /// No description provided for @mainServiceAlreadyInCart.
  ///
  /// In en, this message translates to:
  /// **'Service already in cart'**
  String get mainServiceAlreadyInCart;

  /// No description provided for @mainServiceAddedToCart.
  ///
  /// In en, this message translates to:
  /// **'Service added to cart'**
  String get mainServiceAddedToCart;

  /// Informal greeting prefix shown before the customer's name
  ///
  /// In en, this message translates to:
  /// **'Hey'**
  String get mainGreetingHey;

  /// No description provided for @mainOurServices.
  ///
  /// In en, this message translates to:
  /// **'Our Services'**
  String get mainOurServices;

  /// No description provided for @mainFindUsHere.
  ///
  /// In en, this message translates to:
  /// **'Find Us Here'**
  String get mainFindUsHere;

  /// No description provided for @mainBookAppointmentOnline.
  ///
  /// In en, this message translates to:
  /// **'Book an appointment online'**
  String get mainBookAppointmentOnline;

  /// No description provided for @mainOpenLabel.
  ///
  /// In en, this message translates to:
  /// **'Open: {time}'**
  String mainOpenLabel(String time);

  /// No description provided for @mainCloseLabel.
  ///
  /// In en, this message translates to:
  /// **'Close: {time}'**
  String mainCloseLabel(String time);

  /// No description provided for @mainGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'A Peek Inside'**
  String get mainGalleryTitle;

  /// No description provided for @adminSalonGallery.
  ///
  /// In en, this message translates to:
  /// **'Salon Gallery'**
  String get adminSalonGallery;

  /// No description provided for @adminGalleryInstructions.
  ///
  /// In en, this message translates to:
  /// **'Add exactly 3 photos to showcase your salon. Tap a slot to add or replace a photo.'**
  String get adminGalleryInstructions;

  /// No description provided for @adminGalleryUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t upload the photo. Please try again.'**
  String get adminGalleryUploadFailed;

  /// No description provided for @mainBookYourAppointment.
  ///
  /// In en, this message translates to:
  /// **'Book Your Appointment'**
  String get mainBookYourAppointment;

  /// No description provided for @mainPopularServices.
  ///
  /// In en, this message translates to:
  /// **'Popular Services'**
  String get mainPopularServices;

  /// No description provided for @mainExploreAllServices.
  ///
  /// In en, this message translates to:
  /// **'Explore all services'**
  String get mainExploreAllServices;

  /// No description provided for @cartPenaltySuspendMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancelling this appointment will temporarily suspend your ability to make new bookings.'**
  String get cartPenaltySuspendMessage;

  /// No description provided for @cartPenaltyWarnMessage.
  ///
  /// In en, this message translates to:
  /// **'Cancelling this appointment may affect your account standing. Repeated late cancellations can lead to a temporary booking suspension.'**
  String get cartPenaltyWarnMessage;

  /// No description provided for @cartCancelAppointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Appointment?'**
  String get cartCancelAppointmentTitle;

  /// No description provided for @cartKeepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep Booking'**
  String get cartKeepBooking;

  /// No description provided for @cartConfirmCancellation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Cancellation'**
  String get cartConfirmCancellation;

  /// App bar title for the cart screen
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cartTitle;

  /// No description provided for @cartSubmitNewTime.
  ///
  /// In en, this message translates to:
  /// **'Submit New Time'**
  String get cartSubmitNewTime;

  /// No description provided for @cartSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get cartSendRequest;

  /// Playful empty-state text shown when the cart has no items
  ///
  /// In en, this message translates to:
  /// **'Uhm....'**
  String get cartEmptyPlaceholder;

  /// No description provided for @cartReschedulingRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Rescheduling Required'**
  String get cartReschedulingRequiredTitle;

  /// No description provided for @cartMessageFromSalon.
  ///
  /// In en, this message translates to:
  /// **'Message from salon:'**
  String get cartMessageFromSalon;

  /// No description provided for @cartSalonRequestedNewTime.
  ///
  /// In en, this message translates to:
  /// **'The salon has requested a new appointment time.'**
  String get cartSalonRequestedNewTime;

  /// No description provided for @cartChooseNewDateTime.
  ///
  /// In en, this message translates to:
  /// **'Please choose a new date and time below.'**
  String get cartChooseNewDateTime;

  /// No description provided for @cartAppointmentApproved.
  ///
  /// In en, this message translates to:
  /// **'Your appointment has been approved!'**
  String get cartAppointmentApproved;

  /// No description provided for @cartSelectedItems.
  ///
  /// In en, this message translates to:
  /// **'Selected Items'**
  String get cartSelectedItems;

  /// No description provided for @cartErrorCalculatingTotal.
  ///
  /// In en, this message translates to:
  /// **'Error calculating total'**
  String get cartErrorCalculatingTotal;

  /// No description provided for @cartDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get cartDateLabel;

  /// No description provided for @cartSelectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get cartSelectDate;

  /// No description provided for @cartTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get cartTimeLabel;

  /// No description provided for @cartSelectTime.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get cartSelectTime;

  /// No description provided for @cartSelectBothDateTime.
  ///
  /// In en, this message translates to:
  /// **'Please select both date and time'**
  String get cartSelectBothDateTime;

  /// No description provided for @cartNewTimeSentForApproval.
  ///
  /// In en, this message translates to:
  /// **'Your new appointment time has been sent for approval.'**
  String get cartNewTimeSentForApproval;

  /// No description provided for @cartConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get cartConfirm;

  /// No description provided for @cartAppointmentCancelledSuccess.
  ///
  /// In en, this message translates to:
  /// **'Appointment cancelled successfully.'**
  String get cartAppointmentCancelledSuccess;

  /// No description provided for @cartBookingTemporarilyUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking Temporarily Unavailable'**
  String get cartBookingTemporarilyUnavailableTitle;

  /// No description provided for @cartBookAgainOn.
  ///
  /// In en, this message translates to:
  /// **'You can book again on {date}.'**
  String cartBookAgainOn(String date);

  /// No description provided for @cartRequestCooldownTitle.
  ///
  /// In en, this message translates to:
  /// **'Please Wait'**
  String get cartRequestCooldownTitle;

  /// No description provided for @cartRequestCooldownMessage.
  ///
  /// In en, this message translates to:
  /// **'You recently sent an appointment request. Please wait {time} before sending another request.'**
  String cartRequestCooldownMessage(String time);

  /// No description provided for @cartRequestTryAgainIn.
  ///
  /// In en, this message translates to:
  /// **'Try again in {time}'**
  String cartRequestTryAgainIn(String time);

  /// No description provided for @guestBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re browsing as a guest'**
  String get guestBannerTitle;

  /// No description provided for @guestBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign in to book appointments and receive appointment updates.'**
  String get guestBannerMessage;

  /// No description provided for @guestBannerSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get guestBannerSignIn;

  /// No description provided for @guestSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get guestSignInTitle;

  /// No description provided for @guestSignInMessage.
  ///
  /// In en, this message translates to:
  /// **'You need an account to book an appointment. Sign in to continue.'**
  String get guestSignInMessage;

  /// No description provided for @guestCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get guestCartTitle;

  /// No description provided for @guestCartMessage.
  ///
  /// In en, this message translates to:
  /// **'Your appointment cart is available after you sign in.'**
  String get guestCartMessage;

  /// No description provided for @notificationBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay Updated'**
  String get notificationBannerTitle;

  /// No description provided for @notificationBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Stay updated when your appointment is approved, rescheduled, or cancelled.'**
  String get notificationBannerMessage;

  /// No description provided for @notificationBannerButton.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get notificationBannerButton;

  /// No description provided for @notificationBannerMessageWeb.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked for this site. Click the lock icon next to the address bar and allow notifications, then refresh the page.'**
  String get notificationBannerMessageWeb;

  /// No description provided for @findUsUnableToOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Unable to open this link.'**
  String get findUsUnableToOpenLink;

  /// No description provided for @findUsBusinessHours.
  ///
  /// In en, this message translates to:
  /// **'Business Hours'**
  String get findUsBusinessHours;

  /// No description provided for @findUsLocationNotSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Location not set yet'**
  String get findUsLocationNotSetTitle;

  /// No description provided for @findUsLocationNotSetMessage.
  ///
  /// In en, this message translates to:
  /// **'The salon location will appear here once configured.'**
  String get findUsLocationNotSetMessage;

  /// No description provided for @findUsContactNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Additional contact methods haven\'t been configured yet.'**
  String get findUsContactNotConfigured;

  /// No description provided for @findUsDirectionsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Directions will appear here once the salon location is configured.'**
  String get findUsDirectionsPlaceholder;

  /// No description provided for @findUsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find Us Here'**
  String get findUsTitle;

  /// No description provided for @findUsLoadError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load this information right now. Please try again later.'**
  String get findUsLoadError;

  /// No description provided for @findUsPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get findUsPhone;

  /// No description provided for @findUsWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get findUsWhatsapp;

  /// No description provided for @findUsInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get findUsInstagram;

  /// No description provided for @findUsFacebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get findUsFacebook;

  /// No description provided for @findUsVisitFacebookPage.
  ///
  /// In en, this message translates to:
  /// **'Visit our Facebook page'**
  String get findUsVisitFacebookPage;

  /// No description provided for @findUsMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get findUsMap;

  /// No description provided for @findUsDirections.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get findUsDirections;

  /// No description provided for @findUsOpenInGoogleMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get findUsOpenInGoogleMaps;

  /// No description provided for @findUsCopyAddress.
  ///
  /// In en, this message translates to:
  /// **'Copy Address'**
  String get findUsCopyAddress;

  /// No description provided for @findUsAddressCopied.
  ///
  /// In en, this message translates to:
  /// **'Address copied to clipboard'**
  String get findUsAddressCopied;

  /// No description provided for @findUsContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get findUsContact;

  /// No description provided for @adminNotificationBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'Stay updated on new bookings, changes, and cancellations.'**
  String get adminNotificationBannerMessage;

  /// No description provided for @adminNotificationBannerMessageWeb.
  ///
  /// In en, this message translates to:
  /// **'Allow browser notifications for important salon updates.'**
  String get adminNotificationBannerMessageWeb;

  /// No description provided for @adminMainSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get adminMainSignOutTitle;

  /// No description provided for @adminMainSignOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get adminMainSignOutConfirm;

  /// No description provided for @adminMainDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminMainDashboardTitle;

  /// No description provided for @adminMainDashboardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage bookings, services, and salon settings.'**
  String get adminMainDashboardSubtitle;

  /// No description provided for @adminMainRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get adminMainRequestsTitle;

  /// No description provided for @adminMainRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review customer requests'**
  String get adminMainRequestsSubtitle;

  /// No description provided for @adminMainServicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get adminMainServicesTitle;

  /// No description provided for @adminMainServicesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage salon services'**
  String get adminMainServicesSubtitle;

  /// No description provided for @adminMainSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get adminMainSettingsTitle;

  /// No description provided for @adminMainSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage salon preferences'**
  String get adminMainSettingsSubtitle;

  /// No description provided for @adminMainScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get adminMainScheduleTitle;

  /// No description provided for @adminMainScheduleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage today\'s appointments'**
  String get adminMainScheduleSubtitle;

  /// No description provided for @adminSelectWorkingDays.
  ///
  /// In en, this message translates to:
  /// **'Select Working Days'**
  String get adminSelectWorkingDays;

  /// No description provided for @adminSelectService.
  ///
  /// In en, this message translates to:
  /// **'Select Service'**
  String get adminSelectService;

  /// No description provided for @adminTapToSetLocation.
  ///
  /// In en, this message translates to:
  /// **'Tap to set location'**
  String get adminTapToSetLocation;

  /// No description provided for @adminLocationSelected.
  ///
  /// In en, this message translates to:
  /// **'Location selected'**
  String get adminLocationSelected;

  /// Generic text-field hint built from the field's label
  ///
  /// In en, this message translates to:
  /// **'Enter {label}'**
  String adminEnterFieldHint(String label);

  /// No description provided for @adminNotAddedYet.
  ///
  /// In en, this message translates to:
  /// **'Not added yet'**
  String get adminNotAddedYet;

  /// No description provided for @adminTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminTitle;

  /// No description provided for @adminConfigNotFound.
  ///
  /// In en, this message translates to:
  /// **'Admin configuration not found.'**
  String get adminConfigNotFound;

  /// No description provided for @adminNoOpeningTimeSet.
  ///
  /// In en, this message translates to:
  /// **'No opening time set'**
  String get adminNoOpeningTimeSet;

  /// No description provided for @adminNoClosingTimeSet.
  ///
  /// In en, this message translates to:
  /// **'No closing time set'**
  String get adminNoClosingTimeSet;

  /// No description provided for @adminBookingWindowDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'{days} Days'**
  String adminBookingWindowDaysLabel(int days);

  /// No description provided for @adminSetAdvanceBookingWindow.
  ///
  /// In en, this message translates to:
  /// **'Set advance booking window'**
  String get adminSetAdvanceBookingWindow;

  /// No description provided for @adminBusinessHours.
  ///
  /// In en, this message translates to:
  /// **'Business Hours'**
  String get adminBusinessHours;

  /// No description provided for @adminOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get adminOpening;

  /// No description provided for @adminClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing'**
  String get adminClosing;

  /// No description provided for @adminHowFarAheadCanBook.
  ///
  /// In en, this message translates to:
  /// **'How Far Ahead Customers Can Book?'**
  String get adminHowFarAheadCanBook;

  /// No description provided for @adminAdvanceBookingWindowDays.
  ///
  /// In en, this message translates to:
  /// **'Advance Booking Window (Days)'**
  String get adminAdvanceBookingWindowDays;

  /// No description provided for @adminEnterNumberOfDays.
  ///
  /// In en, this message translates to:
  /// **'Enter number of days'**
  String get adminEnterNumberOfDays;

  /// No description provided for @adminOffDays.
  ///
  /// In en, this message translates to:
  /// **'Off Days'**
  String get adminOffDays;

  /// No description provided for @adminDateAlreadyAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Date Already Added'**
  String get adminDateAlreadyAddedTitle;

  /// No description provided for @adminDateAlreadyAddedMessage.
  ///
  /// In en, this message translates to:
  /// **'The selected date is already in the off days list.'**
  String get adminDateAlreadyAddedMessage;

  /// No description provided for @adminNoOffDaysAdded.
  ///
  /// In en, this message translates to:
  /// **'No off days added — tap to add'**
  String get adminNoOffDaysAdded;

  /// No description provided for @adminTapToAddMore.
  ///
  /// In en, this message translates to:
  /// **'Tap to add more'**
  String get adminTapToAddMore;

  /// No description provided for @adminWorkingDays.
  ///
  /// In en, this message translates to:
  /// **'Working Days'**
  String get adminWorkingDays;

  /// No description provided for @adminNoWorkingDaysSet.
  ///
  /// In en, this message translates to:
  /// **'No working days set — tap to select'**
  String get adminNoWorkingDaysSet;

  /// No description provided for @adminPopularServices.
  ///
  /// In en, this message translates to:
  /// **'Popular Services'**
  String get adminPopularServices;

  /// No description provided for @adminSalonLocation.
  ///
  /// In en, this message translates to:
  /// **'Salon Location'**
  String get adminSalonLocation;

  /// No description provided for @adminContactAndSocial.
  ///
  /// In en, this message translates to:
  /// **'Contact & Social'**
  String get adminContactAndSocial;

  /// No description provided for @adminPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get adminPhoneNumber;

  /// No description provided for @adminWhatsappNumber.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp Number'**
  String get adminWhatsappNumber;

  /// No description provided for @adminInstagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get adminInstagram;

  /// No description provided for @adminInstagramUsername.
  ///
  /// In en, this message translates to:
  /// **'Instagram Username'**
  String get adminInstagramUsername;

  /// No description provided for @adminSelectSalonLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Salon Location'**
  String get adminSelectSalonLocation;

  /// No description provided for @servicesAlreadyActiveBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'You already have an active booking'**
  String get servicesAlreadyActiveBookingTitle;

  /// No description provided for @servicesAlreadyActiveBookingMessage.
  ///
  /// In en, this message translates to:
  /// **'Please wait until it is completed or cancel it before adding new services.'**
  String get servicesAlreadyActiveBookingMessage;

  /// No description provided for @servicesAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get servicesAddCategory;

  /// No description provided for @servicesRenameCategory.
  ///
  /// In en, this message translates to:
  /// **'Rename Category'**
  String get servicesRenameCategory;

  /// No description provided for @servicesCategoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'Category name'**
  String get servicesCategoryNameHint;

  /// No description provided for @servicesDeleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get servicesDeleteCategoryTitle;

  /// No description provided for @servicesDeleteCategoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Deleting \"{categoryName}\" will remove every service inside it. This cannot be undone.'**
  String servicesDeleteCategoryMessage(String categoryName);

  /// No description provided for @servicesCategoryActions.
  ///
  /// In en, this message translates to:
  /// **'Category actions'**
  String get servicesCategoryActions;

  /// No description provided for @servicesAddService.
  ///
  /// In en, this message translates to:
  /// **'Add Service'**
  String get servicesAddService;

  /// No description provided for @servicesServiceActions.
  ///
  /// In en, this message translates to:
  /// **'Service actions'**
  String get servicesServiceActions;

  /// No description provided for @servicesEditService.
  ///
  /// In en, this message translates to:
  /// **'Edit Service'**
  String get servicesEditService;

  /// No description provided for @servicesDeleteService.
  ///
  /// In en, this message translates to:
  /// **'Delete Service'**
  String get servicesDeleteService;

  /// No description provided for @servicesServiceNameHint.
  ///
  /// In en, this message translates to:
  /// **'Service name'**
  String get servicesServiceNameHint;

  /// No description provided for @servicesPriceOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Price (leave blank for options)'**
  String get servicesPriceOptionalHint;

  /// No description provided for @servicesOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get servicesOptions;

  /// No description provided for @servicesAddOption.
  ///
  /// In en, this message translates to:
  /// **'Add Option'**
  String get servicesAddOption;

  /// No description provided for @servicesOptionNameHint.
  ///
  /// In en, this message translates to:
  /// **'Option name'**
  String get servicesOptionNameHint;

  /// No description provided for @servicesPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get servicesPriceHint;

  /// No description provided for @servicesDeleteServiceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{itemName}\"? This action cannot be undone.'**
  String servicesDeleteServiceConfirm(String itemName);

  /// No description provided for @servicesManageServices.
  ///
  /// In en, this message translates to:
  /// **'Manage Services'**
  String get servicesManageServices;

  /// No description provided for @servicesOurServices.
  ///
  /// In en, this message translates to:
  /// **'Our Services'**
  String get servicesOurServices;

  /// No description provided for @servicesAlreadyInCart.
  ///
  /// In en, this message translates to:
  /// **'Already in Cart'**
  String get servicesAlreadyInCart;

  /// No description provided for @servicesAddedToCart.
  ///
  /// In en, this message translates to:
  /// **'Added to Cart'**
  String get servicesAddedToCart;

  /// No description provided for @reqListNothingToShow.
  ///
  /// In en, this message translates to:
  /// **'Nothing to show here right now'**
  String get reqListNothingToShow;

  /// No description provided for @reqListAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get reqListAppointments;

  /// No description provided for @reqListRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get reqListRequests;

  /// No description provided for @reqListScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get reqListScheduled;

  /// No description provided for @reqListRecords.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get reqListRecords;

  /// No description provided for @reqListNoAppointmentsYet.
  ///
  /// In en, this message translates to:
  /// **'No appointments yet'**
  String get reqListNoAppointmentsYet;

  /// No description provided for @reqListNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests'**
  String get reqListNoRequests;

  /// No description provided for @reqListNoScheduledAppointments.
  ///
  /// In en, this message translates to:
  /// **'No scheduled appointments'**
  String get reqListNoScheduledAppointments;

  /// No description provided for @reqListNoRecordsFound.
  ///
  /// In en, this message translates to:
  /// **'No records found'**
  String get reqListNoRecordsFound;

  /// No description provided for @reqListRequestedServices.
  ///
  /// In en, this message translates to:
  /// **'Requested Services'**
  String get reqListRequestedServices;

  /// No description provided for @reqListRejectAppointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject Appointment?'**
  String get reqListRejectAppointmentTitle;

  /// No description provided for @reqListRejectAppointmentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reject this appointment? This action cannot be undone.'**
  String get reqListRejectAppointmentConfirm;

  /// No description provided for @reqListWantToRescheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Want to reschedule this request ?'**
  String get reqListWantToRescheduleTitle;

  /// No description provided for @reqListRescheduleHint.
  ///
  /// In en, this message translates to:
  /// **'Explain why the appointment needs to be rescheduled and suggest alternative times.'**
  String get reqListRescheduleHint;

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get scheduleTitle;

  /// No description provided for @scheduleServicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get scheduleServicesLabel;

  /// No description provided for @scheduleNoServiceDetails.
  ///
  /// In en, this message translates to:
  /// **'No service details available.'**
  String get scheduleNoServiceDetails;

  /// No description provided for @scheduleSalonIsClosed.
  ///
  /// In en, this message translates to:
  /// **'Salon is Closed'**
  String get scheduleSalonIsClosed;

  /// No description provided for @scheduleScheduledHoliday.
  ///
  /// In en, this message translates to:
  /// **'Scheduled Holiday'**
  String get scheduleScheduledHoliday;

  /// No description provided for @scheduleRegularOffDay.
  ///
  /// In en, this message translates to:
  /// **'Regular Off-Day'**
  String get scheduleRegularOffDay;

  /// No description provided for @scheduleNoAppointmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Appointments'**
  String get scheduleNoAppointmentsTitle;

  /// No description provided for @scheduleNoAppointmentsMessage.
  ///
  /// In en, this message translates to:
  /// **'There are no active bookings for this date.'**
  String get scheduleNoAppointmentsMessage;

  /// No description provided for @scheduleNow.
  ///
  /// In en, this message translates to:
  /// **'NOW'**
  String get scheduleNow;

  /// No description provided for @pushAppointmentUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment Update'**
  String get pushAppointmentUpdateTitle;

  /// No description provided for @pushAppointmentRejectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your appointment request was not accepted.'**
  String get pushAppointmentRejectedMessage;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'mk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'mk': return AppLocalizationsMk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
