// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonOk => 'OK';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonSend => 'Send';

  @override
  String get commonSignOut => 'Sign Out';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonNotSet => 'Not Set';

  @override
  String get commonNotAvailable => 'N/A';

  @override
  String get commonUnknownCustomer => 'Unknown Customer';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusRescheduling => 'Rescheduling';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusAbsent => 'Absent';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get actionApprove => 'Approve';

  @override
  String get actionReject => 'Reject';

  @override
  String get actionComplete => 'Complete';

  @override
  String get actionReschedule => 'Reschedule';

  @override
  String get weekdayMonShort => 'Mon';

  @override
  String get weekdayTueShort => 'Tue';

  @override
  String get weekdayWedShort => 'Wed';

  @override
  String get weekdayThuShort => 'Thu';

  @override
  String get weekdayFriShort => 'Fri';

  @override
  String get weekdaySatShort => 'Sat';

  @override
  String get weekdaySunShort => 'Sun';

  @override
  String get weekdayMonday => 'Monday';

  @override
  String get weekdayTuesday => 'Tuesday';

  @override
  String get weekdayWednesday => 'Wednesday';

  @override
  String get weekdayThursday => 'Thursday';

  @override
  String get weekdayFriday => 'Friday';

  @override
  String get weekdaySaturday => 'Saturday';

  @override
  String get weekdaySunday => 'Sunday';

  @override
  String get brandName => 'Mon Chérie';

  @override
  String get brandTagline => 'LUXURY BEAUTY SALON';

  @override
  String get welcomeTagline => 'BEAUTY & WELLNESS';

  @override
  String get welcomeTitle => 'Welcome to Mon Chérie';

  @override
  String get welcomeSubtitle => 'Book salon appointments effortlessly, discover our services, and let us take care of the rest.';

  @override
  String get welcomeGetStarted => 'Get Started';

  @override
  String get authGoogleSignInFailed => 'Google sign-in failed. Please try again.';

  @override
  String authGenericError(String error) {
    return 'Something went wrong: $error';
  }

  @override
  String authWaitBeforePasswordReset(int seconds) {
    return 'Please wait $seconds seconds before requesting another password reset email.';
  }

  @override
  String get authEnterEmailFirst => 'Please enter your email address first.';

  @override
  String get authEnterValidEmailPeriod => 'Enter a valid email address.';

  @override
  String get authAccountNotFoundTitle => 'Account Not Found';

  @override
  String get authAccountNotFoundMessage => 'No account is registered with this email address.';

  @override
  String get authPasswordResetTitle => 'Password Reset';

  @override
  String get authPasswordResetMessage => 'A password reset link has been sent to your email address.';

  @override
  String get authFixFollowing => 'Fix the following';

  @override
  String authValidationBullet(String message) {
    return '• $message';
  }

  @override
  String get authNameRequired => 'Name is required';

  @override
  String get authNameTooLong => 'Name is too long';

  @override
  String get authEmailRequired => 'Email is required';

  @override
  String get authEnterValidEmail => 'Enter a valid email address';

  @override
  String get authPasswordRequired => 'Password is required';

  @override
  String get authPasswordTooShort => 'Password must be at least 6 characters';

  @override
  String get authErrorEmailInUse => 'Email is already in use';

  @override
  String get authErrorInvalidEmail => 'Invalid email address';

  @override
  String get authErrorWeakPassword => 'Password is too weak';

  @override
  String get authErrorUserNotFound => 'No account found with this email';

  @override
  String get authErrorWrongPassword => 'Incorrect password';

  @override
  String get authErrorUserDisabled => 'This account has been disabled';

  @override
  String get authErrorInvalidCredential => 'Invalid email or password';

  @override
  String get authErrorGeneric => 'Something went wrong. Try again.';

  @override
  String get authVerifyYourEmailTitle => 'Verify Your Email';

  @override
  String get authVerificationSentMessage => 'We\'ve sent a verification email to your email address.\n\nPlease verify your email before signing in.\n\nIf you don\'t receive the email within a few minutes, check your Spam or Junk folder.';

  @override
  String get authEmailNotVerifiedTitle => 'Email Not Verified';

  @override
  String get authEmailNotVerifiedMessage => 'Your email address hasn\'t been verified yet.\n\nPlease verify your email before signing in.\n\nIf you can\'t find the verification email, check your Spam or Junk folder or request a new verification email.';

  @override
  String authWaitBeforeVerificationEmail(int seconds) {
    return 'Please wait $seconds seconds before requesting another verification email.';
  }

  @override
  String get authResendEmail => 'Resend Email';

  @override
  String get authTooManyAttempts => 'Too many failed sign-in attempts.\nPlease wait 30 seconds before trying again.';

  @override
  String get authSignIn => 'Sign In';

  @override
  String get authSignUp => 'Sign Up';

  @override
  String get authEnterYourName => 'Enter Your Name';

  @override
  String get authEmailLabel => 'Email';

  @override
  String get authChooseAPassword => 'Choose A Password';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authForgotPassword => 'Forgot Password?';

  @override
  String get authContinueWithGoogle => 'Continue with Google';

  @override
  String get verifyEmailStillNotVerifiedTitle => 'Email Still Not Verified';

  @override
  String get verifyEmailStillNotVerifiedMessage => 'We couldn\'t confirm that your email has been verified yet.\n\nPlease open the verification email and tap the verification link first.\n\nAfter that, return here and tap \"I\'ve Verified\" again.';

  @override
  String verifyEmailLinkMessage(String email) {
    return 'We\'ve sent a verification link to $email.\n\nPlease verify your email, then tap \"I\'ve Verified\" below.\n\nIf you don\'t see it, check your Spam or Junk folder.';
  }

  @override
  String get verifyEmailIveVerified => 'I\'ve Verified';

  @override
  String verifyEmailResendIn(int seconds) {
    return 'Resend in $seconds s';
  }

  @override
  String get notifPermRequestFailedSnack => 'Couldn\'t request notification access. You can enable it later in settings.';

  @override
  String get notifPermTitle => 'Stay in the Loop';

  @override
  String get notifPermSubtitle => 'Get notified instantly about your appointments so you never miss an important update.';

  @override
  String get notifPermFeatureApprovedTitle => 'Appointment Approved';

  @override
  String get notifPermFeatureApprovedSubtitle => 'We\'ll let you know as soon as your appointment is confirmed.';

  @override
  String get notifPermFeatureRescheduleTitle => 'Reschedule Requests';

  @override
  String get notifPermFeatureRescheduleSubtitle => 'Be the first to know if there\'s a change in your schedule.';

  @override
  String get notifPermFeatureRemindersTitle => 'Reminders';

  @override
  String get notifPermFeatureRemindersSubtitle => 'We\'ll remind you before your appointment so you\'re all set.';

  @override
  String get notifPermAllowButton => 'Allow Notifications';

  @override
  String get notifPermMaybeLater => 'Maybe Later';

  @override
  String get notifPermPrivacyNote => 'We only send notifications about your appointments.';

  @override
  String get mainServiceLabel => 'Service';

  @override
  String get mainAlreadyHaveAppointmentTitle => 'You Already Have an Appointment';

  @override
  String get mainAlreadyHaveAppointmentMessage => 'You already have an active appointment. Please complete or cancel it before booking another.';

  @override
  String get mainServiceAlreadyInCart => 'Service already in cart';

  @override
  String get mainServiceAddedToCart => 'Service added to cart';

  @override
  String get mainGreetingHey => 'Hey';

  @override
  String get mainOurServices => 'Our Services';

  @override
  String get mainFindUsHere => 'Find Us Here';

  @override
  String get mainBookAppointmentOnline => 'Book an appointment online';

  @override
  String mainOpenLabel(String time) {
    return 'Open: $time';
  }

  @override
  String mainCloseLabel(String time) {
    return 'Close: $time';
  }

  @override
  String get mainGalleryTitle => 'A Peek Inside';

  @override
  String get adminSalonGallery => 'Salon Gallery';

  @override
  String get adminGalleryInstructions => 'Add exactly 3 photos to showcase your salon. Tap a slot to add or replace a photo.';

  @override
  String get adminGalleryUploadFailed => 'Couldn\'t upload the photo. Please try again.';

  @override
  String get mainBookYourAppointment => 'Book Your Appointment';

  @override
  String get mainPopularServices => 'Popular Services';

  @override
  String get mainExploreAllServices => 'Explore all services';

  @override
  String get cartPenaltySuspendMessage => 'Cancelling this appointment will temporarily suspend your ability to make new bookings.';

  @override
  String get cartPenaltyWarnMessage => 'Cancelling this appointment may affect your account standing. Repeated late cancellations can lead to a temporary booking suspension.';

  @override
  String get cartCancelAppointmentTitle => 'Cancel Appointment?';

  @override
  String get cartKeepBooking => 'Keep Booking';

  @override
  String get cartConfirmCancellation => 'Confirm Cancellation';

  @override
  String get cartTitle => 'Cart';

  @override
  String get cartSubmitNewTime => 'Submit New Time';

  @override
  String get cartSendRequest => 'Send Request';

  @override
  String get cartEmptyPlaceholder => 'Uhm....';

  @override
  String get cartReschedulingRequiredTitle => 'Rescheduling Required';

  @override
  String get cartMessageFromSalon => 'Message from salon:';

  @override
  String get cartSalonRequestedNewTime => 'The salon has requested a new appointment time.';

  @override
  String get cartChooseNewDateTime => 'Please choose a new date and time below.';

  @override
  String get cartAppointmentApproved => 'Your appointment has been approved!';

  @override
  String get cartSelectedItems => 'Selected Items';

  @override
  String get cartErrorCalculatingTotal => 'Error calculating total';

  @override
  String get cartDateLabel => 'Date';

  @override
  String get cartSelectDate => 'Select Date';

  @override
  String get cartTimeLabel => 'Time';

  @override
  String get cartSelectTime => 'Select Time';

  @override
  String get cartSelectBothDateTime => 'Please select both date and time';

  @override
  String get cartNewTimeSentForApproval => 'Your new appointment time has been sent for approval.';

  @override
  String get cartConfirm => 'Confirm';

  @override
  String get cartAppointmentCancelledSuccess => 'Appointment cancelled successfully.';

  @override
  String get cartBookingTemporarilyUnavailableTitle => 'Booking Temporarily Unavailable';

  @override
  String cartBookAgainOn(String date) {
    return 'You can book again on $date.';
  }

  @override
  String get cartRequestCooldownTitle => 'Please Wait';

  @override
  String cartRequestCooldownMessage(String time) {
    return 'You recently sent an appointment request. Please wait $time before sending another request.';
  }

  @override
  String cartRequestTryAgainIn(String time) {
    return 'Try again in $time';
  }

  @override
  String get guestBannerTitle => 'You\'re browsing as a guest';

  @override
  String get guestBannerMessage => 'Sign in to book appointments and receive appointment updates.';

  @override
  String get guestBannerSignIn => 'Sign In';

  @override
  String get guestSignInTitle => 'Sign in to continue';

  @override
  String get guestSignInMessage => 'You need an account to book an appointment. Sign in to continue.';

  @override
  String get guestCartTitle => 'Sign in to continue';

  @override
  String get guestCartMessage => 'Your appointment cart is available after you sign in.';

  @override
  String get notificationBannerTitle => 'Stay Updated';

  @override
  String get notificationBannerMessage => 'Stay updated when your appointment is approved, rescheduled, or cancelled.';

  @override
  String get notificationBannerButton => 'Enable Notifications';

  @override
  String get notificationBannerMessageWeb => 'Notifications are blocked for this site. Click the lock icon next to the address bar and allow notifications, then refresh the page.';

  @override
  String get findUsUnableToOpenLink => 'Unable to open this link.';

  @override
  String get findUsBusinessHours => 'Business Hours';

  @override
  String get findUsLocationNotSetTitle => 'Location not set yet';

  @override
  String get findUsLocationNotSetMessage => 'The salon location will appear here once configured.';

  @override
  String get findUsContactNotConfigured => 'Additional contact methods haven\'t been configured yet.';

  @override
  String get findUsDirectionsPlaceholder => 'Directions will appear here once the salon location is configured.';

  @override
  String get findUsTitle => 'Find Us Here';

  @override
  String get findUsLoadError => 'We couldn\'t load this information right now. Please try again later.';

  @override
  String get findUsPhone => 'Phone';

  @override
  String get findUsWhatsapp => 'WhatsApp';

  @override
  String get findUsInstagram => 'Instagram';

  @override
  String get findUsFacebook => 'Facebook';

  @override
  String get findUsVisitFacebookPage => 'Visit our Facebook page';

  @override
  String get findUsMap => 'Map';

  @override
  String get findUsDirections => 'Directions';

  @override
  String get findUsOpenInGoogleMaps => 'Open in Google Maps';

  @override
  String get findUsCopyAddress => 'Copy Address';

  @override
  String get findUsAddressCopied => 'Address copied to clipboard';

  @override
  String get findUsContact => 'Contact';

  @override
  String get adminNotificationBannerMessage => 'Stay updated on new bookings, changes, and cancellations.';

  @override
  String get adminNotificationBannerMessageWeb => 'Allow browser notifications for important salon updates.';

  @override
  String get adminMainSignOutTitle => 'Sign Out';

  @override
  String get adminMainSignOutConfirm => 'Are you sure you want to sign out?';

  @override
  String get adminMainDashboardTitle => 'Admin Dashboard';

  @override
  String get adminMainDashboardSubtitle => 'Manage bookings, services, and salon settings.';

  @override
  String get adminMainRequestsTitle => 'Requests';

  @override
  String get adminMainRequestsSubtitle => 'Review customer requests';

  @override
  String get adminMainServicesTitle => 'Services';

  @override
  String get adminMainServicesSubtitle => 'Manage salon services';

  @override
  String get adminMainSettingsTitle => 'Settings';

  @override
  String get adminMainSettingsSubtitle => 'Manage salon preferences';

  @override
  String get adminMainScheduleTitle => 'Schedule';

  @override
  String get adminMainScheduleSubtitle => 'Manage today\'s appointments';

  @override
  String get adminSelectWorkingDays => 'Select Working Days';

  @override
  String get adminSelectService => 'Select Service';

  @override
  String get adminTapToSetLocation => 'Tap to set location';

  @override
  String get adminLocationSelected => 'Location selected';

  @override
  String adminEnterFieldHint(String label) {
    return 'Enter $label';
  }

  @override
  String get adminNotAddedYet => 'Not added yet';

  @override
  String get adminTitle => 'Admin';

  @override
  String get adminConfigNotFound => 'Admin configuration not found.';

  @override
  String get adminNoOpeningTimeSet => 'No opening time set';

  @override
  String get adminNoClosingTimeSet => 'No closing time set';

  @override
  String adminBookingWindowDaysLabel(int days) {
    return '$days Days';
  }

  @override
  String get adminSetAdvanceBookingWindow => 'Set advance booking window';

  @override
  String get adminBusinessHours => 'Business Hours';

  @override
  String get adminOpening => 'Opening';

  @override
  String get adminClosing => 'Closing';

  @override
  String get adminHowFarAheadCanBook => 'How Far Ahead Customers Can Book?';

  @override
  String get adminAdvanceBookingWindowDays => 'Advance Booking Window (Days)';

  @override
  String get adminEnterNumberOfDays => 'Enter number of days';

  @override
  String get adminOffDays => 'Off Days';

  @override
  String get adminDateAlreadyAddedTitle => 'Date Already Added';

  @override
  String get adminDateAlreadyAddedMessage => 'The selected date is already in the off days list.';

  @override
  String get adminNoOffDaysAdded => 'No off days added — tap to add';

  @override
  String get adminTapToAddMore => 'Tap to add more';

  @override
  String get adminWorkingDays => 'Working Days';

  @override
  String get adminNoWorkingDaysSet => 'No working days set — tap to select';

  @override
  String get adminPopularServices => 'Popular Services';

  @override
  String get adminSalonLocation => 'Salon Location';

  @override
  String get adminContactAndSocial => 'Contact & Social';

  @override
  String get adminPhoneNumber => 'Phone Number';

  @override
  String get adminWhatsappNumber => 'WhatsApp Number';

  @override
  String get adminInstagram => 'Instagram';

  @override
  String get adminInstagramUsername => 'Instagram Username';

  @override
  String get adminSelectSalonLocation => 'Select Salon Location';

  @override
  String get servicesAlreadyActiveBookingTitle => 'You already have an active booking';

  @override
  String get servicesAlreadyActiveBookingMessage => 'Please wait until it is completed or cancel it before adding new services.';

  @override
  String get servicesAddCategory => 'Add Category';

  @override
  String get servicesRenameCategory => 'Rename Category';

  @override
  String get servicesCategoryNameHint => 'Category name';

  @override
  String get servicesDeleteCategoryTitle => 'Delete Category';

  @override
  String servicesDeleteCategoryMessage(String categoryName) {
    return 'Deleting \"$categoryName\" will remove every service inside it. This cannot be undone.';
  }

  @override
  String get servicesCategoryActions => 'Category actions';

  @override
  String get servicesAddService => 'Add Service';

  @override
  String get servicesServiceActions => 'Service actions';

  @override
  String get servicesEditService => 'Edit Service';

  @override
  String get servicesDeleteService => 'Delete Service';

  @override
  String get servicesServiceNameHint => 'Service name';

  @override
  String get servicesPriceOptionalHint => 'Price (leave blank for options)';

  @override
  String get servicesOptions => 'Options';

  @override
  String get servicesAddOption => 'Add Option';

  @override
  String get servicesOptionNameHint => 'Option name';

  @override
  String get servicesPriceHint => 'Price';

  @override
  String servicesDeleteServiceConfirm(String itemName) {
    return 'Are you sure you want to delete \"$itemName\"? This action cannot be undone.';
  }

  @override
  String get servicesManageServices => 'Manage Services';

  @override
  String get servicesOurServices => 'Our Services';

  @override
  String get servicesAlreadyInCart => 'Already in Cart';

  @override
  String get servicesAddedToCart => 'Added to Cart';

  @override
  String get reqListNothingToShow => 'Nothing to show here right now';

  @override
  String get reqListAppointments => 'Appointments';

  @override
  String get reqListRequests => 'Requests';

  @override
  String get reqListScheduled => 'Scheduled';

  @override
  String get reqListRecords => 'Records';

  @override
  String get reqListNoAppointmentsYet => 'No appointments yet';

  @override
  String get reqListNoRequests => 'No requests';

  @override
  String get reqListNoScheduledAppointments => 'No scheduled appointments';

  @override
  String get reqListNoRecordsFound => 'No records found';

  @override
  String get reqListRequestedServices => 'Requested Services';

  @override
  String get reqListRejectAppointmentTitle => 'Reject Appointment?';

  @override
  String get reqListRejectAppointmentConfirm => 'Are you sure you want to reject this appointment? This action cannot be undone.';

  @override
  String get reqListWantToRescheduleTitle => 'Want to reschedule this request ?';

  @override
  String get reqListRescheduleHint => 'Explain why the appointment needs to be rescheduled and suggest alternative times.';

  @override
  String get scheduleTitle => 'Schedule';

  @override
  String get scheduleServicesLabel => 'Services';

  @override
  String get scheduleNoServiceDetails => 'No service details available.';

  @override
  String get scheduleSalonIsClosed => 'Salon is Closed';

  @override
  String get scheduleScheduledHoliday => 'Scheduled Holiday';

  @override
  String get scheduleRegularOffDay => 'Regular Off-Day';

  @override
  String get scheduleNoAppointmentsTitle => 'No Appointments';

  @override
  String get scheduleNoAppointmentsMessage => 'There are no active bookings for this date.';

  @override
  String get scheduleNow => 'NOW';

  @override
  String get pushAppointmentUpdateTitle => 'Appointment Update';

  @override
  String get pushAppointmentRejectedMessage => 'Your appointment request was not accepted.';
}
