import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'International Conference'**
  String get appTitle;

  /// No description provided for @langToggle.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get langToggle;

  /// No description provided for @langName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langName;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navProgram.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get navProgram;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @homeWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Cairo · Day One'**
  String get homeWelcome;

  /// No description provided for @homeWelcomeSoon.
  ///
  /// In en, this message translates to:
  /// **'See you soon in Cairo'**
  String get homeWelcomeSoon;

  /// No description provided for @homeWelcomeDay2.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Cairo · Day Two'**
  String get homeWelcomeDay2;

  /// No description provided for @homeWelcomeAfter.
  ///
  /// In en, this message translates to:
  /// **'Thank you for joining us'**
  String get homeWelcomeAfter;

  /// No description provided for @homeCountDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{day} other{days}}'**
  String homeCountDays(int count);

  /// No description provided for @homeCountHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{hour} other{hours}}'**
  String homeCountHours(int count);

  /// No description provided for @homeCountMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{min} other{min}}'**
  String homeCountMinutes(int count);

  /// No description provided for @homeCountSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{sec} other{sec}}'**
  String homeCountSeconds(int count);

  /// No description provided for @homeStarted.
  ///
  /// In en, this message translates to:
  /// **'please join'**
  String get homeStarted;

  /// No description provided for @homeNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get homeNow;

  /// No description provided for @homeConferenceOver.
  ///
  /// In en, this message translates to:
  /// **'Conference closed'**
  String get homeConferenceOver;

  /// No description provided for @homeOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Until we meet again'**
  String get homeOverTitle;

  /// No description provided for @homeRailClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing'**
  String get homeRailClosing;

  /// No description provided for @homeGuestOfHonour.
  ///
  /// In en, this message translates to:
  /// **'Guest of Honour · VIP'**
  String get homeGuestOfHonour;

  /// No description provided for @homeConferenceGuest.
  ///
  /// In en, this message translates to:
  /// **'Conference Guest'**
  String get homeConferenceGuest;

  /// No description provided for @homeYourDay.
  ///
  /// In en, this message translates to:
  /// **'Your Day'**
  String get homeYourDay;

  /// No description provided for @homeAtYourService.
  ///
  /// In en, this message translates to:
  /// **'At Your Service'**
  String get homeAtYourService;

  /// No description provided for @homeManuscriptTitle.
  ///
  /// In en, this message translates to:
  /// **'The Book of Knowledge of Ingenious Mechanical Devices'**
  String get homeManuscriptTitle;

  /// No description provided for @homeNextEvent.
  ///
  /// In en, this message translates to:
  /// **'Next Event'**
  String get homeNextEvent;

  /// No description provided for @homeEntryTicket.
  ///
  /// In en, this message translates to:
  /// **'Entry Pass'**
  String get homeEntryTicket;

  /// No description provided for @homeRailOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening'**
  String get homeRailOpening;

  /// No description provided for @homeRailYourTalk.
  ///
  /// In en, this message translates to:
  /// **'Your Speech'**
  String get homeRailYourTalk;

  /// No description provided for @homeRailBookFair.
  ///
  /// In en, this message translates to:
  /// **'Book Fair'**
  String get homeRailBookFair;

  /// No description provided for @homeMyCar.
  ///
  /// In en, this message translates to:
  /// **'My Car'**
  String get homeMyCar;

  /// No description provided for @homeRequestCar.
  ///
  /// In en, this message translates to:
  /// **'Request a car'**
  String get homeRequestCar;

  /// No description provided for @homeMyTrip.
  ///
  /// In en, this message translates to:
  /// **'My Trip'**
  String get homeMyTrip;

  /// No description provided for @homeFair.
  ///
  /// In en, this message translates to:
  /// **'Book Fair'**
  String get homeFair;

  /// No description provided for @homeStay.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get homeStay;

  /// No description provided for @homeManuscriptEyebrow.
  ///
  /// In en, this message translates to:
  /// **'From the Inventors\' Manuscripts'**
  String get homeManuscriptEyebrow;

  /// No description provided for @homeManuscriptAuthor.
  ///
  /// In en, this message translates to:
  /// **'Al-Jazari · 1206 AD'**
  String get homeManuscriptAuthor;

  /// No description provided for @ticketTitle.
  ///
  /// In en, this message translates to:
  /// **'Entry Ticket'**
  String get ticketTitle;

  /// No description provided for @ticketAdding.
  ///
  /// In en, this message translates to:
  /// **'Adding…'**
  String get ticketAdding;

  /// No description provided for @ticketAddToWallet.
  ///
  /// In en, this message translates to:
  /// **'Add to Wallet'**
  String get ticketAddToWallet;

  /// No description provided for @ticketOffline.
  ///
  /// In en, this message translates to:
  /// **'Ticket available offline'**
  String get ticketOffline;

  /// No description provided for @ticketShowAtGate.
  ///
  /// In en, this message translates to:
  /// **'Show this code at the gate · Invitation {invitation}'**
  String ticketShowAtGate(String invitation);

  /// No description provided for @ticketHall.
  ///
  /// In en, this message translates to:
  /// **'Hall'**
  String get ticketHall;

  /// No description provided for @ticketRow.
  ///
  /// In en, this message translates to:
  /// **'Row'**
  String get ticketRow;

  /// No description provided for @ticketSeat.
  ///
  /// In en, this message translates to:
  /// **'Seat'**
  String get ticketSeat;

  /// No description provided for @ticketSeatNone.
  ///
  /// In en, this message translates to:
  /// **'Your seat has not been assigned yet'**
  String get ticketSeatNone;

  /// No description provided for @ticketSeatFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your seat. Tap to try again.'**
  String get ticketSeatFailed;

  /// No description provided for @ticketOtherSeats.
  ///
  /// In en, this message translates to:
  /// **'Your other seats'**
  String get ticketOtherSeats;

  /// No description provided for @ticketOrganizedBy.
  ///
  /// In en, this message translates to:
  /// **'Organized by the Ministry of Awqaf'**
  String get ticketOrganizedBy;

  /// No description provided for @ticketCouncil.
  ///
  /// In en, this message translates to:
  /// **'Supreme Council for Islamic Affairs'**
  String get ticketCouncil;

  /// No description provided for @ticketAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to Wallet'**
  String get ticketAdded;

  /// No description provided for @idShort.
  ///
  /// In en, this message translates to:
  /// **'My ID'**
  String get idShort;

  /// No description provided for @idOpen.
  ///
  /// In en, this message translates to:
  /// **'Show my card and QR code'**
  String get idOpen;

  /// No description provided for @idOrganization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get idOrganization;

  /// No description provided for @idNumber.
  ///
  /// In en, this message translates to:
  /// **'Guest number'**
  String get idNumber;

  /// No description provided for @idShowCode.
  ///
  /// In en, this message translates to:
  /// **'Tap the card for a larger code'**
  String get idShowCode;

  /// No description provided for @idShowFace.
  ///
  /// In en, this message translates to:
  /// **'Tap the card for your details'**
  String get idShowFace;

  /// No description provided for @profileEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileEyebrow;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'My Details'**
  String get profileTitle;

  /// No description provided for @profileContactInfo.
  ///
  /// In en, this message translates to:
  /// **'Contact Details'**
  String get profileContactInfo;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get profileEdit;

  /// No description provided for @profileStayPrefs.
  ///
  /// In en, this message translates to:
  /// **'Stay Preferences'**
  String get profileStayPrefs;

  /// No description provided for @profilePrefMeal.
  ///
  /// In en, this message translates to:
  /// **'Halal · Vegetarian'**
  String get profilePrefMeal;

  /// No description provided for @profilePrefHighFloor.
  ///
  /// In en, this message translates to:
  /// **'High Floor'**
  String get profilePrefHighFloor;

  /// No description provided for @profilePrefCompanion.
  ///
  /// In en, this message translates to:
  /// **'One Companion'**
  String get profilePrefCompanion;

  /// No description provided for @profileRequestEdit.
  ///
  /// In en, this message translates to:
  /// **'Request Changes'**
  String get profileRequestEdit;

  /// No description provided for @profileCardEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Conference Guest Card'**
  String get profileCardEyebrow;

  /// No description provided for @profileShownAtGates.
  ///
  /// In en, this message translates to:
  /// **'Show at the gates'**
  String get profileShownAtGates;

  /// No description provided for @profilePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get profilePhone;

  /// No description provided for @profileEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get profileEmail;

  /// No description provided for @profileCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get profileCountry;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'My Account'**
  String get accountTitle;

  /// No description provided for @accountMenuProfile.
  ///
  /// In en, this message translates to:
  /// **'My Details'**
  String get accountMenuProfile;

  /// No description provided for @accountMenuCertificate.
  ///
  /// In en, this message translates to:
  /// **'Participation Certificate'**
  String get accountMenuCertificate;

  /// No description provided for @accountMenuNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get accountMenuNotifications;

  /// No description provided for @accountMenuContact.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get accountMenuContact;

  /// No description provided for @accountSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get accountSignOut;

  /// No description provided for @accountStatDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Day} other{Days}}'**
  String accountStatDays(int count);

  /// No description provided for @accountStatEvents.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Event} other{Events}}'**
  String accountStatEvents(int count);

  /// No description provided for @accountStatSpeeches.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Speech} other{Speeches}}'**
  String accountStatSpeeches(int count);

  /// No description provided for @stayEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Your Stay'**
  String get stayEyebrow;

  /// No description provided for @stayNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set yet'**
  String get stayNotSet;

  /// No description provided for @stayNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No hotel yet'**
  String get stayNoneTitle;

  /// No description provided for @stayNoneText.
  ///
  /// In en, this message translates to:
  /// **'It will show here once it is assigned, and we will notify you.'**
  String get stayNoneText;

  /// No description provided for @stayLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your stay.'**
  String get stayLoadFailed;

  /// No description provided for @stayRoomLater.
  ///
  /// In en, this message translates to:
  /// **'Room number to follow'**
  String get stayRoomLater;

  /// No description provided for @stayAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting check-in'**
  String get stayAwaiting;

  /// No description provided for @stayInHotel.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get stayInHotel;

  /// No description provided for @stayLeft.
  ///
  /// In en, this message translates to:
  /// **'Checked out'**
  String get stayLeft;

  /// No description provided for @stayArrivedAt.
  ///
  /// In en, this message translates to:
  /// **'Checked in: {when}'**
  String stayArrivedAt(String when);

  /// No description provided for @stayLeftAt.
  ///
  /// In en, this message translates to:
  /// **'Checked out: {when}'**
  String stayLeftAt(String when);

  /// No description provided for @stayCallHotel.
  ///
  /// In en, this message translates to:
  /// **'Call the Hotel'**
  String get stayCallHotel;

  /// No description provided for @staySupervisor.
  ///
  /// In en, this message translates to:
  /// **'Your Hotel Host'**
  String get staySupervisor;

  /// No description provided for @stayHotelServices.
  ///
  /// In en, this message translates to:
  /// **'Hotel Services'**
  String get stayHotelServices;

  /// No description provided for @stayCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get stayCar;

  /// No description provided for @stayMapButton.
  ///
  /// In en, this message translates to:
  /// **'View on Map'**
  String get stayMapButton;

  /// No description provided for @stayYourRoom.
  ///
  /// In en, this message translates to:
  /// **'Your Room'**
  String get stayYourRoom;

  /// No description provided for @stayCheckInLabel.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get stayCheckInLabel;

  /// No description provided for @stayCheckOutLabel.
  ///
  /// In en, this message translates to:
  /// **'Check-out'**
  String get stayCheckOutLabel;

  /// No description provided for @stayNights.
  ///
  /// In en, this message translates to:
  /// **'Nights'**
  String get stayNights;

  /// No description provided for @tripEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Travel & Arrival'**
  String get tripEyebrow;

  /// No description provided for @tripTitle.
  ///
  /// In en, this message translates to:
  /// **'My Trip'**
  String get tripTitle;

  /// No description provided for @tripOnArrival.
  ///
  /// In en, this message translates to:
  /// **'On Arrival'**
  String get tripOnArrival;

  /// No description provided for @tripArrivalFlight.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get tripArrivalFlight;

  /// No description provided for @tripReturnFlight.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get tripReturnFlight;

  /// No description provided for @tripPnr.
  ///
  /// In en, this message translates to:
  /// **'Booking Ref'**
  String get tripPnr;

  /// No description provided for @tripTerminal.
  ///
  /// In en, this message translates to:
  /// **'Cairo Terminal'**
  String get tripTerminal;

  /// No description provided for @tripStops.
  ///
  /// In en, this message translates to:
  /// **'Stops'**
  String get tripStops;

  /// No description provided for @tripDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get tripDirect;

  /// No description provided for @tripLocalTimes.
  ///
  /// In en, this message translates to:
  /// **'Times are local to each airport'**
  String get tripLocalTimes;

  /// No description provided for @tripLegs.
  ///
  /// In en, this message translates to:
  /// **'Flights'**
  String get tripLegs;

  /// No description provided for @tripReception.
  ///
  /// In en, this message translates to:
  /// **'Meeting You'**
  String get tripReception;

  /// No description provided for @tripOfficerResident.
  ///
  /// In en, this message translates to:
  /// **'Airport officer'**
  String get tripOfficerResident;

  /// No description provided for @tripOfficerLeader.
  ///
  /// In en, this message translates to:
  /// **'Accompanying leader'**
  String get tripOfficerLeader;

  /// No description provided for @tripTicket.
  ///
  /// In en, this message translates to:
  /// **'Flight Ticket'**
  String get tripTicket;

  /// No description provided for @tripTicketFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the ticket. Please try again.'**
  String get tripTicketFailed;

  /// No description provided for @tripNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set yet'**
  String get tripNotSet;

  /// No description provided for @tripNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No flight yet'**
  String get tripNoneTitle;

  /// No description provided for @tripNoneText.
  ///
  /// In en, this message translates to:
  /// **'It will show here once it is entered, and we will notify you.'**
  String get tripNoneText;

  /// No description provided for @tripWayNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No details at the moment'**
  String get tripWayNoneTitle;

  /// No description provided for @tripWayNoneText.
  ///
  /// In en, this message translates to:
  /// **'The flight will show here once it is entered.'**
  String get tripWayNoneText;

  /// No description provided for @tripLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your trip.'**
  String get tripLoadFailed;

  /// No description provided for @tripStepReception.
  ///
  /// In en, this message translates to:
  /// **'Airport Reception'**
  String get tripStepReception;

  /// No description provided for @tripStepReceptionSub.
  ///
  /// In en, this message translates to:
  /// **'A conference host awaits you'**
  String get tripStepReceptionSub;

  /// No description provided for @teamReceptionNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not assigned yet'**
  String get teamReceptionNotSet;

  /// No description provided for @tripDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get tripDeparture;

  /// No description provided for @tripArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get tripArrival;

  /// No description provided for @tripDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get tripDate;

  /// No description provided for @tripStepVip.
  ///
  /// In en, this message translates to:
  /// **'VIP Reception'**
  String get tripStepVip;

  /// No description provided for @tripStepCar.
  ///
  /// In en, this message translates to:
  /// **'Car to the Hotel'**
  String get tripStepCar;

  /// No description provided for @tripStepCarSub.
  ///
  /// In en, this message translates to:
  /// **'{plate} · Driver {driver}'**
  String tripStepCarSub(String plate, String driver);

  /// No description provided for @tripStepCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Hotel Check-in'**
  String get tripStepCheckIn;

  /// No description provided for @compTitle.
  ///
  /// In en, this message translates to:
  /// **'Companions'**
  String get compTitle;

  /// No description provided for @compSameFlight.
  ///
  /// In en, this message translates to:
  /// **'On your flight'**
  String get compSameFlight;

  /// No description provided for @compOtherFlight.
  ///
  /// In en, this message translates to:
  /// **'Another flight · {flight}'**
  String compOtherFlight(String flight);

  /// No description provided for @compAway.
  ///
  /// In en, this message translates to:
  /// **'Not travelling this way'**
  String get compAway;

  /// No description provided for @compFlightNotSet.
  ///
  /// In en, this message translates to:
  /// **'Flight not entered yet'**
  String get compFlightNotSet;

  /// No description provided for @compStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get compStay;

  /// No description provided for @compStayNotSet.
  ///
  /// In en, this message translates to:
  /// **'Stay not set yet'**
  String get compStayNotSet;

  /// No description provided for @compVisa.
  ///
  /// In en, this message translates to:
  /// **'Visa'**
  String get compVisa;

  /// No description provided for @compVisaNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not recorded yet. It is recorded on arrival at the airport.'**
  String get compVisaNotSet;

  /// No description provided for @compVisaIssued.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get compVisaIssued;

  /// No description provided for @compVisaNotRequired.
  ///
  /// In en, this message translates to:
  /// **'No visa needed'**
  String get compVisaNotRequired;

  /// No description provided for @compVisaStuck.
  ///
  /// In en, this message translates to:
  /// **'Not completed. Please speak to your reception officer.'**
  String get compVisaStuck;

  /// No description provided for @compVisaOnArrival.
  ///
  /// In en, this message translates to:
  /// **'Visa on arrival'**
  String get compVisaOnArrival;

  /// No description provided for @compVisaPrior.
  ///
  /// In en, this message translates to:
  /// **'Visa issued in advance'**
  String get compVisaPrior;

  /// No description provided for @compRoom.
  ///
  /// In en, this message translates to:
  /// **'Room {room}'**
  String compRoom(String room);

  /// No description provided for @compPlace.
  ///
  /// In en, this message translates to:
  /// **'Actual place of stay'**
  String get compPlace;

  /// No description provided for @compReception.
  ///
  /// In en, this message translates to:
  /// **'Meeting them at the airport'**
  String get compReception;

  /// No description provided for @compArrivalTicket.
  ///
  /// In en, this message translates to:
  /// **'Arrival Ticket'**
  String get compArrivalTicket;

  /// No description provided for @compReturnTicket.
  ///
  /// In en, this message translates to:
  /// **'Return Ticket'**
  String get compReturnTicket;

  /// No description provided for @compLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this companion.'**
  String get compLoadFailed;

  /// No description provided for @compGone.
  ///
  /// In en, this message translates to:
  /// **'This companion is no longer available.'**
  String get compGone;

  /// No description provided for @compMineTitle.
  ///
  /// In en, this message translates to:
  /// **'My trip'**
  String get compMineTitle;

  /// No description provided for @compMineHost.
  ///
  /// In en, this message translates to:
  /// **'Travelling with {name}'**
  String compMineHost(String name);

  /// No description provided for @compMineReception.
  ///
  /// In en, this message translates to:
  /// **'Meeting you at the airport'**
  String get compMineReception;

  /// No description provided for @compMineLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your details could not be loaded.'**
  String get compMineLoadFailed;

  /// No description provided for @compMineGone.
  ///
  /// In en, this message translates to:
  /// **'Your details are not available now. Please contact the organising committee.'**
  String get compMineGone;

  /// No description provided for @compNotifEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Updates on your trip and your stay will appear here.'**
  String get compNotifEmptyText;

  /// No description provided for @compStatusAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting arrival'**
  String get compStatusAwaiting;

  /// No description provided for @compStatusAirport.
  ///
  /// In en, this message translates to:
  /// **'At the airport'**
  String get compStatusAirport;

  /// No description provided for @compStatusCheckedOut.
  ///
  /// In en, this message translates to:
  /// **'Checked out of the hotel'**
  String get compStatusCheckedOut;

  /// No description provided for @compStatusLeft.
  ///
  /// In en, this message translates to:
  /// **'Left Egypt'**
  String get compStatusLeft;

  /// No description provided for @loginErrUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter your username or email.'**
  String get loginErrUsername;

  /// No description provided for @loginErrPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get loginErrPassword;

  /// No description provided for @loginErrUnexpected.
  ///
  /// In en, this message translates to:
  /// **'Could not sign you in. Please try again.'**
  String get loginErrUnexpected;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your invitation'**
  String get loginTitle;

  /// No description provided for @loginUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username or email'**
  String get loginUsernameLabel;

  /// No description provided for @loginUsernameHint.
  ///
  /// In en, this message translates to:
  /// **'As written in your invitation letter'**
  String get loginUsernameHint;

  /// No description provided for @loginPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPasswordLabel;

  /// No description provided for @loginChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get loginChecking;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @loginNoCredentials.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get your sign-in details?'**
  String get loginNoCredentials;

  /// No description provided for @loginContactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get loginContactUs;

  /// No description provided for @brandConference.
  ///
  /// In en, this message translates to:
  /// **'The 37th International Conference'**
  String get brandConference;

  /// No description provided for @brandCouncil.
  ///
  /// In en, this message translates to:
  /// **'of the Supreme Council for Islamic Affairs'**
  String get brandCouncil;

  /// No description provided for @brandTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventors in Islam'**
  String get brandTitle;

  /// No description provided for @brandTagline.
  ///
  /// In en, this message translates to:
  /// **'Geniuses of the Past, Makers of the Future'**
  String get brandTagline;

  /// No description provided for @brandDate.
  ///
  /// In en, this message translates to:
  /// **'26 – 27 January 2027 · Cairo'**
  String get brandDate;

  /// No description provided for @serverTitle.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get serverTitle;

  /// No description provided for @serverHint.
  ///
  /// In en, this message translates to:
  /// **'For example http://192.168.1.20:5088. Leave it empty to use the default.'**
  String get serverHint;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @serverSaved.
  ///
  /// In en, this message translates to:
  /// **'Server: {url}'**
  String serverSaved(String url);

  /// No description provided for @serverInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid address. Start with http:// or https://'**
  String get serverInvalid;

  /// No description provided for @programAm.
  ///
  /// In en, this message translates to:
  /// **'AM'**
  String get programAm;

  /// No description provided for @programPm.
  ///
  /// In en, this message translates to:
  /// **'PM'**
  String get programPm;

  /// No description provided for @programOpeningSession.
  ///
  /// In en, this message translates to:
  /// **'Opening Session'**
  String get programOpeningSession;

  /// No description provided for @programMainHall.
  ///
  /// In en, this message translates to:
  /// **'Main Hall'**
  String get programMainHall;

  /// No description provided for @programScientificSession1.
  ///
  /// In en, this message translates to:
  /// **'First Scientific Session'**
  String get programScientificSession1;

  /// No description provided for @programLunchBreak.
  ///
  /// In en, this message translates to:
  /// **'Lunch Break'**
  String get programLunchBreak;

  /// No description provided for @programNileHall.
  ///
  /// In en, this message translates to:
  /// **'Nile Hall'**
  String get programNileHall;

  /// No description provided for @programWorkshopDevices.
  ///
  /// In en, this message translates to:
  /// **'Workshop: Ingenious Devices'**
  String get programWorkshopDevices;

  /// No description provided for @programHallB.
  ///
  /// In en, this message translates to:
  /// **'Hall B'**
  String get programHallB;

  /// No description provided for @programBookFairVisit.
  ///
  /// In en, this message translates to:
  /// **'Book Fair Visit'**
  String get programBookFairVisit;

  /// No description provided for @programEgyptExhibitionCenter.
  ///
  /// In en, this message translates to:
  /// **'Egypt Exhibition Center'**
  String get programEgyptExhibitionCenter;

  /// No description provided for @programScientificSession3.
  ///
  /// In en, this message translates to:
  /// **'Third Scientific Session'**
  String get programScientificSession3;

  /// No description provided for @programScientificSession4.
  ///
  /// In en, this message translates to:
  /// **'Fourth Scientific Session'**
  String get programScientificSession4;

  /// No description provided for @programClosingSession.
  ///
  /// In en, this message translates to:
  /// **'Closing Session & Recommendations'**
  String get programClosingSession;

  /// No description provided for @programHonoringCeremony.
  ///
  /// In en, this message translates to:
  /// **'Awards Ceremony'**
  String get programHonoringCeremony;

  /// No description provided for @programNow.
  ///
  /// In en, this message translates to:
  /// **'Live now'**
  String get programNow;

  /// No description provided for @programYourTalk.
  ///
  /// In en, this message translates to:
  /// **'Your talk'**
  String get programYourTalk;

  /// No description provided for @sessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Session Details'**
  String get sessionTitle;

  /// No description provided for @sessionSpeakers.
  ///
  /// In en, this message translates to:
  /// **'Speakers'**
  String get sessionSpeakers;

  /// No description provided for @sessionSpeakerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} speaker} other{{n} speakers}}'**
  String sessionSpeakerCount(int count, String n);

  /// No description provided for @sessionEntryTicket.
  ///
  /// In en, this message translates to:
  /// **'Entry Ticket'**
  String get sessionEntryTicket;

  /// No description provided for @sessionCarAfter.
  ///
  /// In en, this message translates to:
  /// **'Car After Session'**
  String get sessionCarAfter;

  /// No description provided for @sessionScientific.
  ///
  /// In en, this message translates to:
  /// **'Scientific session'**
  String get sessionScientific;

  /// No description provided for @sessionDate.
  ///
  /// In en, this message translates to:
  /// **'Tue, 26 January'**
  String get sessionDate;

  /// No description provided for @sessionEndTime.
  ///
  /// In en, this message translates to:
  /// **'– 12:30 PM'**
  String get sessionEndTime;

  /// No description provided for @sessionChairLine.
  ///
  /// In en, this message translates to:
  /// **'Chair: Dr. Rami Al-Husseini'**
  String get sessionChairLine;

  /// No description provided for @sessionTalkLine.
  ///
  /// In en, this message translates to:
  /// **'11:20 AM · 10 min · Main podium'**
  String get sessionTalkLine;

  /// No description provided for @sessionCountdown.
  ///
  /// In en, this message translates to:
  /// **'2h'**
  String get sessionCountdown;

  /// No description provided for @sessionYourOrder.
  ///
  /// In en, this message translates to:
  /// **'Your place in the speaking order'**
  String get sessionYourOrder;

  /// No description provided for @sessionFirst.
  ///
  /// In en, this message translates to:
  /// **'1st'**
  String get sessionFirst;

  /// No description provided for @sessionYouThird.
  ///
  /// In en, this message translates to:
  /// **'You · 3rd'**
  String get sessionYouThird;

  /// No description provided for @sessionYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get sessionYou;

  /// No description provided for @sessionSpeaker1Initial.
  ///
  /// In en, this message translates to:
  /// **'R'**
  String get sessionSpeaker1Initial;

  /// No description provided for @sessionSpeaker1Name.
  ///
  /// In en, this message translates to:
  /// **'Prof. Rami Al-Husseini'**
  String get sessionSpeaker1Name;

  /// No description provided for @sessionSpeaker1Sub.
  ///
  /// In en, this message translates to:
  /// **'Session chair'**
  String get sessionSpeaker1Sub;

  /// No description provided for @sessionSpeaker2Initial.
  ///
  /// In en, this message translates to:
  /// **'O'**
  String get sessionSpeaker2Initial;

  /// No description provided for @sessionSpeaker2Name.
  ///
  /// In en, this message translates to:
  /// **'Dr. Omar Al-Shafei'**
  String get sessionSpeaker2Name;

  /// No description provided for @sessionSpeaker2Sub.
  ///
  /// In en, this message translates to:
  /// **'Paper: The Jurisprudence of Priorities in the Digital Age'**
  String get sessionSpeaker2Sub;

  /// No description provided for @sessionYourTalkSub.
  ///
  /// In en, this message translates to:
  /// **'Talk · 10 minutes'**
  String get sessionYourTalkSub;

  /// No description provided for @sessionSpeaker4Initial.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get sessionSpeaker4Initial;

  /// No description provided for @sessionSpeaker4Name.
  ///
  /// In en, this message translates to:
  /// **'Prof. Sami Al-Najjar'**
  String get sessionSpeaker4Name;

  /// No description provided for @sessionSpeaker4Sub.
  ///
  /// In en, this message translates to:
  /// **'Paper: Maqasid al-Sharia and Development'**
  String get sessionSpeaker4Sub;

  /// No description provided for @libraryEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Conference research'**
  String get libraryEyebrow;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @libraryFeaturedTitle.
  ///
  /// In en, this message translates to:
  /// **'Conference Proceedings'**
  String get libraryFeaturedTitle;

  /// No description provided for @libraryOnShelf.
  ///
  /// In en, this message translates to:
  /// **'On the shelf'**
  String get libraryOnShelf;

  /// No description provided for @libraryViewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get libraryViewAll;

  /// No description provided for @libraryNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get libraryNoResults;

  /// No description provided for @libraryFromConference.
  ///
  /// In en, this message translates to:
  /// **'From the conference'**
  String get libraryFromConference;

  /// No description provided for @libraryTileRecs.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get libraryTileRecs;

  /// No description provided for @libraryTileCertificate.
  ///
  /// In en, this message translates to:
  /// **'My Certificate'**
  String get libraryTileCertificate;

  /// No description provided for @libraryTileHonorees.
  ///
  /// In en, this message translates to:
  /// **'Honorees'**
  String get libraryTileHonorees;

  /// No description provided for @librarySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by title or researcher'**
  String get librarySearchHint;

  /// No description provided for @libraryPapers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{n} accepted paper} other{{n} accepted papers}}'**
  String libraryPapers(int count, String n);

  /// No description provided for @libraryReadNow.
  ///
  /// In en, this message translates to:
  /// **'Browse papers'**
  String get libraryReadNow;

  /// No description provided for @libraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No papers published yet'**
  String get libraryEmpty;

  /// No description provided for @libraryEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Accepted papers will appear here.'**
  String get libraryEmptyText;

  /// No description provided for @libraryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the papers.'**
  String get libraryLoadFailed;

  /// No description provided for @libraryNoFile.
  ///
  /// In en, this message translates to:
  /// **'This paper’s file is not available yet.'**
  String get libraryNoFile;

  /// No description provided for @libraryOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the paper. Please try again.'**
  String get libraryOpenFailed;

  /// No description provided for @libraryCoverLabel.
  ///
  /// In en, this message translates to:
  /// **'Proceedings'**
  String get libraryCoverLabel;

  /// No description provided for @readerDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Paper downloaded to Files'**
  String get readerDownloaded;

  /// No description provided for @readerDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get readerDownloading;

  /// No description provided for @readerDownload.
  ///
  /// In en, this message translates to:
  /// **'Download paper (PDF)'**
  String get readerDownload;

  /// No description provided for @readerPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String readerPageOf(String page, String total);

  /// No description provided for @readerPaper1Title.
  ///
  /// In en, this message translates to:
  /// **'The Jurisprudence of Priorities in Contemporary Discourse'**
  String get readerPaper1Title;

  /// No description provided for @readerPaper1Byline.
  ///
  /// In en, this message translates to:
  /// **'Dr. Salma Al-Rashed · Faculty of Islamic Studies'**
  String get readerPaper1Byline;

  /// No description provided for @readerPaper1Para1.
  ///
  /// In en, this message translates to:
  /// **'This paper examines the method of ordering priorities in contemporary religious discourse, showing how it puts first what deserves precedence and defers what may wait, in service of the higher objectives of Sharia: preserving faith, life, intellect, lineage and property.'**
  String get readerPaper1Para1;

  /// No description provided for @readerPaper1Para2.
  ///
  /// In en, this message translates to:
  /// **'The author presents applied cases from family, education and public life, showing how the jurisprudence of balancing helps address new questions, and how discourse can rest on ease and clarity without compromising fixed principles.'**
  String get readerPaper1Para2;

  /// No description provided for @readerPaper1Para3.
  ///
  /// In en, this message translates to:
  /// **'The study concludes that renewing discourse begins with an accurate understanding of reality, followed by a sound application of rulings that weighs consequences, customs and changing circumstances.'**
  String get readerPaper1Para3;

  /// No description provided for @readerPaper2Title.
  ///
  /// In en, this message translates to:
  /// **'Maqasid-Based Ijtihad and Contemporary Issues'**
  String get readerPaper2Title;

  /// No description provided for @readerPaper2Byline.
  ///
  /// In en, this message translates to:
  /// **'Dr. Omar Al-Husseini · Center for Sharia Research'**
  String get readerPaper2Byline;

  /// No description provided for @readerPaper2Para1.
  ///
  /// In en, this message translates to:
  /// **'This paper sets out the place of the higher objectives (maqasid) in ijtihad and highlights the safeguards that keep objective-based reasoning disciplined, so that it never becomes a pretext for suspending or bypassing the texts.'**
  String get readerPaper2Para1;

  /// No description provided for @readerPaper2Para2.
  ///
  /// In en, this message translates to:
  /// **'It looks at emerging questions in financial transactions and modern technology, and proposes a methodological framework that unites text, public interest and reality, drawing on the experience of fiqh academies.'**
  String get readerPaper2Para2;

  /// No description provided for @readerPaper2Para3.
  ///
  /// In en, this message translates to:
  /// **'It recommends establishing joint research units for interdisciplinary studies that connect specialists in the Sharia sciences with those in the humanities and applied sciences.'**
  String get readerPaper2Para3;

  /// No description provided for @readerPaper3Title.
  ///
  /// In en, this message translates to:
  /// **'Muslim Scholars and the Making of Machines'**
  String get readerPaper3Title;

  /// No description provided for @readerPaper3Byline.
  ///
  /// In en, this message translates to:
  /// **'Dr. Yasser Al-Najjar · Department of History of Science'**
  String get readerPaper3Byline;

  /// No description provided for @readerPaper3Para1.
  ///
  /// In en, this message translates to:
  /// **'The paper reviews the contributions of Muslim scholars to the science of ingenious devices, among them Badi\' al-Zaman al-Jazari, who combined knowledge and practice and described his machines precisely enough for them to be built and reconstructed.'**
  String get readerPaper3Para1;

  /// No description provided for @readerPaper3Para2.
  ///
  /// In en, this message translates to:
  /// **'The author analyzes how books on machines were written, relying on drawing, experiment and measurement, revealing an early scientific spirit that preceded many later renaissances.'**
  String get readerPaper3Para2;

  /// No description provided for @readerPaper3Para3.
  ///
  /// In en, this message translates to:
  /// **'It closes with a call to revive this heritage in school curricula and to link it with modern engineering and innovation.'**
  String get readerPaper3Para3;

  /// No description provided for @readerPaper4Title.
  ///
  /// In en, this message translates to:
  /// **'Moderation as a Path to Coexistence'**
  String get readerPaper4Title;

  /// No description provided for @readerPaper4Byline.
  ///
  /// In en, this message translates to:
  /// **'Dr. Hala Abdel Rahman · Faculty of Fundamentals of Religion'**
  String get readerPaper4Byline;

  /// No description provided for @readerPaper4Para1.
  ///
  /// In en, this message translates to:
  /// **'This study explores moderation (wasatiyya) as a comprehensive approach to thought and conduct, grounds it in the Quran, the Sunnah and the sayings of the imams, and shows its role in building cohesive societies.'**
  String get readerPaper4Para1;

  /// No description provided for @readerPaper4Para2.
  ///
  /// In en, this message translates to:
  /// **'The study addresses forms of extremism and negligence, and proposes practical ways to spread a culture of dialogue and respect for diversity through religious, educational and media institutions.'**
  String get readerPaper4Para2;

  /// No description provided for @readerPaper4Para3.
  ///
  /// In en, this message translates to:
  /// **'It concludes that moderation is not a compromise between two extremes, but the justice and goodness with which God described this nation.'**
  String get readerPaper4Para3;

  /// No description provided for @recsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get recsFilterAll;

  /// No description provided for @recsFilterScientific.
  ///
  /// In en, this message translates to:
  /// **'Scientific'**
  String get recsFilterScientific;

  /// No description provided for @recsFilterCultural.
  ///
  /// In en, this message translates to:
  /// **'Cultural'**
  String get recsFilterCultural;

  /// No description provided for @recsFilterInstitutional.
  ///
  /// In en, this message translates to:
  /// **'Institutional'**
  String get recsFilterInstitutional;

  /// No description provided for @recsItem1.
  ///
  /// In en, this message translates to:
  /// **'Create a unified digital database of manuscripts on science and machines in Islamic civilization.'**
  String get recsItem1;

  /// No description provided for @recsItem2.
  ///
  /// In en, this message translates to:
  /// **'Include the lives of Muslim inventors in school curricula and link them to modern innovation.'**
  String get recsItem2;

  /// No description provided for @recsItem3.
  ///
  /// In en, this message translates to:
  /// **'Support rebuilding historical machines and working models in universities and research centers.'**
  String get recsItem3;

  /// No description provided for @recsItem4.
  ///
  /// In en, this message translates to:
  /// **'Establish an annual award in the conference\'s name for young innovators in the Muslim world.'**
  String get recsItem4;

  /// No description provided for @recsSaved.
  ///
  /// In en, this message translates to:
  /// **'Recommendations document saved'**
  String get recsSaved;

  /// No description provided for @recsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Closing Session · 27 January'**
  String get recsEyebrow;

  /// No description provided for @recsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recsTitle;

  /// No description provided for @recsDownload.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get recsDownload;

  /// No description provided for @recsShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get recsShare;

  /// No description provided for @recsLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Recommendations link copied'**
  String get recsLinkCopied;

  /// No description provided for @recsIssuedBy.
  ///
  /// In en, this message translates to:
  /// **'recommendations issued by'**
  String get recsIssuedBy;

  /// No description provided for @recsConferenceName.
  ///
  /// In en, this message translates to:
  /// **'The 37th International Conference'**
  String get recsConferenceName;

  /// No description provided for @recsConferenceTheme.
  ///
  /// In en, this message translates to:
  /// **'“Inventors in Islam”'**
  String get recsConferenceTheme;

  /// No description provided for @recsItemCopied.
  ///
  /// In en, this message translates to:
  /// **'Recommendation {number} copied'**
  String recsItemCopied(String number);

  /// No description provided for @certEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Official document'**
  String get certEyebrow;

  /// No description provided for @certTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate of Participation'**
  String get certTitle;

  /// No description provided for @certDownload.
  ///
  /// In en, this message translates to:
  /// **'Open certificate (PDF)'**
  String get certDownload;

  /// No description provided for @certCouncil.
  ///
  /// In en, this message translates to:
  /// **'Supreme Council for Islamic Affairs'**
  String get certCouncil;

  /// No description provided for @certHeading.
  ///
  /// In en, this message translates to:
  /// **'Certificate of Participation'**
  String get certHeading;

  /// No description provided for @certCertifies.
  ///
  /// In en, this message translates to:
  /// **'Issued to'**
  String get certCertifies;

  /// No description provided for @certFor.
  ///
  /// In en, this message translates to:
  /// **'for the paper accepted at the 37th International Conference'**
  String get certFor;

  /// No description provided for @certNone.
  ///
  /// In en, this message translates to:
  /// **'No certificate issued yet'**
  String get certNone;

  /// No description provided for @certNoneText.
  ///
  /// In en, this message translates to:
  /// **'Certificates are issued to researchers whose papers were accepted.'**
  String get certNoneText;

  /// No description provided for @certLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your certificate.'**
  String get certLoadFailed;

  /// No description provided for @certOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the certificate. Please try again.'**
  String get certOpenFailed;

  /// No description provided for @teamEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Around the clock'**
  String get teamEyebrow;

  /// No description provided for @teamTitle.
  ///
  /// In en, this message translates to:
  /// **'Your service team'**
  String get teamTitle;

  /// No description provided for @teamCalling.
  ///
  /// In en, this message translates to:
  /// **'Calling {who}…'**
  String teamCalling(String who);

  /// No description provided for @teamChatOpened.
  ///
  /// In en, this message translates to:
  /// **'Chat opened with {who}'**
  String teamChatOpened(String who);

  /// No description provided for @teamWhoCoordinator.
  ///
  /// In en, this message translates to:
  /// **'your coordinator'**
  String get teamWhoCoordinator;

  /// No description provided for @teamWhoDriver.
  ///
  /// In en, this message translates to:
  /// **'the driver'**
  String get teamWhoDriver;

  /// No description provided for @teamWhoReception.
  ///
  /// In en, this message translates to:
  /// **'reception'**
  String get teamWhoReception;

  /// No description provided for @teamWhoOps.
  ///
  /// In en, this message translates to:
  /// **'the Operations Room'**
  String get teamWhoOps;

  /// No description provided for @teamOthers.
  ///
  /// In en, this message translates to:
  /// **'Rest of the team'**
  String get teamOthers;

  /// No description provided for @teamDriverInitial.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get teamDriverInitial;

  /// No description provided for @teamOpsInitial.
  ///
  /// In en, this message translates to:
  /// **'O'**
  String get teamOpsInitial;

  /// No description provided for @teamDriverSub.
  ///
  /// In en, this message translates to:
  /// **'Driver · Car {plate}'**
  String teamDriverSub(String plate);

  /// No description provided for @teamOpsName.
  ///
  /// In en, this message translates to:
  /// **'Operations Room'**
  String get teamOpsName;

  /// No description provided for @teamOpsSub.
  ///
  /// In en, this message translates to:
  /// **'For all requests and inquiries'**
  String get teamOpsSub;

  /// No description provided for @teamDriverLabel.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get teamDriverLabel;

  /// No description provided for @teamReceptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Reception'**
  String get teamReceptionLabel;

  /// No description provided for @teamOpsLabel.
  ///
  /// In en, this message translates to:
  /// **'Operations'**
  String get teamOpsLabel;

  /// No description provided for @teamCoordinatorRole.
  ///
  /// In en, this message translates to:
  /// **'Your personal coordinator'**
  String get teamCoordinatorRole;

  /// No description provided for @teamAvailableNow.
  ///
  /// In en, this message translates to:
  /// **'Available now'**
  String get teamAvailableNow;

  /// No description provided for @teamDirectContact.
  ///
  /// In en, this message translates to:
  /// **'Reach your coordinator directly'**
  String get teamDirectContact;

  /// No description provided for @teamRepliesInMinutes.
  ///
  /// In en, this message translates to:
  /// **'Replies within minutes'**
  String get teamRepliesInMinutes;

  /// No description provided for @chatEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Stay in touch'**
  String get chatEyebrow;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @chatGeneralChip.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get chatGeneralChip;

  /// No description provided for @chatOpsChip.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get chatOpsChip;

  /// No description provided for @chatOpsPreview.
  ///
  /// In en, this message translates to:
  /// **'Urgent requests and inquiries, around the clock'**
  String get chatOpsPreview;

  /// No description provided for @chatCoordinatorChip.
  ///
  /// In en, this message translates to:
  /// **'Coordinator'**
  String get chatCoordinatorChip;

  /// No description provided for @chatNote.
  ///
  /// In en, this message translates to:
  /// **'The general chat connects conference guests and the organizing committee. Messages are moderated; you can mute notifications in Settings.'**
  String get chatNote;

  /// No description provided for @opsTitle.
  ///
  /// In en, this message translates to:
  /// **'Operations Room'**
  String get opsTitle;

  /// No description provided for @opsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Available 24/7 · Usually replies within minutes'**
  String get opsSubtitle;

  /// No description provided for @opsReply1.
  ///
  /// In en, this message translates to:
  /// **'We have received your message, and a team member is following up now.'**
  String get opsReply1;

  /// No description provided for @opsReply2.
  ///
  /// In en, this message translates to:
  /// **'Your request has been passed to the relevant team; we will update you within minutes.'**
  String get opsReply2;

  /// No description provided for @opsReply3.
  ///
  /// In en, this message translates to:
  /// **'Thank you. The note has been added to your request.'**
  String get opsReply3;

  /// No description provided for @opsGeneralTitle.
  ///
  /// In en, this message translates to:
  /// **'Conference general chat'**
  String get opsGeneralTitle;

  /// No description provided for @opsGeneralSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Conference guests and the organizing committee'**
  String get opsGeneralSubtitle;

  /// No description provided for @opsCommittee.
  ///
  /// In en, this message translates to:
  /// **'Organizing Committee'**
  String get opsCommittee;

  /// No description provided for @opsGeneralReply1.
  ///
  /// In en, this message translates to:
  /// **'Thank you for sharing. The conference team has reviewed your message.'**
  String get opsGeneralReply1;

  /// No description provided for @opsGeneralReply2.
  ///
  /// In en, this message translates to:
  /// **'Welcome. Any program updates will be announced here.'**
  String get opsGeneralReply2;

  /// No description provided for @opsCoordinatorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your personal coordinator · Online now'**
  String get opsCoordinatorSubtitle;

  /// No description provided for @opsCoordinatorReply1.
  ///
  /// In en, this message translates to:
  /// **'Certainly, I\'ll see to it right away and get back to you.'**
  String get opsCoordinatorReply1;

  /// No description provided for @opsCoordinatorReply2.
  ///
  /// In en, this message translates to:
  /// **'I\'m on my way and will be with you in a few minutes.'**
  String get opsCoordinatorReply2;

  /// No description provided for @opsTypeStay.
  ///
  /// In en, this message translates to:
  /// **'Accommodation inquiry'**
  String get opsTypeStay;

  /// No description provided for @opsTypeTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport inquiry'**
  String get opsTypeTransport;

  /// No description provided for @opsTypeProgram.
  ///
  /// In en, this message translates to:
  /// **'Program inquiry'**
  String get opsTypeProgram;

  /// No description provided for @opsTypeSpecial.
  ///
  /// In en, this message translates to:
  /// **'Special request'**
  String get opsTypeSpecial;

  /// No description provided for @opsQuickUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent request'**
  String get opsQuickUrgent;

  /// No description provided for @opsQuickCar.
  ///
  /// In en, this message translates to:
  /// **'Problem with the car'**
  String get opsQuickCar;

  /// No description provided for @opsSeedOps1.
  ///
  /// In en, this message translates to:
  /// **'Peace be upon you. Could my stay be extended by one more night after the conference?'**
  String get opsSeedOps1;

  /// No description provided for @opsSeedOps2.
  ///
  /// In en, this message translates to:
  /// **'And peace be upon you, Your Excellency. We have passed your request to the hotel management and will reply within an hour.'**
  String get opsSeedOps2;

  /// No description provided for @opsSeedOpsStatus.
  ///
  /// In en, this message translates to:
  /// **'Request status: In progress · No. 204'**
  String get opsSeedOpsStatus;

  /// No description provided for @opsSeedOps3.
  ///
  /// In en, this message translates to:
  /// **'Your extension until 29 January is approved; {room} stays the same.'**
  String opsSeedOps3(String room);

  /// No description provided for @opsSeedGeneral1.
  ///
  /// In en, this message translates to:
  /// **'Welcome, guests of the 37th International Conference.'**
  String get opsSeedGeneral1;

  /// No description provided for @opsSeedGeneral2.
  ///
  /// In en, this message translates to:
  /// **'The opening session starts at 10:00 AM in the main hall'**
  String get opsSeedGeneral2;

  /// No description provided for @opsSeedCoordinator1.
  ///
  /// In en, this message translates to:
  /// **'When will the car arrive?'**
  String get opsSeedCoordinator1;

  /// No description provided for @opsSeedCoordinator2.
  ///
  /// In en, this message translates to:
  /// **'Your car is waiting at Gate 2'**
  String get opsSeedCoordinator2;

  /// No description provided for @opsTyping.
  ///
  /// In en, this message translates to:
  /// **'Typing…'**
  String get opsTyping;

  /// No description provided for @opsInquiryType.
  ///
  /// In en, this message translates to:
  /// **'Inquiry type'**
  String get opsInquiryType;

  /// No description provided for @opsAttachUnavailable.
  ///
  /// In en, this message translates to:
  /// **'File attachments aren\'t available in the demo'**
  String get opsAttachUnavailable;

  /// No description provided for @opsComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message…'**
  String get opsComposerHint;

  /// No description provided for @contactEyebrow.
  ///
  /// In en, this message translates to:
  /// **'We\'re here for you'**
  String get contactEyebrow;

  /// No description provided for @contactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contactTitle;

  /// No description provided for @contactHotlineTitle.
  ///
  /// In en, this message translates to:
  /// **'VIP hotline'**
  String get contactHotlineTitle;

  /// No description provided for @contactHotlineHours.
  ///
  /// In en, this message translates to:
  /// **'Available 24 hours throughout the conference'**
  String get contactHotlineHours;

  /// No description provided for @contactCallingHotline.
  ///
  /// In en, this message translates to:
  /// **'Calling the hotline 16000…'**
  String get contactCallingHotline;

  /// No description provided for @contactChannelsHeading.
  ///
  /// In en, this message translates to:
  /// **'Or choose a channel'**
  String get contactChannelsHeading;

  /// No description provided for @contactOpsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask the Operations Room'**
  String get contactOpsTitle;

  /// No description provided for @contactOpsSub.
  ///
  /// In en, this message translates to:
  /// **'Replies within 10 minutes'**
  String get contactOpsSub;

  /// No description provided for @contactCoordinatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Your personal coordinator'**
  String get contactCoordinatorTitle;

  /// No description provided for @contactEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get contactEmailTitle;

  /// No description provided for @contactEmailCopied.
  ///
  /// In en, this message translates to:
  /// **'Email address copied'**
  String get contactEmailCopied;

  /// No description provided for @contactFaqTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get contactFaqTitle;

  /// No description provided for @contactFaq1Q.
  ///
  /// In en, this message translates to:
  /// **'How do I request a car to a private destination?'**
  String get contactFaq1Q;

  /// No description provided for @contactFaq1A.
  ///
  /// In en, this message translates to:
  /// **'On the home screen, choose “Request a car”, then set the destination and time. The Operations Room will assign the nearest car.'**
  String get contactFaq1A;

  /// No description provided for @contactFaq2Q.
  ///
  /// In en, this message translates to:
  /// **'Where can I find my seat?'**
  String get contactFaq2Q;

  /// No description provided for @contactFaq2A.
  ///
  /// In en, this message translates to:
  /// **'Your hall, row and seat number appear on your entry ticket and on the venue map, once your seat is assigned.'**
  String get contactFaq2A;

  /// No description provided for @contactFaq3Q.
  ///
  /// In en, this message translates to:
  /// **'When is the participation certificate issued?'**
  String get contactFaq3Q;

  /// No description provided for @contactFaq3A.
  ///
  /// In en, this message translates to:
  /// **'It is issued to researchers whose papers were accepted. Once issued, you can open it from the “Participation certificate” section.'**
  String get contactFaq3A;

  /// No description provided for @honoreesEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Honors ceremony · Closing session'**
  String get honoreesEyebrow;

  /// No description provided for @honoreesTitle.
  ///
  /// In en, this message translates to:
  /// **'Honored figures'**
  String get honoreesTitle;

  /// No description provided for @honoreesListHeading.
  ///
  /// In en, this message translates to:
  /// **'Honorees'**
  String get honoreesListHeading;

  /// No description provided for @honoreesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{countText} honoree} other{{countText} honorees}}'**
  String honoreesCount(int count, String countText);

  /// No description provided for @honoreesAwardCreativity.
  ///
  /// In en, this message translates to:
  /// **'Creativity Award'**
  String get honoreesAwardCreativity;

  /// No description provided for @honoreesAwardLeadership.
  ///
  /// In en, this message translates to:
  /// **'Scientific Leadership Award'**
  String get honoreesAwardLeadership;

  /// No description provided for @honoreesAwardHeritage.
  ///
  /// In en, this message translates to:
  /// **'Heritage Service Award'**
  String get honoreesAwardHeritage;

  /// No description provided for @honoreesSpecialChip.
  ///
  /// In en, this message translates to:
  /// **'Special honor'**
  String get honoreesSpecialChip;

  /// No description provided for @honoreesSpecialLetter.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get honoreesSpecialLetter;

  /// No description provided for @honoreesSpecialName.
  ///
  /// In en, this message translates to:
  /// **'Prof. Ahmed Al-Farouqi'**
  String get honoreesSpecialName;

  /// No description provided for @honoreesSpecialOrg.
  ///
  /// In en, this message translates to:
  /// **'Head, History of Science Society · Egypt'**
  String get honoreesSpecialOrg;

  /// No description provided for @honoreesSpecialCitation.
  ///
  /// In en, this message translates to:
  /// **'For reviving the legacy of Muslim inventors'**
  String get honoreesSpecialCitation;

  /// No description provided for @honoreesCitation.
  ///
  /// In en, this message translates to:
  /// **'Recipient of the {award} for distinguished work'**
  String honoreesCitation(String award);

  /// No description provided for @honoree1Letter.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get honoree1Letter;

  /// No description provided for @honoree1Name.
  ///
  /// In en, this message translates to:
  /// **'Dr. Mazen Al-Sharif'**
  String get honoree1Name;

  /// No description provided for @honoree1Org.
  ///
  /// In en, this message translates to:
  /// **'Inventor · Egypt'**
  String get honoree1Org;

  /// No description provided for @honoree2Letter.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get honoree2Letter;

  /// No description provided for @honoree2Name.
  ///
  /// In en, this message translates to:
  /// **'Prof. Aisha Al-Badri'**
  String get honoree2Name;

  /// No description provided for @honoree2Org.
  ///
  /// In en, this message translates to:
  /// **'History of Science · Tunisia'**
  String get honoree2Org;

  /// No description provided for @honoree3Letter.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get honoree3Letter;

  /// No description provided for @honoree3Name.
  ///
  /// In en, this message translates to:
  /// **'Dr. Fahd Al-Otaibi'**
  String get honoree3Name;

  /// No description provided for @honoree3Org.
  ///
  /// In en, this message translates to:
  /// **'Manuscript Editing · Saudi Arabia'**
  String get honoree3Org;

  /// No description provided for @honoree4Letter.
  ///
  /// In en, this message translates to:
  /// **'H'**
  String get honoree4Letter;

  /// No description provided for @honoree4Name.
  ///
  /// In en, this message translates to:
  /// **'Eng. Hassan Al-Amin'**
  String get honoree4Name;

  /// No description provided for @honoree4Org.
  ///
  /// In en, this message translates to:
  /// **'Mechanical Engineering · Sudan'**
  String get honoree4Org;

  /// No description provided for @honoree5Letter.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get honoree5Letter;

  /// No description provided for @honoree5Name.
  ///
  /// In en, this message translates to:
  /// **'Prof. Salma Al-Naqib'**
  String get honoree5Name;

  /// No description provided for @honoree5Org.
  ///
  /// In en, this message translates to:
  /// **'History of Medicine · Jordan'**
  String get honoree5Org;

  /// No description provided for @honoree6Letter.
  ///
  /// In en, this message translates to:
  /// **'Y'**
  String get honoree6Letter;

  /// No description provided for @honoree6Name.
  ///
  /// In en, this message translates to:
  /// **'Dr. Yahya Al-Zahrani'**
  String get honoree6Name;

  /// No description provided for @honoree6Org.
  ///
  /// In en, this message translates to:
  /// **'Manuscript Libraries · Yemen'**
  String get honoree6Org;

  /// No description provided for @fairEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Side visit · Cairo International Book Fair'**
  String get fairEyebrow;

  /// No description provided for @fairTitle.
  ///
  /// In en, this message translates to:
  /// **'Book Fair'**
  String get fairTitle;

  /// No description provided for @fairDateMonth.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get fairDateMonth;

  /// No description provided for @fairDateDay.
  ///
  /// In en, this message translates to:
  /// **'26'**
  String get fairDateDay;

  /// No description provided for @fairDateWeekday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get fairDateWeekday;

  /// No description provided for @fairHeroTimePlace.
  ///
  /// In en, this message translates to:
  /// **'4:30 PM · Egypt Exhibition Center'**
  String get fairHeroTimePlace;

  /// No description provided for @fairHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Private tour for conference guests'**
  String get fairHeroTitle;

  /// No description provided for @fairProgramHeading.
  ///
  /// In en, this message translates to:
  /// **'Visit program'**
  String get fairProgramHeading;

  /// No description provided for @fairStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Arrival and reception'**
  String get fairStep1Title;

  /// No description provided for @fairStep1Sub.
  ///
  /// In en, this message translates to:
  /// **'VIP gate'**
  String get fairStep1Sub;

  /// No description provided for @fairStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Supreme Council pavilion'**
  String get fairStep2Title;

  /// No description provided for @fairStep2Sub.
  ///
  /// In en, this message translates to:
  /// **'Conference publications and selected manuscripts'**
  String get fairStep2Sub;

  /// No description provided for @fairStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Inventors\' corner'**
  String get fairStep3Title;

  /// No description provided for @fairStep3Sub.
  ///
  /// In en, this message translates to:
  /// **'Models of al-Jazari\'s machines'**
  String get fairStep3Sub;

  /// No description provided for @fairStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Return to the hotel'**
  String get fairStep4Title;

  /// No description provided for @fairStep4Sub.
  ///
  /// In en, this message translates to:
  /// **'Your car will be waiting'**
  String get fairStep4Sub;

  /// No description provided for @fairGiftToast.
  ///
  /// In en, this message translates to:
  /// **'The gift will be presented at the Council pavilion'**
  String get fairGiftToast;

  /// No description provided for @fairConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm attendance'**
  String get fairConfirm;

  /// No description provided for @fairConfirmedToast.
  ///
  /// In en, this message translates to:
  /// **'Your attendance on the tour is confirmed'**
  String get fairConfirmedToast;

  /// No description provided for @fairMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get fairMap;

  /// No description provided for @fairConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Attendance confirmed'**
  String get fairConfirmed;

  /// No description provided for @fairGiftTitle.
  ///
  /// In en, this message translates to:
  /// **'Conference gift'**
  String get fairGiftTitle;

  /// No description provided for @fairGiftDesc.
  ///
  /// In en, this message translates to:
  /// **'A Council edition of al-Jazari\'s “Book of Ingenious Devices”'**
  String get fairGiftDesc;

  /// No description provided for @carReqMyRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get carReqMyRequests;

  /// No description provided for @carReqService.
  ///
  /// In en, this message translates to:
  /// **'Transport service'**
  String get carReqService;

  /// No description provided for @carReqWhereTo.
  ///
  /// In en, this message translates to:
  /// **'Where to?'**
  String get carReqWhereTo;

  /// No description provided for @carReqInfo.
  ///
  /// In en, this message translates to:
  /// **'Operations will review your request, assign the nearest available car and notify you of the details.'**
  String get carReqInfo;

  /// No description provided for @carReqSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get carReqSending;

  /// No description provided for @carReqConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm request'**
  String get carReqConfirm;

  /// No description provided for @carReqDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get carReqDestination;

  /// No description provided for @carReqDestinationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Al Masa Hotel · Main entrance'**
  String get carReqDestinationHint;

  /// No description provided for @carReqMapsLink.
  ///
  /// In en, this message translates to:
  /// **'Google Maps link to the destination'**
  String get carReqMapsLink;

  /// No description provided for @carReqPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get carReqPaste;

  /// No description provided for @carReqDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get carReqDate;

  /// No description provided for @carReqDateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get carReqDateToday;

  /// No description provided for @carReqStart.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get carReqStart;

  /// No description provided for @carReqEnd.
  ///
  /// In en, this message translates to:
  /// **'End time'**
  String get carReqEnd;

  /// No description provided for @carReqChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get carReqChoose;

  /// No description provided for @carReqOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get carReqOptional;

  /// No description provided for @carReqNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get carReqNotesLabel;

  /// No description provided for @carReqNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Anything that helps the operations room'**
  String get carReqNotesHint;

  /// No description provided for @carReqCairoTime.
  ///
  /// In en, this message translates to:
  /// **'All times are Cairo time.'**
  String get carReqCairoTime;

  /// No description provided for @carReqErrDestination.
  ///
  /// In en, this message translates to:
  /// **'Enter the destination.'**
  String get carReqErrDestination;

  /// No description provided for @carReqErrMapsInvalid.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t a Google Maps link.'**
  String get carReqErrMapsInvalid;

  /// No description provided for @carReqErrDatePast.
  ///
  /// In en, this message translates to:
  /// **'The date can\'t be in the past.'**
  String get carReqErrDatePast;

  /// No description provided for @carReqErrStartRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a start time.'**
  String get carReqErrStartRequired;

  /// No description provided for @carReqErrStartPast.
  ///
  /// In en, this message translates to:
  /// **'That start time has passed. Choose a later one.'**
  String get carReqErrStartPast;

  /// No description provided for @carReqErrAfterReturn.
  ///
  /// In en, this message translates to:
  /// **'This is after your return flight. Choose an earlier time.'**
  String get carReqErrAfterReturn;

  /// No description provided for @carReqErrEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end time must be after the start time.'**
  String get carReqErrEndBeforeStart;

  /// No description provided for @carReqErrSend.
  ///
  /// In en, this message translates to:
  /// **'The request could not be sent. Please try again.'**
  String get carReqErrSend;

  /// No description provided for @carReqErrNotReady.
  ///
  /// In en, this message translates to:
  /// **'Car requests are not available yet.'**
  String get carReqErrNotReady;

  /// No description provided for @reqSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Car request'**
  String get reqSentTitle;

  /// No description provided for @reqSentHeadline.
  ///
  /// In en, this message translates to:
  /// **'Request sent'**
  String get reqSentHeadline;

  /// No description provided for @reqSentBody.
  ///
  /// In en, this message translates to:
  /// **'Operations is reviewing your request. You will be notified of the car and driver details.'**
  String get reqSentBody;

  /// No description provided for @reqSentTrack.
  ///
  /// In en, this message translates to:
  /// **'Track request'**
  String get reqSentTrack;

  /// No description provided for @reqSentBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to home'**
  String get reqSentBackHome;

  /// No description provided for @reqSentRequestNo.
  ///
  /// In en, this message translates to:
  /// **'Request no.'**
  String get reqSentRequestNo;

  /// No description provided for @reqSentStepReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reqSentStepReview;

  /// No description provided for @reqSentStepAssign.
  ///
  /// In en, this message translates to:
  /// **'Car assigned'**
  String get reqSentStepAssign;

  /// No description provided for @reqSentStepNotify.
  ///
  /// In en, this message translates to:
  /// **'Driver details'**
  String get reqSentStepNotify;

  /// No description provided for @myReqSection.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get myReqSection;

  /// No description provided for @myReqTitle.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get myReqTitle;

  /// No description provided for @myReqNewCar.
  ///
  /// In en, this message translates to:
  /// **'New car request'**
  String get myReqNewCar;

  /// No description provided for @myReqActiveNo.
  ///
  /// In en, this message translates to:
  /// **'Request no. {no}'**
  String myReqActiveNo(String no);

  /// No description provided for @myCarSection.
  ///
  /// In en, this message translates to:
  /// **'Your assigned car'**
  String get myCarSection;

  /// No description provided for @myCarTitle.
  ///
  /// In en, this message translates to:
  /// **'My car'**
  String get myCarTitle;

  /// No description provided for @myCarCalling.
  ///
  /// In en, this message translates to:
  /// **'Calling the driver…'**
  String get myCarCalling;

  /// No description provided for @myCarChatOpened.
  ///
  /// In en, this message translates to:
  /// **'Chat with the driver opened'**
  String get myCarChatOpened;

  /// No description provided for @myCarTrack.
  ///
  /// In en, this message translates to:
  /// **'Track car'**
  String get myCarTrack;

  /// No description provided for @myCarOtherDestination.
  ///
  /// In en, this message translates to:
  /// **'Request a car elsewhere'**
  String get myCarOtherDestination;

  /// No description provided for @myCarPlateBand.
  ///
  /// In en, this message translates to:
  /// **'مصر EGYPT'**
  String get myCarPlateBand;

  /// No description provided for @myCarDriverInitial.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get myCarDriverInitial;

  /// No description provided for @myCarDriverRole.
  ///
  /// In en, this message translates to:
  /// **'Your driver throughout the conference'**
  String get myCarDriverRole;

  /// No description provided for @carTrackTitle.
  ///
  /// In en, this message translates to:
  /// **'Car tracking'**
  String get carTrackTitle;

  /// No description provided for @carTrackShareSpot.
  ///
  /// In en, this message translates to:
  /// **'Share waiting point'**
  String get carTrackShareSpot;

  /// No description provided for @carTrackShared.
  ///
  /// In en, this message translates to:
  /// **'Waiting point shared with the driver'**
  String get carTrackShared;

  /// No description provided for @carTrackMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{minute} other{minutes}}'**
  String carTrackMinutes(int count);

  /// No description provided for @carTrackOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'On its way to you'**
  String get carTrackOnTheWay;

  /// No description provided for @carTrackArrives.
  ///
  /// In en, this message translates to:
  /// **'Arrives {time}'**
  String carTrackArrives(String time);

  /// No description provided for @carTrackDistance.
  ///
  /// In en, this message translates to:
  /// **'2.4 km · via the Nile Corniche'**
  String get carTrackDistance;

  /// No description provided for @carTrackManualNote.
  ///
  /// In en, this message translates to:
  /// **'Location is updated manually by operations'**
  String get carTrackManualNote;

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Venue map'**
  String get mapTitle;

  /// No description provided for @mapTabVenue.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get mapTabVenue;

  /// No description provided for @mapTabHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get mapTabHotel;

  /// No description provided for @mapTabExhibition.
  ///
  /// In en, this message translates to:
  /// **'Exhibition'**
  String get mapTabExhibition;

  /// No description provided for @mapComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Map coming soon'**
  String get mapComingSoon;

  /// No description provided for @mapYourSeat.
  ///
  /// In en, this message translates to:
  /// **'Your seat'**
  String get mapYourSeat;

  /// No description provided for @mapMainHall.
  ///
  /// In en, this message translates to:
  /// **'Main Hall'**
  String get mapMainHall;

  /// No description provided for @mapHall.
  ///
  /// In en, this message translates to:
  /// **'Hall {number}'**
  String mapHall(String number);

  /// No description provided for @mapVipHall.
  ///
  /// In en, this message translates to:
  /// **'VIP Hall'**
  String get mapVipHall;

  /// No description provided for @mapLounge.
  ///
  /// In en, this message translates to:
  /// **'Lounge & Prayer'**
  String get mapLounge;

  /// No description provided for @accountMenuLightMode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get accountMenuLightMode;

  /// No description provided for @accountMenuGlassMode.
  ///
  /// In en, this message translates to:
  /// **'Glass Mode'**
  String get accountMenuGlassMode;

  /// No description provided for @bioFingerprint.
  ///
  /// In en, this message translates to:
  /// **'fingerprint'**
  String get bioFingerprint;

  /// No description provided for @bioFaceId.
  ///
  /// In en, this message translates to:
  /// **'Face ID'**
  String get bioFaceId;

  /// No description provided for @bioLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign in with {method}'**
  String bioLogin(String method);

  /// No description provided for @bioPromptTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on {method} sign-in?'**
  String bioPromptTitle(String method);

  /// No description provided for @bioPromptBody.
  ///
  /// In en, this message translates to:
  /// **'Next time you can sign in with your {method} instead of typing your password. You can turn it off at any time in My Account.'**
  String bioPromptBody(String method);

  /// No description provided for @bioEnable.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get bioEnable;

  /// No description provided for @bioNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get bioNotNow;

  /// No description provided for @bioReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it is you to sign in'**
  String get bioReason;

  /// No description provided for @bioEnabled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in with {method} is on'**
  String bioEnabled(String method);

  /// No description provided for @bioDisabled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in with {method} is off'**
  String bioDisabled(String method);

  /// No description provided for @bioExpired.
  ///
  /// In en, this message translates to:
  /// **'To keep your account safe, please sign in with your password this time.'**
  String get bioExpired;

  /// No description provided for @bioLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Unlock your phone with its passcode, then try again.'**
  String get bioLocked;

  /// No description provided for @bioFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm your identity. Try again or use your password.'**
  String get bioFailed;

  /// No description provided for @myReqFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get myReqFilterAll;

  /// No description provided for @myReqEmpty.
  ///
  /// In en, this message translates to:
  /// **'No requests yet. Request a car and it will show here.'**
  String get myReqEmpty;

  /// No description provided for @myReqEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No requests with this status.'**
  String get myReqEmptyFiltered;

  /// No description provided for @myReqLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your requests.'**
  String get myReqLoadFailed;

  /// No description provided for @myReqRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get myReqRetry;

  /// No description provided for @reqStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get reqStatusPending;

  /// No description provided for @reqStatusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get reqStatusUnderReview;

  /// No description provided for @reqStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get reqStatusApproved;

  /// No description provided for @reqStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get reqStatusRejected;

  /// No description provided for @reqStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get reqStatusClosed;

  /// No description provided for @reqStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get reqStatusCancelled;

  /// No description provided for @reqDetWhen.
  ///
  /// In en, this message translates to:
  /// **'Trip time'**
  String get reqDetWhen;

  /// No description provided for @reqDetOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get reqDetOpenMap;

  /// No description provided for @reqDetMapFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get reqDetMapFailed;

  /// No description provided for @reqDetRejectReason.
  ///
  /// In en, this message translates to:
  /// **'Reason for rejection'**
  String get reqDetRejectReason;

  /// No description provided for @reqDetNoReason.
  ///
  /// In en, this message translates to:
  /// **'The operations room gave no reason.'**
  String get reqDetNoReason;

  /// No description provided for @reqDetOpsReply.
  ///
  /// In en, this message translates to:
  /// **'Operations room reply'**
  String get reqDetOpsReply;

  /// No description provided for @reqDetEta.
  ///
  /// In en, this message translates to:
  /// **'Car expected at'**
  String get reqDetEta;

  /// No description provided for @reqDetCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get reqDetCar;

  /// No description provided for @reqDetPlate.
  ///
  /// In en, this message translates to:
  /// **'Plate'**
  String get reqDetPlate;

  /// No description provided for @reqDetDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get reqDetDriver;

  /// No description provided for @reqDetDriverPhone.
  ///
  /// In en, this message translates to:
  /// **'Driver’s Phone'**
  String get reqDetDriverPhone;

  /// No description provided for @reqDetFinal.
  ///
  /// In en, this message translates to:
  /// **'This request has ended and can\'t be changed.'**
  String get reqDetFinal;

  /// No description provided for @reqDetCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get reqDetCancel;

  /// No description provided for @reqDetCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling…'**
  String get reqDetCancelling;

  /// No description provided for @reqDetCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get reqDetCancelTitle;

  /// No description provided for @reqDetCancelBody.
  ///
  /// In en, this message translates to:
  /// **'The operations room will no longer handle it.'**
  String get reqDetCancelBody;

  /// No description provided for @reqDetCancelKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get reqDetCancelKeep;

  /// No description provided for @reqDetCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, cancel'**
  String get reqDetCancelConfirm;

  /// No description provided for @reqDetCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled.'**
  String get reqDetCancelled;

  /// No description provided for @reqDetCancelFailed.
  ///
  /// In en, this message translates to:
  /// **'The request could not be cancelled. Please try again.'**
  String get reqDetCancelFailed;

  /// No description provided for @sessionEnded.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get sessionEnded;

  /// No description provided for @homeYourCar.
  ///
  /// In en, this message translates to:
  /// **'Your car'**
  String get homeYourCar;

  /// No description provided for @homeCarArrives.
  ///
  /// In en, this message translates to:
  /// **'Arrives {time}'**
  String homeCarArrives(String time);

  /// No description provided for @homeCallDriver.
  ///
  /// In en, this message translates to:
  /// **'Call the driver'**
  String get homeCallDriver;

  /// No description provided for @homeRideDetails.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get homeRideDetails;

  /// No description provided for @carReqErrOpenExists.
  ///
  /// In en, this message translates to:
  /// **'You already have an open car request. You can ask for a new car once it is closed or cancelled.'**
  String get carReqErrOpenExists;

  /// No description provided for @carReqErrDestinationLong.
  ///
  /// In en, this message translates to:
  /// **'The destination is too long. Keep it to 500 characters or fewer.'**
  String get carReqErrDestinationLong;

  /// No description provided for @carReqErrNotesLong.
  ///
  /// In en, this message translates to:
  /// **'The notes are too long. Please shorten them.'**
  String get carReqErrNotesLong;

  /// No description provided for @navSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get navSupport;

  /// No description provided for @supEyebrow.
  ///
  /// In en, this message translates to:
  /// **'We are here to help'**
  String get supEyebrow;

  /// No description provided for @supTitle.
  ///
  /// In en, this message translates to:
  /// **'Support requests'**
  String get supTitle;

  /// No description provided for @supTypeCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get supTypeCar;

  /// No description provided for @supTypeStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get supTypeStay;

  /// No description provided for @supTypeReception.
  ///
  /// In en, this message translates to:
  /// **'Reception'**
  String get supTypeReception;

  /// No description provided for @supTypeInquiry.
  ///
  /// In en, this message translates to:
  /// **'Inquiry'**
  String get supTypeInquiry;

  /// No description provided for @supYours.
  ///
  /// In en, this message translates to:
  /// **'Your requests'**
  String get supYours;

  /// No description provided for @supOpen.
  ///
  /// In en, this message translates to:
  /// **'Open {count}'**
  String supOpen(String count);

  /// No description provided for @supEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended {count}'**
  String supEnded(String count);

  /// No description provided for @supYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get supYou;

  /// No description provided for @supTeam.
  ///
  /// In en, this message translates to:
  /// **'Support team'**
  String get supTeam;

  /// No description provided for @supTeamOps.
  ///
  /// In en, this message translates to:
  /// **'the operations room'**
  String get supTeamOps;

  /// No description provided for @supTeamStay.
  ///
  /// In en, this message translates to:
  /// **'the accommodation officer'**
  String get supTeamStay;

  /// No description provided for @supTeamReception.
  ///
  /// In en, this message translates to:
  /// **'the reception officer'**
  String get supTeamReception;

  /// No description provided for @supHelp.
  ///
  /// In en, this message translates to:
  /// **'How can we help?'**
  String get supHelp;

  /// No description provided for @supEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a request type above. It goes straight to the right team, and you follow the replies here.'**
  String get supEmpty;

  /// No description provided for @supNoneOpen.
  ///
  /// In en, this message translates to:
  /// **'No open requests.'**
  String get supNoneOpen;

  /// No description provided for @supNoneEnded.
  ///
  /// In en, this message translates to:
  /// **'No ended requests.'**
  String get supNoneEnded;

  /// No description provided for @supNew.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get supNew;

  /// No description provided for @supKind.
  ///
  /// In en, this message translates to:
  /// **'Request type'**
  String get supKind;

  /// No description provided for @supHint.
  ///
  /// In en, this message translates to:
  /// **'Write your request here…'**
  String get supHint;

  /// No description provided for @supTextRequired.
  ///
  /// In en, this message translates to:
  /// **'Write your request first.'**
  String get supTextRequired;

  /// No description provided for @supAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach a photo or file'**
  String get supAttach;

  /// No description provided for @supAttachPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get supAttachPhoto;

  /// No description provided for @supAttachFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get supAttachFile;

  /// No description provided for @supNotify.
  ///
  /// In en, this message translates to:
  /// **'You get a notification for every reply or change to the request.'**
  String get supNotify;

  /// No description provided for @supSend.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get supSend;

  /// No description provided for @supPickup.
  ///
  /// In en, this message translates to:
  /// **'Pick-up place'**
  String get supPickup;

  /// No description provided for @supPickupHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Al Masa Hotel, main entrance'**
  String get supPickupHint;

  /// No description provided for @supCarTo.
  ///
  /// In en, this message translates to:
  /// **'Car to {place}'**
  String supCarTo(String place);

  /// No description provided for @supFrom.
  ///
  /// In en, this message translates to:
  /// **'From: {place}'**
  String supFrom(String place);

  /// No description provided for @supFileType.
  ///
  /// In en, this message translates to:
  /// **'Only photos and PDF files can be attached.'**
  String get supFileType;

  /// No description provided for @supFileBig.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than 5 MB.'**
  String get supFileBig;

  /// No description provided for @supFilePickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file.'**
  String get supFilePickFailed;

  /// No description provided for @supAttachFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not attach the file. Please try again.'**
  String get supAttachFailed;

  /// No description provided for @supAttachFailedSent.
  ///
  /// In en, this message translates to:
  /// **'The request was sent, but a file was not attached. Attach it here.'**
  String get supAttachFailedSent;

  /// No description provided for @supNotStarted.
  ///
  /// In en, this message translates to:
  /// **'The team has not started the review yet'**
  String get supNotStarted;

  /// No description provided for @supInReview.
  ///
  /// In en, this message translates to:
  /// **'The team is reviewing your request'**
  String get supInReview;

  /// No description provided for @supStepSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent to {team}'**
  String supStepSent(String team);

  /// No description provided for @supStepApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved, and a car assigned'**
  String get supStepApproved;

  /// No description provided for @supStepClosed.
  ///
  /// In en, this message translates to:
  /// **'Request closed'**
  String get supStepClosed;

  /// No description provided for @supStepRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get supStepRejected;

  /// No description provided for @supStepCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled'**
  String get supStepCancelled;

  /// No description provided for @supStepInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get supStepInProgress;

  /// No description provided for @supAddDetails.
  ///
  /// In en, this message translates to:
  /// **'You can add any details here. You will be notified of the reply.'**
  String get supAddDetails;

  /// No description provided for @supCarArrives.
  ///
  /// In en, this message translates to:
  /// **'The car arrives'**
  String get supCarArrives;

  /// No description provided for @supDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver: {name}'**
  String supDriver(String name);

  /// No description provided for @supComment.
  ///
  /// In en, this message translates to:
  /// **'Write a comment…'**
  String get supComment;

  /// No description provided for @supCommentFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the comment. Please try again.'**
  String get supCommentFailed;

  /// No description provided for @supEndedNote.
  ///
  /// In en, this message translates to:
  /// **'This request has ended and takes no more comments.'**
  String get supEndedNote;

  /// No description provided for @supLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the request.'**
  String get supLoadFailed;

  /// No description provided for @supErrChanged.
  ///
  /// In en, this message translates to:
  /// **'The request has just changed. Check its status, then try again.'**
  String get supErrChanged;

  /// No description provided for @supErrTransition.
  ///
  /// In en, this message translates to:
  /// **'This can no longer be done to the request.'**
  String get supErrTransition;

  /// No description provided for @supErrSchedule.
  ///
  /// In en, this message translates to:
  /// **'You already have an approved trip at that time.'**
  String get supErrSchedule;

  /// No description provided for @supErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'The request was not found.'**
  String get supErrNotFound;

  /// No description provided for @notifMarkAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notifMarkAll;

  /// No description provided for @notifMarkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not mark the notifications as read. Please try again.'**
  String get notifMarkFailed;

  /// No description provided for @notifEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notifEmpty;

  /// No description provided for @notifEmptyText.
  ///
  /// In en, this message translates to:
  /// **'Updates on your requests and your car will appear here.'**
  String get notifEmptyText;

  /// No description provided for @notifLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the notifications.'**
  String get notifLoadFailed;

  /// No description provided for @calToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calToday;

  /// No description provided for @calMine.
  ///
  /// In en, this message translates to:
  /// **'My schedule'**
  String get calMine;

  /// No description provided for @calPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calPrevMonth;

  /// No description provided for @calNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calNextMonth;

  /// No description provided for @calPrevWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get calPrevWeek;

  /// No description provided for @calNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get calNextWeek;

  /// No description provided for @calNoneDay.
  ///
  /// In en, this message translates to:
  /// **'Nothing on this day'**
  String get calNoneDay;

  /// No description provided for @calNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest: {day}'**
  String calNearest(String day);

  /// No description provided for @calNoProgram.
  ///
  /// In en, this message translates to:
  /// **'The program is not out yet'**
  String get calNoProgram;

  /// No description provided for @calNoProgramText.
  ///
  /// In en, this message translates to:
  /// **'Sessions and visits will show here once announced.'**
  String get calNoProgramText;

  /// No description provided for @calLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update: {parts}'**
  String calLoadFailed(String parts);

  /// No description provided for @calUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Last updated {time}'**
  String calUpdatedAt(String time);

  /// No description provided for @calSourceProgram.
  ///
  /// In en, this message translates to:
  /// **'program'**
  String get calSourceProgram;

  /// No description provided for @calSourceTrip.
  ///
  /// In en, this message translates to:
  /// **'trip'**
  String get calSourceTrip;

  /// No description provided for @calSourceStay.
  ///
  /// In en, this message translates to:
  /// **'stay'**
  String get calSourceStay;

  /// No description provided for @calSourceCars.
  ///
  /// In en, this message translates to:
  /// **'cars'**
  String get calSourceCars;

  /// No description provided for @calPlaceLater.
  ///
  /// In en, this message translates to:
  /// **'Place to be announced'**
  String get calPlaceLater;

  /// No description provided for @calLeaves.
  ///
  /// In en, this message translates to:
  /// **'Leaves {time}'**
  String calLeaves(String time);

  /// No description provided for @calEndsNextDay.
  ///
  /// In en, this message translates to:
  /// **'Ends the next day'**
  String get calEndsNextDay;

  /// No description provided for @calConflict.
  ///
  /// In en, this message translates to:
  /// **'Clash'**
  String get calConflict;

  /// No description provided for @calConflictWith.
  ///
  /// In en, this message translates to:
  /// **'Clashes with: {titles}'**
  String calConflictWith(String titles);

  /// No description provided for @calNight.
  ///
  /// In en, this message translates to:
  /// **'{hotel} · night {n} of {total}'**
  String calNight(String hotel, String n, String total);

  /// No description provided for @calTimes.
  ///
  /// In en, this message translates to:
  /// **'All times are Cairo time'**
  String get calTimes;

  /// No description provided for @calEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get calEnded;

  /// No description provided for @calRoleChair.
  ///
  /// In en, this message translates to:
  /// **'Chair'**
  String get calRoleChair;

  /// No description provided for @calRoleSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get calRoleSpeaker;

  /// No description provided for @calRoleResearcher.
  ///
  /// In en, this message translates to:
  /// **'Researcher'**
  String get calRoleResearcher;

  /// No description provided for @calRoleParticipant.
  ///
  /// In en, this message translates to:
  /// **'Attending'**
  String get calRoleParticipant;

  /// No description provided for @calYourPart.
  ///
  /// In en, this message translates to:
  /// **'Your part'**
  String get calYourPart;

  /// No description provided for @calAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get calAbout;

  /// No description provided for @calSpeakers.
  ///
  /// In en, this message translates to:
  /// **'Speakers'**
  String get calSpeakers;

  /// No description provided for @calEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment'**
  String get calEventTitle;

  /// No description provided for @calGone.
  ///
  /// In en, this message translates to:
  /// **'This appointment is no longer available'**
  String get calGone;

  /// No description provided for @calGoneText.
  ///
  /// In en, this message translates to:
  /// **'It may have been cancelled or moved. The calendar has the latest.'**
  String get calGoneText;

  /// No description provided for @calBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get calBack;

  /// No description provided for @calEventFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the appointment'**
  String get calEventFailed;

  /// No description provided for @calTypeOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening session'**
  String get calTypeOpening;

  /// No description provided for @calTypeScientific.
  ///
  /// In en, this message translates to:
  /// **'Scientific session'**
  String get calTypeScientific;

  /// No description provided for @calTypeWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get calTypeWorkshop;

  /// No description provided for @calTypeClosing.
  ///
  /// In en, this message translates to:
  /// **'Closing session'**
  String get calTypeClosing;

  /// No description provided for @calTypeVisit.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get calTypeVisit;

  /// No description provided for @calTypeBookFair.
  ///
  /// In en, this message translates to:
  /// **'Book fair seminar'**
  String get calTypeBookFair;

  /// No description provided for @calTypeFieldVisit.
  ///
  /// In en, this message translates to:
  /// **'Field visit'**
  String get calTypeFieldVisit;

  /// No description provided for @calTypeEntertainment.
  ///
  /// In en, this message translates to:
  /// **'Leisure visit'**
  String get calTypeEntertainment;

  /// No description provided for @calUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String calUntil(String time);

  /// No description provided for @calCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 appointment} other{{n} appointments}}'**
  String calCount(int count, String n);

  /// No description provided for @calCairoTime.
  ///
  /// In en, this message translates to:
  /// **'Cairo time'**
  String get calCairoTime;

  /// No description provided for @navProgramFull.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get navProgramFull;

  /// No description provided for @progLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the program'**
  String get progLoadFailed;

  /// No description provided for @homeRailChair.
  ///
  /// In en, this message translates to:
  /// **'You chair'**
  String get homeRailChair;

  /// No description provided for @homeRailTakeOff.
  ///
  /// In en, this message translates to:
  /// **'Take-off'**
  String get homeRailTakeOff;

  /// No description provided for @homeRailArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get homeRailArrival;

  /// No description provided for @homeRailDeparture.
  ///
  /// In en, this message translates to:
  /// **'Departure'**
  String get homeRailDeparture;

  /// No description provided for @homeRailHotelIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get homeRailHotelIn;

  /// No description provided for @homeRailHotelOut.
  ///
  /// In en, this message translates to:
  /// **'Check-out'**
  String get homeRailHotelOut;

  /// No description provided for @homeRailCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get homeRailCar;

  /// No description provided for @homeNoPlans.
  ///
  /// In en, this message translates to:
  /// **'Nothing on your schedule yet'**
  String get homeNoPlans;

  /// No description provided for @homePlansFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your schedule'**
  String get homePlansFailed;

  /// No description provided for @supRoleStay.
  ///
  /// In en, this message translates to:
  /// **'Accommodation officer'**
  String get supRoleStay;

  /// No description provided for @supRoleReception.
  ///
  /// In en, this message translates to:
  /// **'Reception officer'**
  String get supRoleReception;

  /// No description provided for @supRoleCars.
  ///
  /// In en, this message translates to:
  /// **'Car officer'**
  String get supRoleCars;

  /// No description provided for @supRoleCoordinator.
  ///
  /// In en, this message translates to:
  /// **'Coordinator'**
  String get supRoleCoordinator;

  /// No description provided for @supRoleFlights.
  ///
  /// In en, this message translates to:
  /// **'Flight officer'**
  String get supRoleFlights;

  /// No description provided for @supRoleOps.
  ///
  /// In en, this message translates to:
  /// **'Operations room'**
  String get supRoleOps;

  /// No description provided for @supRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Conference management'**
  String get supRoleAdmin;

  /// No description provided for @calCtxHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get calCtxHotel;

  /// No description provided for @calCtxOfficer.
  ///
  /// In en, this message translates to:
  /// **'Reception'**
  String get calCtxOfficer;

  /// No description provided for @calCtxCar.
  ///
  /// In en, this message translates to:
  /// **'Your car'**
  String get calCtxCar;

  /// No description provided for @calCtxNextCar.
  ///
  /// In en, this message translates to:
  /// **'Next car'**
  String get calCtxNextCar;

  /// No description provided for @calFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get calFilterAll;

  /// No description provided for @calFilterTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get calFilterTransport;

  /// No description provided for @calFilterProgram.
  ///
  /// In en, this message translates to:
  /// **'Program'**
  String get calFilterProgram;

  /// No description provided for @calFilterMine.
  ///
  /// In en, this message translates to:
  /// **'My part'**
  String get calFilterMine;

  /// No description provided for @calNoneTransport.
  ///
  /// In en, this message translates to:
  /// **'No transport on this day'**
  String get calNoneTransport;

  /// No description provided for @calNoneProgram.
  ///
  /// In en, this message translates to:
  /// **'No events on this day'**
  String get calNoneProgram;

  /// No description provided for @calNoneMine.
  ///
  /// In en, this message translates to:
  /// **'You have no part on this day'**
  String get calNoneMine;

  /// No description provided for @calSeat.
  ///
  /// In en, this message translates to:
  /// **'Seat {seat}'**
  String calSeat(String seat);

  /// No description provided for @calRowSeat.
  ///
  /// In en, this message translates to:
  /// **'Row {row} · Seat {seat}'**
  String calRowSeat(String row, String seat);

  /// No description provided for @calYourSeat.
  ///
  /// In en, this message translates to:
  /// **'Your seat'**
  String get calYourSeat;

  /// No description provided for @homeRailTransit.
  ///
  /// In en, this message translates to:
  /// **'Transit'**
  String get homeRailTransit;

  /// No description provided for @calPrivate.
  ///
  /// In en, this message translates to:
  /// **'Private appointment'**
  String get calPrivate;

  /// No description provided for @calSourceAppointments.
  ///
  /// In en, this message translates to:
  /// **'private appointments'**
  String get calSourceAppointments;

  /// No description provided for @calStatusNow.
  ///
  /// In en, this message translates to:
  /// **'Your status now'**
  String get calStatusNow;

  /// No description provided for @calStatusAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting your arrival'**
  String get calStatusAwaiting;

  /// No description provided for @calStatusAirport.
  ///
  /// In en, this message translates to:
  /// **'Arrived at the airport'**
  String get calStatusAirport;

  /// No description provided for @calStatusToHotel.
  ///
  /// In en, this message translates to:
  /// **'On the way to the hotel'**
  String get calStatusToHotel;

  /// No description provided for @calStatusHotel.
  ///
  /// In en, this message translates to:
  /// **'At the hotel'**
  String get calStatusHotel;

  /// No description provided for @calStatusHall.
  ///
  /// In en, this message translates to:
  /// **'At the hall'**
  String get calStatusHall;

  /// No description provided for @calStatusVisit.
  ///
  /// In en, this message translates to:
  /// **'On a visit'**
  String get calStatusVisit;

  /// No description provided for @calStatusErrand.
  ///
  /// In en, this message translates to:
  /// **'Out on an errand'**
  String get calStatusErrand;

  /// No description provided for @calStatusCheckedOut.
  ///
  /// In en, this message translates to:
  /// **'Checked out of the hotel'**
  String get calStatusCheckedOut;

  /// No description provided for @calStatusLeft.
  ///
  /// In en, this message translates to:
  /// **'Left Egypt'**
  String get calStatusLeft;

  /// No description provided for @calAboutAppointment.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get calAboutAppointment;

  /// No description provided for @arrivalWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Cairo'**
  String get arrivalWelcome;

  /// No description provided for @arrivalContinue.
  ///
  /// In en, this message translates to:
  /// **'Tap to continue'**
  String get arrivalContinue;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
