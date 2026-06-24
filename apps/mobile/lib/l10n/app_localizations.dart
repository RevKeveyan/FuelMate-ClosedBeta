import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hy.dart';
import 'app_localizations_ru.dart';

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
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('en'),
    Locale('hy'),
    Locale('ru')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'CarSpace'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'All services on one platform'**
  String get appTagline;

  /// No description provided for @valuePropStations.
  ///
  /// In en, this message translates to:
  /// **'Find nearby stations'**
  String get valuePropStations;

  /// No description provided for @valuePropPrices.
  ///
  /// In en, this message translates to:
  /// **'Community-verified prices'**
  String get valuePropPrices;

  /// No description provided for @valuePropTrust.
  ///
  /// In en, this message translates to:
  /// **'Trusted contributors'**
  String get valuePropTrust;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @stations.
  ///
  /// In en, this message translates to:
  /// **'Stations'**
  String get stations;

  /// No description provided for @stationsNearby.
  ///
  /// In en, this message translates to:
  /// **'Stations nearby'**
  String get stationsNearby;

  /// No description provided for @fuelJournal.
  ///
  /// In en, this message translates to:
  /// **'Fuel Journal'**
  String get fuelJournal;

  /// No description provided for @myCar.
  ///
  /// In en, this message translates to:
  /// **'My Car'**
  String get myCar;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @activityCenter.
  ///
  /// In en, this message translates to:
  /// **'Activity Center'**
  String get activityCenter;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @updatePrice.
  ///
  /// In en, this message translates to:
  /// **'Update price'**
  String get updatePrice;

  /// No description provided for @confirmPrice.
  ///
  /// In en, this message translates to:
  /// **'Confirm price'**
  String get confirmPrice;

  /// No description provided for @buildRoute.
  ///
  /// In en, this message translates to:
  /// **'Build route'**
  String get buildRoute;

  /// No description provided for @guestMode.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get guestMode;

  /// No description provided for @loginOrSignUp.
  ///
  /// In en, this message translates to:
  /// **'Log in or sign up'**
  String get loginOrSignUp;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get error;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noStations.
  ///
  /// In en, this message translates to:
  /// **'No stations nearby'**
  String get noStations;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @fuelType.
  ///
  /// In en, this message translates to:
  /// **'Fuel type'**
  String get fuelType;

  /// No description provided for @priceAmd.
  ///
  /// In en, this message translates to:
  /// **'Price (AMD)'**
  String get priceAmd;

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get comment;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @noFavorites.
  ///
  /// In en, this message translates to:
  /// **'No favorite stations'**
  String get noFavorites;

  /// No description provided for @noCars.
  ///
  /// In en, this message translates to:
  /// **'Add a car first'**
  String get noCars;

  /// No description provided for @noEntries.
  ///
  /// In en, this message translates to:
  /// **'No fuel entries yet'**
  String get noEntries;

  /// No description provided for @totalSpent.
  ///
  /// In en, this message translates to:
  /// **'Total spent'**
  String get totalSpent;

  /// No description provided for @refuelCount.
  ///
  /// In en, this message translates to:
  /// **'Refuels'**
  String get refuelCount;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @updates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get updates;

  /// No description provided for @totalDistance.
  ///
  /// In en, this message translates to:
  /// **'Total distance'**
  String get totalDistance;

  /// No description provided for @avgConsumption.
  ///
  /// In en, this message translates to:
  /// **'Avg consumption'**
  String get avgConsumption;

  /// No description provided for @costPerKm.
  ///
  /// In en, this message translates to:
  /// **'Cost per km'**
  String get costPerKm;

  /// No description provided for @expensesChart.
  ///
  /// In en, this message translates to:
  /// **'Expenses chart'**
  String get expensesChart;

  /// No description provided for @trustScore.
  ///
  /// In en, this message translates to:
  /// **'Trust score'**
  String get trustScore;

  /// No description provided for @priceUpdates.
  ///
  /// In en, this message translates to:
  /// **'Price updates'**
  String get priceUpdates;

  /// No description provided for @fuelEntries.
  ///
  /// In en, this message translates to:
  /// **'Fuel entries'**
  String get fuelEntries;

  /// No description provided for @reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviews;

  /// No description provided for @bannerSettings.
  ///
  /// In en, this message translates to:
  /// **'Banner settings'**
  String get bannerSettings;

  /// No description provided for @usefulBanners.
  ///
  /// In en, this message translates to:
  /// **'Useful banners'**
  String get usefulBanners;

  /// No description provided for @bestPriceBanners.
  ///
  /// In en, this message translates to:
  /// **'Best price banners'**
  String get bestPriceBanners;

  /// No description provided for @savingsBanners.
  ///
  /// In en, this message translates to:
  /// **'Savings banners'**
  String get savingsBanners;

  /// No description provided for @achievementBanners.
  ///
  /// In en, this message translates to:
  /// **'Achievement banners'**
  String get achievementBanners;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationSettings;

  /// No description provided for @priceChanged.
  ///
  /// In en, this message translates to:
  /// **'Price changed'**
  String get priceChanged;

  /// No description provided for @priceConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Price confirmed'**
  String get priceConfirmed;

  /// No description provided for @priceRejected.
  ///
  /// In en, this message translates to:
  /// **'Price rejected'**
  String get priceRejected;

  /// No description provided for @achievement.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievement;

  /// No description provided for @prices.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get prices;

  /// No description provided for @addReview.
  ///
  /// In en, this message translates to:
  /// **'Add review'**
  String get addReview;

  /// No description provided for @noReviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviews;

  /// No description provided for @priceConfirmedMsg.
  ///
  /// In en, this message translates to:
  /// **'Price confirmed'**
  String get priceConfirmedMsg;

  /// No description provided for @priceSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Price submitted'**
  String get priceSubmitted;

  /// No description provided for @mapkitKeyRequired.
  ///
  /// In en, this message translates to:
  /// **'Map tiles require a Yandex MapKit API key. The station list below still works.'**
  String get mapkitKeyRequired;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @allFuels.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allFuels;

  /// No description provided for @allBrands.
  ///
  /// In en, this message translates to:
  /// **'All brands'**
  String get allBrands;

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} reviews'**
  String reviewsCount(int count);

  /// No description provided for @noPrice.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get noPrice;

  /// No description provided for @filterByBrand.
  ///
  /// In en, this message translates to:
  /// **'Filter by brand'**
  String get filterByBrand;

  /// No description provided for @showStationList.
  ///
  /// In en, this message translates to:
  /// **'Show station list'**
  String get showStationList;

  /// No description provided for @hideStationList.
  ///
  /// In en, this message translates to:
  /// **'Hide station list'**
  String get hideStationList;

  /// No description provided for @stalePrice.
  ///
  /// In en, this message translates to:
  /// **'Stale'**
  String get stalePrice;

  /// No description provided for @freshPrice.
  ///
  /// In en, this message translates to:
  /// **'Fresh'**
  String get freshPrice;

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String hoursAgo(int hours);

  /// No description provided for @dismissBanner.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get dismissBanner;

  /// No description provided for @searchService.
  ///
  /// In en, this message translates to:
  /// **'Search for service'**
  String get searchService;

  /// No description provided for @locationDefault.
  ///
  /// In en, this message translates to:
  /// **'Yerevan, Center'**
  String get locationDefault;

  /// No description provided for @nearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest'**
  String get nearest;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeAuto;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @driving.
  ///
  /// In en, this message translates to:
  /// **'Driving'**
  String get driving;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @preferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// No description provided for @helpAbout.
  ///
  /// In en, this message translates to:
  /// **'Help & About'**
  String get helpAbout;

  /// No description provided for @correctingOutdated.
  ///
  /// In en, this message translates to:
  /// **'Correcting an outdated price'**
  String get correctingOutdated;

  /// No description provided for @attachPhoto.
  ///
  /// In en, this message translates to:
  /// **'Attach photo'**
  String get attachPhoto;

  /// No description provided for @sortDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get sortDistance;

  /// No description provided for @sortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get sortRecent;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @removedFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get removedFromFavorites;

  /// No description provided for @nextAchievement.
  ///
  /// In en, this message translates to:
  /// **'Next: Century Club'**
  String get nextAchievement;

  /// No description provided for @recentAchievements.
  ///
  /// In en, this message translates to:
  /// **'Recent achievements'**
  String get recentAchievements;

  /// No description provided for @carWash.
  ///
  /// In en, this message translates to:
  /// **'Car wash'**
  String get carWash;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @loginSuccess.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get loginSuccess;

  /// No description provided for @systemNotifications.
  ///
  /// In en, this message translates to:
  /// **'System notifications'**
  String get systemNotifications;

  /// No description provided for @exploreMap.
  ///
  /// In en, this message translates to:
  /// **'Explore map'**
  String get exploreMap;

  /// No description provided for @invalidInput.
  ///
  /// In en, this message translates to:
  /// **'Invalid input'**
  String get invalidInput;

  /// No description provided for @mapNotLoading.
  ///
  /// In en, this message translates to:
  /// **'Map not loading?'**
  String get mapNotLoading;

  /// No description provided for @useListView.
  ///
  /// In en, this message translates to:
  /// **'Use list'**
  String get useListView;

  /// No description provided for @currentPrice.
  ///
  /// In en, this message translates to:
  /// **'Current price'**
  String get currentPrice;

  /// No description provided for @photoAttached.
  ///
  /// In en, this message translates to:
  /// **'Photo attached'**
  String get photoAttached;

  /// No description provided for @contributorBadge.
  ///
  /// In en, this message translates to:
  /// **'Contributor'**
  String get contributorBadge;

  /// No description provided for @unitsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Units settings coming soon'**
  String get unitsComingSoon;

  /// No description provided for @stationsNearbyCount.
  ///
  /// In en, this message translates to:
  /// **'{count} nearby · {fuel}'**
  String stationsNearbyCount(int count, String fuel);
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
      <String>['en', 'hy', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hy':
      return AppLocalizationsHy();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
