// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'International Conference';

  @override
  String get langToggle => 'العربية';

  @override
  String get langName => 'English';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get navHome => 'Home';

  @override
  String get navProgram => 'Program';

  @override
  String get navLibrary => 'Library';

  @override
  String get navAccount => 'Account';

  @override
  String get homeWelcome => 'Welcome to Cairo · Day One';

  @override
  String get homeWelcomeSoon => 'See you soon in Cairo';

  @override
  String get homeWelcomeDay2 => 'Welcome to Cairo · Day Two';

  @override
  String get homeWelcomeAfter => 'Thank you for joining us';

  @override
  String homeCountDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String homeCountHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hours',
      one: 'hour',
    );
    return '$_temp0';
  }

  @override
  String homeCountMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'min',
      one: 'min',
    );
    return '$_temp0';
  }

  @override
  String homeCountSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sec',
      one: 'sec',
    );
    return '$_temp0';
  }

  @override
  String get homeStarted => 'please join';

  @override
  String get homeNow => 'Now';

  @override
  String get homeConferenceOver => 'Conference closed';

  @override
  String get homeOverTitle => 'Until we meet again';

  @override
  String get homeRailClosing => 'Closing';

  @override
  String get homeGuestOfHonour => 'Guest of Honour · VIP';

  @override
  String get homeConferenceGuest => 'Conference Guest';

  @override
  String get homeYourDay => 'Your Day';

  @override
  String get homeAtYourService => 'At Your Service';

  @override
  String get homeManuscriptTitle =>
      'The Book of Knowledge of Ingenious Mechanical Devices';

  @override
  String get homeNextEvent => 'Next Event';

  @override
  String get homeEntryTicket => 'Entry Pass';

  @override
  String get homeRailOpening => 'Opening';

  @override
  String get homeRailYourTalk => 'Your Speech';

  @override
  String get homeRailBookFair => 'Book Fair';

  @override
  String get homeMyCar => 'My Car';

  @override
  String get homeRequestCar => 'Request a car';

  @override
  String get homeMyTrip => 'My Trip';

  @override
  String get homeFair => 'Book Fair';

  @override
  String get homeStay => 'Hotel';

  @override
  String get homeManuscriptEyebrow => 'From the Inventors\' Manuscripts';

  @override
  String get homeManuscriptAuthor => 'Al-Jazari · 1206 AD';

  @override
  String get ticketTitle => 'Entry Ticket';

  @override
  String get ticketAdding => 'Adding…';

  @override
  String get ticketAddToWallet => 'Add to Wallet';

  @override
  String get ticketOffline => 'Ticket available offline';

  @override
  String ticketShowAtGate(String invitation) {
    return 'Show this code at the gate · Invitation $invitation';
  }

  @override
  String get ticketHall => 'Hall';

  @override
  String get ticketRow => 'Row';

  @override
  String get ticketSeat => 'Seat';

  @override
  String get ticketSeatNone => 'Your seat has not been assigned yet';

  @override
  String get ticketSeatFailed => 'Could not load your seat. Tap to try again.';

  @override
  String get ticketOtherSeats => 'Your other seats';

  @override
  String get ticketOrganizedBy => 'Organized by the Ministry of Awqaf';

  @override
  String get ticketCouncil => 'Supreme Council for Islamic Affairs';

  @override
  String get ticketAdded => 'Added to Wallet';

  @override
  String get idShort => 'My ID';

  @override
  String get idOpen => 'Show my card and QR code';

  @override
  String get idOrganization => 'Organization';

  @override
  String get idNumber => 'Guest number';

  @override
  String get idShowCode => 'Tap the card for a larger code';

  @override
  String get idShowFace => 'Tap the card for your details';

  @override
  String get profileEyebrow => 'Profile';

  @override
  String get profileTitle => 'My Details';

  @override
  String get profileContactInfo => 'Contact Details';

  @override
  String get profileEdit => 'Edit';

  @override
  String get profileStayPrefs => 'Stay Preferences';

  @override
  String get profilePrefMeal => 'Halal · Vegetarian';

  @override
  String get profilePrefHighFloor => 'High Floor';

  @override
  String get profilePrefCompanion => 'One Companion';

  @override
  String get profileRequestEdit => 'Request Changes';

  @override
  String get profileCardEyebrow => 'Conference Guest Card';

  @override
  String get profileShownAtGates => 'Show at the gates';

  @override
  String get profilePhone => 'Phone';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileCountry => 'Country';

  @override
  String get accountTitle => 'My Account';

  @override
  String get accountMenuProfile => 'My Details';

  @override
  String get accountMenuCertificate => 'Participation Certificate';

  @override
  String get accountMenuNotifications => 'Notifications';

  @override
  String get accountMenuContact => 'Contact Us';

  @override
  String get accountSignOut => 'Sign Out';

  @override
  String accountStatDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Days',
      one: 'Day',
    );
    return '$_temp0';
  }

  @override
  String accountStatEvents(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Events',
      one: 'Event',
    );
    return '$_temp0';
  }

  @override
  String accountStatSpeeches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Speeches',
      one: 'Speech',
    );
    return '$_temp0';
  }

  @override
  String get stayEyebrow => 'Your Stay';

  @override
  String get stayNotSet => 'Not set yet';

  @override
  String get stayNoneTitle => 'No hotel yet';

  @override
  String get stayNoneText =>
      'It will show here once it is assigned, and we will notify you.';

  @override
  String get stayLoadFailed => 'Could not load your stay.';

  @override
  String get stayRoomLater => 'Room number to follow';

  @override
  String get stayAwaiting => 'Awaiting check-in';

  @override
  String get stayInHotel => 'Checked in';

  @override
  String get stayLeft => 'Checked out';

  @override
  String stayArrivedAt(String when) {
    return 'Checked in: $when';
  }

  @override
  String stayLeftAt(String when) {
    return 'Checked out: $when';
  }

  @override
  String get stayCallHotel => 'Call the Hotel';

  @override
  String get staySupervisor => 'Your Hotel Host';

  @override
  String get stayHotelServices => 'Hotel Services';

  @override
  String get stayCar => 'Car';

  @override
  String get stayMapButton => 'View on Map';

  @override
  String get stayYourRoom => 'Your Room';

  @override
  String get stayCheckInLabel => 'Check-in';

  @override
  String get stayCheckOutLabel => 'Check-out';

  @override
  String get stayNights => 'Nights';

  @override
  String get tripEyebrow => 'Travel & Arrival';

  @override
  String get tripTitle => 'My Trip';

  @override
  String get tripOnArrival => 'On Arrival';

  @override
  String get tripArrivalFlight => 'Arrival';

  @override
  String get tripReturnFlight => 'Return';

  @override
  String get tripPnr => 'Booking Ref';

  @override
  String get tripTerminal => 'Cairo Terminal';

  @override
  String get tripStops => 'Stops';

  @override
  String get tripDirect => 'Direct';

  @override
  String get tripLocalTimes => 'Times are local to each airport';

  @override
  String get tripLegs => 'Flights';

  @override
  String get tripReception => 'Meeting You';

  @override
  String get tripOfficerResident => 'Airport officer';

  @override
  String get tripOfficerLeader => 'Accompanying leader';

  @override
  String get tripTicket => 'Flight Ticket';

  @override
  String get tripTicketFailed => 'Could not open the ticket. Please try again.';

  @override
  String get tripNotSet => 'Not set yet';

  @override
  String get tripNoneTitle => 'No flight yet';

  @override
  String get tripNoneText =>
      'It will show here once it is entered, and we will notify you.';

  @override
  String get tripWayNoneTitle => 'No details at the moment';

  @override
  String get tripWayNoneText => 'The flight will show here once it is entered.';

  @override
  String get tripLoadFailed => 'Could not load your trip.';

  @override
  String get tripStepReception => 'Airport Reception';

  @override
  String get tripStepReceptionSub => 'A conference host awaits you';

  @override
  String get teamReceptionNotSet => 'Not assigned yet';

  @override
  String get tripDeparture => 'Departure';

  @override
  String get tripArrival => 'Arrival';

  @override
  String get tripDate => 'Date';

  @override
  String get tripStepVip => 'VIP Reception';

  @override
  String get tripStepCar => 'Car to the Hotel';

  @override
  String tripStepCarSub(String plate, String driver) {
    return '$plate · Driver $driver';
  }

  @override
  String get tripStepCheckIn => 'Hotel Check-in';

  @override
  String get compTitle => 'Companions';

  @override
  String get compSameFlight => 'On your flight';

  @override
  String compOtherFlight(String flight) {
    return 'Another flight · $flight';
  }

  @override
  String get compAway => 'Not travelling this way';

  @override
  String get compFlightNotSet => 'Flight not entered yet';

  @override
  String get compStay => 'Stay';

  @override
  String get compStayNotSet => 'Stay not set yet';

  @override
  String get compVisa => 'Visa';

  @override
  String get compVisaNotSet =>
      'Not recorded yet. It is recorded on arrival at the airport.';

  @override
  String get compVisaIssued => 'Issued';

  @override
  String get compVisaNotRequired => 'No visa needed';

  @override
  String get compVisaStuck =>
      'Not completed. Please speak to your reception officer.';

  @override
  String get compVisaOnArrival => 'Visa on arrival';

  @override
  String get compVisaPrior => 'Visa issued in advance';

  @override
  String compRoom(String room) {
    return 'Room $room';
  }

  @override
  String get compPlace => 'Actual place of stay';

  @override
  String get compReception => 'Meeting them at the airport';

  @override
  String get compArrivalTicket => 'Arrival Ticket';

  @override
  String get compReturnTicket => 'Return Ticket';

  @override
  String get compLoadFailed => 'Could not load this companion.';

  @override
  String get compGone => 'This companion is no longer available.';

  @override
  String get compMineTitle => 'My trip';

  @override
  String compMineHost(String name) {
    return 'Travelling with $name';
  }

  @override
  String get compMineReception => 'Meeting you at the airport';

  @override
  String get compMineLoadFailed => 'Your details could not be loaded.';

  @override
  String get compMineGone =>
      'Your details are not available now. Please contact the organising committee.';

  @override
  String get compNotifEmptyText =>
      'Updates on your trip and your stay will appear here.';

  @override
  String get compStatusAwaiting => 'Awaiting arrival';

  @override
  String get compStatusAirport => 'At the airport';

  @override
  String get compStatusCheckedOut => 'Checked out of the hotel';

  @override
  String get compStatusLeft => 'Left Egypt';

  @override
  String get loginErrUsername => 'Enter your username or email.';

  @override
  String get loginErrPassword => 'Enter your password.';

  @override
  String get loginErrUnexpected => 'Could not sign you in. Please try again.';

  @override
  String get loginTitle => 'Sign in with your invitation';

  @override
  String get loginUsernameLabel => 'Username or email';

  @override
  String get loginUsernameHint => 'As written in your invitation letter';

  @override
  String get loginPasswordLabel => 'Password';

  @override
  String get loginChecking => 'Checking…';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginNoCredentials => 'Didn\'t get your sign-in details?';

  @override
  String get loginContactUs => 'Contact us';

  @override
  String get brandConference => 'The 37th International Conference';

  @override
  String get brandCouncil => 'of the Supreme Council for Islamic Affairs';

  @override
  String get brandTitle => 'Inventors in Islam';

  @override
  String get brandTagline => 'Geniuses of the Past, Makers of the Future';

  @override
  String get brandDate => '26 – 27 January 2027 · Cairo';

  @override
  String get serverTitle => 'Server address';

  @override
  String get serverHint =>
      'For example http://192.168.1.20:5088. Leave it empty to use the default.';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String serverSaved(String url) {
    return 'Server: $url';
  }

  @override
  String get serverInvalid => 'Invalid address. Start with http:// or https://';

  @override
  String get programAm => 'AM';

  @override
  String get programPm => 'PM';

  @override
  String get programOpeningSession => 'Opening Session';

  @override
  String get programMainHall => 'Main Hall';

  @override
  String get programScientificSession1 => 'First Scientific Session';

  @override
  String get programLunchBreak => 'Lunch Break';

  @override
  String get programNileHall => 'Nile Hall';

  @override
  String get programWorkshopDevices => 'Workshop: Ingenious Devices';

  @override
  String get programHallB => 'Hall B';

  @override
  String get programBookFairVisit => 'Book Fair Visit';

  @override
  String get programEgyptExhibitionCenter => 'Egypt Exhibition Center';

  @override
  String get programScientificSession3 => 'Third Scientific Session';

  @override
  String get programScientificSession4 => 'Fourth Scientific Session';

  @override
  String get programClosingSession => 'Closing Session & Recommendations';

  @override
  String get programHonoringCeremony => 'Awards Ceremony';

  @override
  String get programNow => 'Live now';

  @override
  String get programYourTalk => 'Your talk';

  @override
  String get sessionTitle => 'Session Details';

  @override
  String get sessionSpeakers => 'Speakers';

  @override
  String sessionSpeakerCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n speakers',
      one: '$n speaker',
    );
    return '$_temp0';
  }

  @override
  String get sessionEntryTicket => 'Entry Ticket';

  @override
  String get sessionCarAfter => 'Car After Session';

  @override
  String get sessionScientific => 'Scientific session';

  @override
  String get sessionDate => 'Tue, 26 January';

  @override
  String get sessionEndTime => '– 12:30 PM';

  @override
  String get sessionChairLine => 'Chair: Dr. Rami Al-Husseini';

  @override
  String get sessionTalkLine => '11:20 AM · 10 min · Main podium';

  @override
  String get sessionCountdown => '2h';

  @override
  String get sessionYourOrder => 'Your place in the speaking order';

  @override
  String get sessionFirst => '1st';

  @override
  String get sessionYouThird => 'You · 3rd';

  @override
  String get sessionYou => 'You';

  @override
  String get sessionSpeaker1Initial => 'R';

  @override
  String get sessionSpeaker1Name => 'Prof. Rami Al-Husseini';

  @override
  String get sessionSpeaker1Sub => 'Session chair';

  @override
  String get sessionSpeaker2Initial => 'O';

  @override
  String get sessionSpeaker2Name => 'Dr. Omar Al-Shafei';

  @override
  String get sessionSpeaker2Sub =>
      'Paper: The Jurisprudence of Priorities in the Digital Age';

  @override
  String get sessionYourTalkSub => 'Talk · 10 minutes';

  @override
  String get sessionSpeaker4Initial => 'S';

  @override
  String get sessionSpeaker4Name => 'Prof. Sami Al-Najjar';

  @override
  String get sessionSpeaker4Sub => 'Paper: Maqasid al-Sharia and Development';

  @override
  String get libraryEyebrow => 'Conference research';

  @override
  String get libraryTitle => 'Library';

  @override
  String get libraryFeaturedTitle => 'Conference Proceedings';

  @override
  String get libraryOnShelf => 'On the shelf';

  @override
  String get libraryViewAll => 'View all';

  @override
  String get libraryNoResults => 'No results';

  @override
  String get libraryFromConference => 'From the conference';

  @override
  String get libraryTileRecs => 'Recommendations';

  @override
  String get libraryTileCertificate => 'My Certificate';

  @override
  String get libraryTileHonorees => 'Honorees';

  @override
  String get librarySearchHint => 'Search by title or researcher';

  @override
  String libraryPapers(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n accepted papers',
      one: '$n accepted paper',
    );
    return '$_temp0';
  }

  @override
  String get libraryReadNow => 'Browse papers';

  @override
  String get libraryEmpty => 'No papers published yet';

  @override
  String get libraryEmptyText => 'Accepted papers will appear here.';

  @override
  String get libraryLoadFailed => 'Could not load the papers.';

  @override
  String get libraryNoFile => 'This paper’s file is not available yet.';

  @override
  String get libraryOpenFailed => 'Could not open the paper. Please try again.';

  @override
  String get libraryCoverLabel => 'Proceedings';

  @override
  String get readerDownloaded => 'Paper downloaded to Files';

  @override
  String get readerDownloading => 'Downloading…';

  @override
  String get readerDownload => 'Download paper (PDF)';

  @override
  String readerPageOf(String page, String total) {
    return 'Page $page of $total';
  }

  @override
  String get readerPaper1Title =>
      'The Jurisprudence of Priorities in Contemporary Discourse';

  @override
  String get readerPaper1Byline =>
      'Dr. Salma Al-Rashed · Faculty of Islamic Studies';

  @override
  String get readerPaper1Para1 =>
      'This paper examines the method of ordering priorities in contemporary religious discourse, showing how it puts first what deserves precedence and defers what may wait, in service of the higher objectives of Sharia: preserving faith, life, intellect, lineage and property.';

  @override
  String get readerPaper1Para2 =>
      'The author presents applied cases from family, education and public life, showing how the jurisprudence of balancing helps address new questions, and how discourse can rest on ease and clarity without compromising fixed principles.';

  @override
  String get readerPaper1Para3 =>
      'The study concludes that renewing discourse begins with an accurate understanding of reality, followed by a sound application of rulings that weighs consequences, customs and changing circumstances.';

  @override
  String get readerPaper2Title =>
      'Maqasid-Based Ijtihad and Contemporary Issues';

  @override
  String get readerPaper2Byline =>
      'Dr. Omar Al-Husseini · Center for Sharia Research';

  @override
  String get readerPaper2Para1 =>
      'This paper sets out the place of the higher objectives (maqasid) in ijtihad and highlights the safeguards that keep objective-based reasoning disciplined, so that it never becomes a pretext for suspending or bypassing the texts.';

  @override
  String get readerPaper2Para2 =>
      'It looks at emerging questions in financial transactions and modern technology, and proposes a methodological framework that unites text, public interest and reality, drawing on the experience of fiqh academies.';

  @override
  String get readerPaper2Para3 =>
      'It recommends establishing joint research units for interdisciplinary studies that connect specialists in the Sharia sciences with those in the humanities and applied sciences.';

  @override
  String get readerPaper3Title => 'Muslim Scholars and the Making of Machines';

  @override
  String get readerPaper3Byline =>
      'Dr. Yasser Al-Najjar · Department of History of Science';

  @override
  String get readerPaper3Para1 =>
      'The paper reviews the contributions of Muslim scholars to the science of ingenious devices, among them Badi\' al-Zaman al-Jazari, who combined knowledge and practice and described his machines precisely enough for them to be built and reconstructed.';

  @override
  String get readerPaper3Para2 =>
      'The author analyzes how books on machines were written, relying on drawing, experiment and measurement, revealing an early scientific spirit that preceded many later renaissances.';

  @override
  String get readerPaper3Para3 =>
      'It closes with a call to revive this heritage in school curricula and to link it with modern engineering and innovation.';

  @override
  String get readerPaper4Title => 'Moderation as a Path to Coexistence';

  @override
  String get readerPaper4Byline =>
      'Dr. Hala Abdel Rahman · Faculty of Fundamentals of Religion';

  @override
  String get readerPaper4Para1 =>
      'This study explores moderation (wasatiyya) as a comprehensive approach to thought and conduct, grounds it in the Quran, the Sunnah and the sayings of the imams, and shows its role in building cohesive societies.';

  @override
  String get readerPaper4Para2 =>
      'The study addresses forms of extremism and negligence, and proposes practical ways to spread a culture of dialogue and respect for diversity through religious, educational and media institutions.';

  @override
  String get readerPaper4Para3 =>
      'It concludes that moderation is not a compromise between two extremes, but the justice and goodness with which God described this nation.';

  @override
  String get recsFilterAll => 'All';

  @override
  String get recsFilterScientific => 'Scientific';

  @override
  String get recsFilterCultural => 'Cultural';

  @override
  String get recsFilterInstitutional => 'Institutional';

  @override
  String get recsItem1 =>
      'Create a unified digital database of manuscripts on science and machines in Islamic civilization.';

  @override
  String get recsItem2 =>
      'Include the lives of Muslim inventors in school curricula and link them to modern innovation.';

  @override
  String get recsItem3 =>
      'Support rebuilding historical machines and working models in universities and research centers.';

  @override
  String get recsItem4 =>
      'Establish an annual award in the conference\'s name for young innovators in the Muslim world.';

  @override
  String get recsSaved => 'Recommendations document saved';

  @override
  String get recsEyebrow => 'Closing Session · 27 January';

  @override
  String get recsTitle => 'Recommendations';

  @override
  String get recsDownload => 'Download PDF';

  @override
  String get recsShare => 'Share';

  @override
  String get recsLinkCopied => 'Recommendations link copied';

  @override
  String get recsIssuedBy => 'recommendations issued by';

  @override
  String get recsConferenceName => 'The 37th International Conference';

  @override
  String get recsConferenceTheme => '“Inventors in Islam”';

  @override
  String recsItemCopied(String number) {
    return 'Recommendation $number copied';
  }

  @override
  String get certEyebrow => 'Official document';

  @override
  String get certTitle => 'Certificate of Participation';

  @override
  String get certDownload => 'Open certificate (PDF)';

  @override
  String get certCouncil => 'Supreme Council for Islamic Affairs';

  @override
  String get certHeading => 'Certificate of Participation';

  @override
  String get certCertifies => 'Issued to';

  @override
  String get certFor =>
      'for the paper accepted at the 37th International Conference';

  @override
  String get certNone => 'No certificate issued yet';

  @override
  String get certNoneText =>
      'Certificates are issued to researchers whose papers were accepted.';

  @override
  String get certLoadFailed => 'Could not load your certificate.';

  @override
  String get certOpenFailed =>
      'Could not open the certificate. Please try again.';

  @override
  String get teamEyebrow => 'Around the clock';

  @override
  String get teamTitle => 'Your service team';

  @override
  String teamCalling(String who) {
    return 'Calling $who…';
  }

  @override
  String teamChatOpened(String who) {
    return 'Chat opened with $who';
  }

  @override
  String get teamWhoCoordinator => 'your coordinator';

  @override
  String get teamWhoDriver => 'the driver';

  @override
  String get teamWhoReception => 'reception';

  @override
  String get teamWhoOps => 'the Operations Room';

  @override
  String get teamOthers => 'Rest of the team';

  @override
  String get teamDriverInitial => 'M';

  @override
  String get teamOpsInitial => 'O';

  @override
  String teamDriverSub(String plate) {
    return 'Driver · Car $plate';
  }

  @override
  String get teamOpsName => 'Operations Room';

  @override
  String get teamOpsSub => 'For all requests and inquiries';

  @override
  String get teamDriverLabel => 'Driver';

  @override
  String get teamReceptionLabel => 'Reception';

  @override
  String get teamOpsLabel => 'Operations';

  @override
  String get teamCoordinatorRole => 'Your personal coordinator';

  @override
  String get teamAvailableNow => 'Available now';

  @override
  String get teamDirectContact => 'Reach your coordinator directly';

  @override
  String get teamRepliesInMinutes => 'Replies within minutes';

  @override
  String get chatEyebrow => 'Stay in touch';

  @override
  String get chatTitle => 'Chat';

  @override
  String get chatGeneralChip => 'General';

  @override
  String get chatOpsChip => 'Live';

  @override
  String get chatOpsPreview =>
      'Urgent requests and inquiries, around the clock';

  @override
  String get chatCoordinatorChip => 'Coordinator';

  @override
  String get chatNote =>
      'The general chat connects conference guests and the organizing committee. Messages are moderated; you can mute notifications in Settings.';

  @override
  String get opsTitle => 'Operations Room';

  @override
  String get opsSubtitle => 'Available 24/7 · Usually replies within minutes';

  @override
  String get opsReply1 =>
      'We have received your message, and a team member is following up now.';

  @override
  String get opsReply2 =>
      'Your request has been passed to the relevant team; we will update you within minutes.';

  @override
  String get opsReply3 => 'Thank you. The note has been added to your request.';

  @override
  String get opsGeneralTitle => 'Conference general chat';

  @override
  String get opsGeneralSubtitle =>
      'Conference guests and the organizing committee';

  @override
  String get opsCommittee => 'Organizing Committee';

  @override
  String get opsGeneralReply1 =>
      'Thank you for sharing. The conference team has reviewed your message.';

  @override
  String get opsGeneralReply2 =>
      'Welcome. Any program updates will be announced here.';

  @override
  String get opsCoordinatorSubtitle => 'Your personal coordinator · Online now';

  @override
  String get opsCoordinatorReply1 =>
      'Certainly, I\'ll see to it right away and get back to you.';

  @override
  String get opsCoordinatorReply2 =>
      'I\'m on my way and will be with you in a few minutes.';

  @override
  String get opsTypeStay => 'Accommodation inquiry';

  @override
  String get opsTypeTransport => 'Transport inquiry';

  @override
  String get opsTypeProgram => 'Program inquiry';

  @override
  String get opsTypeSpecial => 'Special request';

  @override
  String get opsQuickUrgent => 'Urgent request';

  @override
  String get opsQuickCar => 'Problem with the car';

  @override
  String get opsSeedOps1 =>
      'Peace be upon you. Could my stay be extended by one more night after the conference?';

  @override
  String get opsSeedOps2 =>
      'And peace be upon you, Your Excellency. We have passed your request to the hotel management and will reply within an hour.';

  @override
  String get opsSeedOpsStatus => 'Request status: In progress · No. 204';

  @override
  String opsSeedOps3(String room) {
    return 'Your extension until 29 January is approved; $room stays the same.';
  }

  @override
  String get opsSeedGeneral1 =>
      'Welcome, guests of the 37th International Conference.';

  @override
  String get opsSeedGeneral2 =>
      'The opening session starts at 10:00 AM in the main hall';

  @override
  String get opsSeedCoordinator1 => 'When will the car arrive?';

  @override
  String get opsSeedCoordinator2 => 'Your car is waiting at Gate 2';

  @override
  String get opsTyping => 'Typing…';

  @override
  String get opsInquiryType => 'Inquiry type';

  @override
  String get opsAttachUnavailable =>
      'File attachments aren\'t available in the demo';

  @override
  String get opsComposerHint => 'Write a message…';

  @override
  String get contactEyebrow => 'We\'re here for you';

  @override
  String get contactTitle => 'Contact us';

  @override
  String get contactHotlineTitle => 'VIP hotline';

  @override
  String get contactHotlineHours =>
      'Available 24 hours throughout the conference';

  @override
  String get contactCallingHotline => 'Calling the hotline 16000…';

  @override
  String get contactChannelsHeading => 'Or choose a channel';

  @override
  String get contactOpsTitle => 'Ask the Operations Room';

  @override
  String get contactOpsSub => 'Replies within 10 minutes';

  @override
  String get contactCoordinatorTitle => 'Your personal coordinator';

  @override
  String get contactEmailTitle => 'Email';

  @override
  String get contactEmailCopied => 'Email address copied';

  @override
  String get contactFaqTitle => 'Frequently asked questions';

  @override
  String get contactFaq1Q => 'How do I request a car to a private destination?';

  @override
  String get contactFaq1A =>
      'On the home screen, choose “Request a car”, then set the destination and time. The Operations Room will assign the nearest car.';

  @override
  String get contactFaq2Q => 'Where can I find my seat?';

  @override
  String get contactFaq2A =>
      'Your hall, row and seat number appear on your entry ticket and on the venue map, once your seat is assigned.';

  @override
  String get contactFaq3Q => 'When is the participation certificate issued?';

  @override
  String get contactFaq3A =>
      'It is issued to researchers whose papers were accepted. Once issued, you can open it from the “Participation certificate” section.';

  @override
  String get honoreesEyebrow => 'Honors ceremony · Closing session';

  @override
  String get honoreesTitle => 'Honored figures';

  @override
  String get honoreesListHeading => 'Honorees';

  @override
  String honoreesCount(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText honorees',
      one: '$countText honoree',
    );
    return '$_temp0';
  }

  @override
  String get honoreesAwardCreativity => 'Creativity Award';

  @override
  String get honoreesAwardLeadership => 'Scientific Leadership Award';

  @override
  String get honoreesAwardHeritage => 'Heritage Service Award';

  @override
  String get honoreesSpecialChip => 'Special honor';

  @override
  String get honoreesSpecialLetter => 'A';

  @override
  String get honoreesSpecialName => 'Prof. Ahmed Al-Farouqi';

  @override
  String get honoreesSpecialOrg => 'Head, History of Science Society · Egypt';

  @override
  String get honoreesSpecialCitation =>
      'For reviving the legacy of Muslim inventors';

  @override
  String honoreesCitation(String award) {
    return 'Recipient of the $award for distinguished work';
  }

  @override
  String get honoree1Letter => 'M';

  @override
  String get honoree1Name => 'Dr. Mazen Al-Sharif';

  @override
  String get honoree1Org => 'Inventor · Egypt';

  @override
  String get honoree2Letter => 'A';

  @override
  String get honoree2Name => 'Prof. Aisha Al-Badri';

  @override
  String get honoree2Org => 'History of Science · Tunisia';

  @override
  String get honoree3Letter => 'F';

  @override
  String get honoree3Name => 'Dr. Fahd Al-Otaibi';

  @override
  String get honoree3Org => 'Manuscript Editing · Saudi Arabia';

  @override
  String get honoree4Letter => 'H';

  @override
  String get honoree4Name => 'Eng. Hassan Al-Amin';

  @override
  String get honoree4Org => 'Mechanical Engineering · Sudan';

  @override
  String get honoree5Letter => 'S';

  @override
  String get honoree5Name => 'Prof. Salma Al-Naqib';

  @override
  String get honoree5Org => 'History of Medicine · Jordan';

  @override
  String get honoree6Letter => 'Y';

  @override
  String get honoree6Name => 'Dr. Yahya Al-Zahrani';

  @override
  String get honoree6Org => 'Manuscript Libraries · Yemen';

  @override
  String get fairEyebrow => 'Side visit · Cairo International Book Fair';

  @override
  String get fairTitle => 'Book Fair';

  @override
  String get fairDateMonth => 'January';

  @override
  String get fairDateDay => '26';

  @override
  String get fairDateWeekday => 'Tuesday';

  @override
  String get fairHeroTimePlace => '4:30 PM · Egypt Exhibition Center';

  @override
  String get fairHeroTitle => 'Private tour for conference guests';

  @override
  String get fairProgramHeading => 'Visit program';

  @override
  String get fairStep1Title => 'Arrival and reception';

  @override
  String get fairStep1Sub => 'VIP gate';

  @override
  String get fairStep2Title => 'Supreme Council pavilion';

  @override
  String get fairStep2Sub => 'Conference publications and selected manuscripts';

  @override
  String get fairStep3Title => 'Inventors\' corner';

  @override
  String get fairStep3Sub => 'Models of al-Jazari\'s machines';

  @override
  String get fairStep4Title => 'Return to the hotel';

  @override
  String get fairStep4Sub => 'Your car will be waiting';

  @override
  String get fairGiftToast =>
      'The gift will be presented at the Council pavilion';

  @override
  String get fairConfirm => 'Confirm attendance';

  @override
  String get fairConfirmedToast => 'Your attendance on the tour is confirmed';

  @override
  String get fairMap => 'Map';

  @override
  String get fairConfirmed => 'Attendance confirmed';

  @override
  String get fairGiftTitle => 'Conference gift';

  @override
  String get fairGiftDesc =>
      'A Council edition of al-Jazari\'s “Book of Ingenious Devices”';

  @override
  String get carReqMyRequests => 'Requests';

  @override
  String get carReqService => 'Transport service';

  @override
  String get carReqWhereTo => 'Where to?';

  @override
  String get carReqInfo =>
      'Operations will review your request, assign the nearest available car and notify you of the details.';

  @override
  String get carReqSending => 'Sending…';

  @override
  String get carReqConfirm => 'Confirm request';

  @override
  String get carReqDestination => 'Destination';

  @override
  String get carReqDestinationHint => 'e.g. Al Masa Hotel · Main entrance';

  @override
  String get carReqMapsLink => 'Google Maps link to the destination';

  @override
  String get carReqPaste => 'Paste';

  @override
  String get carReqDate => 'Date';

  @override
  String get carReqDateToday => 'Today';

  @override
  String get carReqStart => 'Start time';

  @override
  String get carReqEnd => 'End time';

  @override
  String get carReqChoose => 'Choose';

  @override
  String get carReqOptional => 'Optional';

  @override
  String get carReqNotesLabel => 'Notes';

  @override
  String get carReqNotesHint => 'Anything that helps the operations room';

  @override
  String get carReqCairoTime => 'All times are Cairo time.';

  @override
  String get carReqErrDestination => 'Enter the destination.';

  @override
  String get carReqErrMapsInvalid => 'This isn\'t a Google Maps link.';

  @override
  String get carReqErrDatePast => 'The date can\'t be in the past.';

  @override
  String get carReqErrStartRequired => 'Choose a start time.';

  @override
  String get carReqErrStartPast =>
      'That start time has passed. Choose a later one.';

  @override
  String get carReqErrAfterReturn =>
      'This is after your return flight. Choose an earlier time.';

  @override
  String get carReqErrEndBeforeStart =>
      'The end time must be after the start time.';

  @override
  String get carReqErrSend =>
      'The request could not be sent. Please try again.';

  @override
  String get carReqErrNotReady => 'Car requests are not available yet.';

  @override
  String get reqSentTitle => 'Car request';

  @override
  String get reqSentHeadline => 'Request sent';

  @override
  String get reqSentBody =>
      'Operations is reviewing your request. You will be notified of the car and driver details.';

  @override
  String get reqSentTrack => 'Track request';

  @override
  String get reqSentBackHome => 'Back to home';

  @override
  String get reqSentRequestNo => 'Request no.';

  @override
  String get reqSentStepReview => 'Review';

  @override
  String get reqSentStepAssign => 'Car assigned';

  @override
  String get reqSentStepNotify => 'Driver details';

  @override
  String get myReqSection => 'Transport';

  @override
  String get myReqTitle => 'My requests';

  @override
  String get myReqNewCar => 'New car request';

  @override
  String myReqActiveNo(String no) {
    return 'Request no. $no';
  }

  @override
  String get myCarSection => 'Your assigned car';

  @override
  String get myCarTitle => 'My car';

  @override
  String get myCarCalling => 'Calling the driver…';

  @override
  String get myCarChatOpened => 'Chat with the driver opened';

  @override
  String get myCarTrack => 'Track car';

  @override
  String get myCarOtherDestination => 'Request a car elsewhere';

  @override
  String get myCarPlateBand => 'مصر EGYPT';

  @override
  String get myCarDriverInitial => 'M';

  @override
  String get myCarDriverRole => 'Your driver throughout the conference';

  @override
  String get carTrackTitle => 'Car tracking';

  @override
  String get carTrackShareSpot => 'Share waiting point';

  @override
  String get carTrackShared => 'Waiting point shared with the driver';

  @override
  String carTrackMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes',
      one: 'minute',
    );
    return '$_temp0';
  }

  @override
  String get carTrackOnTheWay => 'On its way to you';

  @override
  String carTrackArrives(String time) {
    return 'Arrives $time';
  }

  @override
  String get carTrackDistance => '2.4 km · via the Nile Corniche';

  @override
  String get carTrackManualNote => 'Location is updated manually by operations';

  @override
  String get mapTitle => 'Venue map';

  @override
  String get mapTabVenue => 'Venue';

  @override
  String get mapTabHotel => 'Hotel';

  @override
  String get mapTabExhibition => 'Exhibition';

  @override
  String get mapComingSoon => 'Map coming soon';

  @override
  String get mapYourSeat => 'Your seat';

  @override
  String get mapMainHall => 'Main Hall';

  @override
  String mapHall(String number) {
    return 'Hall $number';
  }

  @override
  String get mapVipHall => 'VIP Hall';

  @override
  String get mapLounge => 'Lounge & Prayer';

  @override
  String get accountMenuLightMode => 'Light Mode';

  @override
  String get accountMenuGlassMode => 'Glass Mode';

  @override
  String get bioFingerprint => 'fingerprint';

  @override
  String get bioFaceId => 'Face ID';

  @override
  String bioLogin(String method) {
    return 'Sign in with $method';
  }

  @override
  String bioPromptTitle(String method) {
    return 'Turn on $method sign-in?';
  }

  @override
  String bioPromptBody(String method) {
    return 'Next time you can sign in with your $method instead of typing your password. You can turn it off at any time in My Account.';
  }

  @override
  String get bioEnable => 'Turn on';

  @override
  String get bioNotNow => 'Not now';

  @override
  String get bioReason => 'Confirm it is you to sign in';

  @override
  String bioEnabled(String method) {
    return 'Sign-in with $method is on';
  }

  @override
  String bioDisabled(String method) {
    return 'Sign-in with $method is off';
  }

  @override
  String get bioExpired =>
      'To keep your account safe, please sign in with your password this time.';

  @override
  String get bioLocked =>
      'Too many failed attempts. Unlock your phone with its passcode, then try again.';

  @override
  String get bioFailed =>
      'We could not confirm your identity. Try again or use your password.';

  @override
  String get myReqFilterAll => 'All';

  @override
  String get myReqEmpty =>
      'No requests yet. Request a car and it will show here.';

  @override
  String get myReqEmptyFiltered => 'No requests with this status.';

  @override
  String get myReqLoadFailed => 'Could not load your requests.';

  @override
  String get myReqRetry => 'Try again';

  @override
  String get reqStatusPending => 'Pending';

  @override
  String get reqStatusUnderReview => 'Under review';

  @override
  String get reqStatusApproved => 'Approved';

  @override
  String get reqStatusRejected => 'Rejected';

  @override
  String get reqStatusClosed => 'Closed';

  @override
  String get reqStatusCancelled => 'Cancelled';

  @override
  String get reqDetWhen => 'Trip time';

  @override
  String get reqDetOpenMap => 'Open in Google Maps';

  @override
  String get reqDetMapFailed => 'Could not open the link.';

  @override
  String get reqDetRejectReason => 'Reason for rejection';

  @override
  String get reqDetNoReason => 'The operations room gave no reason.';

  @override
  String get reqDetOpsReply => 'Operations room reply';

  @override
  String get reqDetEta => 'Car expected at';

  @override
  String get reqDetCar => 'Car';

  @override
  String get reqDetPlate => 'Plate';

  @override
  String get reqDetDriver => 'Driver';

  @override
  String get reqDetDriverPhone => 'Driver’s Phone';

  @override
  String get reqDetFinal => 'This request has ended and can\'t be changed.';

  @override
  String get reqDetCancel => 'Cancel request';

  @override
  String get reqDetCancelling => 'Cancelling…';

  @override
  String get reqDetCancelTitle => 'Cancel this request?';

  @override
  String get reqDetCancelBody =>
      'The operations room will no longer handle it.';

  @override
  String get reqDetCancelKeep => 'Keep it';

  @override
  String get reqDetCancelConfirm => 'Yes, cancel';

  @override
  String get reqDetCancelled => 'Request cancelled.';

  @override
  String get reqDetCancelFailed =>
      'The request could not be cancelled. Please try again.';

  @override
  String get sessionEnded => 'Your session has ended. Please sign in again.';

  @override
  String get homeYourCar => 'Your car';

  @override
  String homeCarArrives(String time) {
    return 'Arrives $time';
  }

  @override
  String get homeCallDriver => 'Call the driver';

  @override
  String get homeRideDetails => 'Request details';

  @override
  String get carReqErrOpenExists =>
      'You already have an open car request. You can ask for a new car once it is closed or cancelled.';

  @override
  String get carReqErrDestinationLong =>
      'The destination is too long. Keep it to 500 characters or fewer.';

  @override
  String get carReqErrNotesLong =>
      'The notes are too long. Please shorten them.';

  @override
  String get navSupport => 'Support';

  @override
  String get supEyebrow => 'We are here to help';

  @override
  String get supTitle => 'Support requests';

  @override
  String get supTypeCar => 'Car';

  @override
  String get supTypeStay => 'Stay';

  @override
  String get supTypeReception => 'Reception';

  @override
  String get supTypeInquiry => 'Inquiry';

  @override
  String get supYours => 'Your requests';

  @override
  String supOpen(String count) {
    return 'Open $count';
  }

  @override
  String supEnded(String count) {
    return 'Ended $count';
  }

  @override
  String get supYou => 'You';

  @override
  String get supTeam => 'Support team';

  @override
  String get supTeamOps => 'the operations room';

  @override
  String get supTeamStay => 'the accommodation officer';

  @override
  String get supTeamReception => 'the reception officer';

  @override
  String get supHelp => 'How can we help?';

  @override
  String get supEmpty =>
      'Choose a request type above. It goes straight to the right team, and you follow the replies here.';

  @override
  String get supNoneOpen => 'No open requests.';

  @override
  String get supNoneEnded => 'No ended requests.';

  @override
  String get supNew => 'New request';

  @override
  String get supKind => 'Request type';

  @override
  String get supHint => 'Write your request here…';

  @override
  String get supTextRequired => 'Write your request first.';

  @override
  String get supAttach => 'Attach a photo or file';

  @override
  String get supAttachPhoto => 'Photo';

  @override
  String get supAttachFile => 'File';

  @override
  String get supNotify =>
      'You get a notification for every reply or change to the request.';

  @override
  String get supSend => 'Send request';

  @override
  String get supPickup => 'Pick-up place';

  @override
  String get supPickupHint => 'For example: Al Masa Hotel, main entrance';

  @override
  String supCarTo(String place) {
    return 'Car to $place';
  }

  @override
  String supFrom(String place) {
    return 'From: $place';
  }

  @override
  String get supFileType => 'Only photos and PDF files can be attached.';

  @override
  String get supFileBig => 'The file is larger than 5 MB.';

  @override
  String get supFilePickFailed => 'Could not open the file.';

  @override
  String get supAttachFailed => 'Could not attach the file. Please try again.';

  @override
  String get supAttachFailedSent =>
      'The request was sent, but a file was not attached. Attach it here.';

  @override
  String get supNotStarted => 'The team has not started the review yet';

  @override
  String get supInReview => 'The team is reviewing your request';

  @override
  String supStepSent(String team) {
    return 'Request sent to $team';
  }

  @override
  String get supStepApproved => 'Approved, and a car assigned';

  @override
  String get supStepClosed => 'Request closed';

  @override
  String get supStepRejected => 'Request rejected';

  @override
  String get supStepCancelled => 'Request cancelled';

  @override
  String get supStepInProgress => 'In progress';

  @override
  String get supAddDetails =>
      'You can add any details here. You will be notified of the reply.';

  @override
  String get supCarArrives => 'The car arrives';

  @override
  String supDriver(String name) {
    return 'Driver: $name';
  }

  @override
  String get supComment => 'Write a comment…';

  @override
  String get supCommentFailed =>
      'Could not send the comment. Please try again.';

  @override
  String get supEndedNote =>
      'This request has ended and takes no more comments.';

  @override
  String get supLoadFailed => 'Could not load the request.';

  @override
  String get supErrChanged =>
      'The request has just changed. Check its status, then try again.';

  @override
  String get supErrTransition => 'This can no longer be done to the request.';

  @override
  String get supErrSchedule =>
      'You already have an approved trip at that time.';

  @override
  String get supErrNotFound => 'The request was not found.';

  @override
  String get notifMarkAll => 'Mark all read';

  @override
  String get notifMarkFailed =>
      'Could not mark the notifications as read. Please try again.';

  @override
  String get notifEmpty => 'No notifications';

  @override
  String get notifEmptyText =>
      'Updates on your requests and your car will appear here.';

  @override
  String get notifLoadFailed => 'Could not load the notifications.';

  @override
  String get calToday => 'Today';

  @override
  String get calMine => 'My schedule';

  @override
  String get calPrevMonth => 'Previous month';

  @override
  String get calNextMonth => 'Next month';

  @override
  String get calPrevWeek => 'Previous week';

  @override
  String get calNextWeek => 'Next week';

  @override
  String get calNoneDay => 'Nothing on this day';

  @override
  String calNearest(String day) {
    return 'Nearest: $day';
  }

  @override
  String get calNoProgram => 'The program is not out yet';

  @override
  String get calNoProgramText =>
      'Sessions and visits will show here once announced.';

  @override
  String calLoadFailed(String parts) {
    return 'Could not update: $parts';
  }

  @override
  String calUpdatedAt(String time) {
    return 'Last updated $time';
  }

  @override
  String get calSourceProgram => 'program';

  @override
  String get calSourceTrip => 'trip';

  @override
  String get calSourceStay => 'stay';

  @override
  String get calSourceCars => 'cars';

  @override
  String get calPlaceLater => 'Place to be announced';

  @override
  String calLeaves(String time) {
    return 'Leaves $time';
  }

  @override
  String get calEndsNextDay => 'Ends the next day';

  @override
  String get calConflict => 'Clash';

  @override
  String calConflictWith(String titles) {
    return 'Clashes with: $titles';
  }

  @override
  String calNight(String hotel, String n, String total) {
    return '$hotel · night $n of $total';
  }

  @override
  String get calTimes => 'All times are Cairo time';

  @override
  String get calEnded => 'Ended';

  @override
  String get calRoleChair => 'Chair';

  @override
  String get calRoleSpeaker => 'Speaker';

  @override
  String get calRoleResearcher => 'Researcher';

  @override
  String get calRoleParticipant => 'Attending';

  @override
  String get calYourPart => 'Your part';

  @override
  String get calAbout => 'About';

  @override
  String get calSpeakers => 'Speakers';

  @override
  String get calEventTitle => 'Appointment';

  @override
  String get calGone => 'This appointment is no longer available';

  @override
  String get calGoneText =>
      'It may have been cancelled or moved. The calendar has the latest.';

  @override
  String get calBack => 'Go back';

  @override
  String get calEventFailed => 'Could not load the appointment';

  @override
  String get calTypeOpening => 'Opening session';

  @override
  String get calTypeScientific => 'Scientific session';

  @override
  String get calTypeWorkshop => 'Workshop';

  @override
  String get calTypeClosing => 'Closing session';

  @override
  String get calTypeVisit => 'Visit';

  @override
  String get calTypeBookFair => 'Book fair seminar';

  @override
  String get calTypeFieldVisit => 'Field visit';

  @override
  String get calTypeEntertainment => 'Leisure visit';

  @override
  String calUntil(String time) {
    return 'Until $time';
  }

  @override
  String calCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n appointments',
      one: '1 appointment',
    );
    return '$_temp0';
  }

  @override
  String get calCairoTime => 'Cairo time';

  @override
  String get navProgramFull => 'Program';

  @override
  String get progLoadFailed => 'Could not load the program';

  @override
  String get homeRailChair => 'You chair';

  @override
  String get homeRailTakeOff => 'Take-off';

  @override
  String get homeRailArrival => 'Arrival';

  @override
  String get homeRailDeparture => 'Departure';

  @override
  String get homeRailHotelIn => 'Check-in';

  @override
  String get homeRailHotelOut => 'Check-out';

  @override
  String get homeRailCar => 'Car';

  @override
  String get homeNoPlans => 'Nothing on your schedule yet';

  @override
  String get homePlansFailed => 'Could not load your schedule';

  @override
  String get supRoleStay => 'Accommodation officer';

  @override
  String get supRoleReception => 'Reception officer';

  @override
  String get supRoleCars => 'Car officer';

  @override
  String get supRoleCoordinator => 'Coordinator';

  @override
  String get supRoleFlights => 'Flight officer';

  @override
  String get supRoleOps => 'Operations room';

  @override
  String get supRoleAdmin => 'Conference management';

  @override
  String get calCtxHotel => 'Hotel';

  @override
  String get calCtxOfficer => 'Reception';

  @override
  String get calCtxCar => 'Your car';

  @override
  String get calCtxNextCar => 'Next car';

  @override
  String get calFilterAll => 'All';

  @override
  String get calFilterTransport => 'Transport';

  @override
  String get calFilterProgram => 'Program';

  @override
  String get calFilterMine => 'My part';

  @override
  String get calNoneTransport => 'No transport on this day';

  @override
  String get calNoneProgram => 'No events on this day';

  @override
  String get calNoneMine => 'You have no part on this day';

  @override
  String calSeat(String seat) {
    return 'Seat $seat';
  }

  @override
  String calRowSeat(String row, String seat) {
    return 'Row $row · Seat $seat';
  }

  @override
  String get calYourSeat => 'Your seat';

  @override
  String get homeRailTransit => 'Transit';

  @override
  String get calPrivate => 'Private appointment';

  @override
  String get calSourceAppointments => 'private appointments';

  @override
  String get calStatusNow => 'Your status now';

  @override
  String get calStatusAwaiting => 'Awaiting your arrival';

  @override
  String get calStatusAirport => 'Arrived at the airport';

  @override
  String get calStatusToHotel => 'On the way to the hotel';

  @override
  String get calStatusHotel => 'At the hotel';

  @override
  String get calStatusHall => 'At the hall';

  @override
  String get calStatusVisit => 'On a visit';

  @override
  String get calStatusErrand => 'Out on an errand';

  @override
  String get calStatusCheckedOut => 'Checked out of the hotel';

  @override
  String get calStatusLeft => 'Left Egypt';

  @override
  String get calAboutAppointment => 'About';

  @override
  String get arrivalWelcome => 'Welcome to Cairo';

  @override
  String get arrivalContinue => 'Tap to continue';
}
