import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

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
    Locale('en'),
    Locale('es'),
    Locale('pt'),
    Locale('pt', 'BR'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Verla'**
  String get appName;

  /// No description provided for @landingKicker.
  ///
  /// In en, this message translates to:
  /// **'A daily edition, from chosen sources'**
  String get landingKicker;

  /// No description provided for @landingHeadline.
  ///
  /// In en, this message translates to:
  /// **'Chosen news, in one edition a day.'**
  String get landingHeadline;

  /// No description provided for @landingSub.
  ///
  /// In en, this message translates to:
  /// **'Trusted RSS and Atom feeds, followed topics, and Verla collects, deduplicates and lays out the edition — with favorites, offline reading and an e-mail digest.'**
  String get landingSub;

  /// No description provided for @landingStart.
  ///
  /// In en, this message translates to:
  /// **'Start edition'**
  String get landingStart;

  /// No description provided for @landingHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account'**
  String get landingHaveAccount;

  /// No description provided for @landingRule1Title.
  ///
  /// In en, this message translates to:
  /// **'Sources, validated'**
  String get landingRule1Title;

  /// No description provided for @landingRule1Body.
  ///
  /// In en, this message translates to:
  /// **'A feed address is checked for real before saving. No dead source enters the edition.'**
  String get landingRule1Body;

  /// No description provided for @landingRule2Title.
  ///
  /// In en, this message translates to:
  /// **'One story, once'**
  String get landingRule2Title;

  /// No description provided for @landingRule2Body.
  ///
  /// In en, this message translates to:
  /// **'The same headline from two sources appears once in the edition. Time spent reading, not skipping repeats.'**
  String get landingRule2Body;

  /// No description provided for @landingRule3Title.
  ///
  /// In en, this message translates to:
  /// **'What matters, kept'**
  String get landingRule3Title;

  /// No description provided for @landingRule3Body.
  ///
  /// In en, this message translates to:
  /// **'Favorites, offline reading and a summary that only uses the collected text, always with the source link.'**
  String get landingRule3Body;

  /// No description provided for @landingPlans.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get landingPlans;

  /// No description provided for @planFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get planFree;

  /// No description provided for @planPro.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get planPro;

  /// No description provided for @planFreeBody.
  ///
  /// In en, this message translates to:
  /// **'5 sources, daily edition, favorites and offline reading.'**
  String get planFreeBody;

  /// No description provided for @planProBody.
  ///
  /// In en, this message translates to:
  /// **'100 sources, summaries with source link, e-mail digest and priority collection.'**
  String get planProBody;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'/month'**
  String get perMonth;

  /// No description provided for @authLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Open edition'**
  String get authLoginTitle;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authRegisterTitle;

  /// No description provided for @authForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get authForgotTitle;

  /// No description provided for @authResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get authResetTitle;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get register;

  /// No description provided for @forgot.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get forgot;

  /// No description provided for @sendReset.
  ///
  /// In en, this message translates to:
  /// **'Send recovery link'**
  String get sendReset;

  /// No description provided for @resetDone.
  ///
  /// In en, this message translates to:
  /// **'Password set. Sign in now.'**
  String get resetDone;

  /// No description provided for @forgotSent.
  ///
  /// In en, this message translates to:
  /// **'If the e-mail has an account, the recovery link is on its way.'**
  String get forgotSent;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @navEdition.
  ///
  /// In en, this message translates to:
  /// **'Edition'**
  String get navEdition;

  /// No description provided for @navSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get navSources;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// No description provided for @navTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get navTopics;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @editionTitle.
  ///
  /// In en, this message translates to:
  /// **'Edition of the day'**
  String get editionTitle;

  /// No description provided for @editionLead.
  ///
  /// In en, this message translates to:
  /// **'Lead story'**
  String get editionLead;

  /// No description provided for @unreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String unreadCount(int count);

  /// No description provided for @sourcesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} sources'**
  String sourcesCount(int count);

  /// No description provided for @collectNow.
  ///
  /// In en, this message translates to:
  /// **'Collect now'**
  String get collectNow;

  /// No description provided for @collecting.
  ///
  /// In en, this message translates to:
  /// **'Collecting sources…'**
  String get collecting;

  /// No description provided for @collectedNew.
  ///
  /// In en, this message translates to:
  /// **'{count} new stories in the edition'**
  String collectedNew(int count);

  /// No description provided for @editionEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Edition is empty'**
  String get editionEmptyTitle;

  /// No description provided for @editionEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add the first source for Verla to collect the first edition.'**
  String get editionEmptyBody;

  /// No description provided for @addSource.
  ///
  /// In en, this message translates to:
  /// **'Add a source'**
  String get addSource;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'Offline — showing the saved edition'**
  String get offlineBanner;

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @unfavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove favorite'**
  String get unfavorite;

  /// No description provided for @saveOffline.
  ///
  /// In en, this message translates to:
  /// **'Save offline'**
  String get saveOffline;

  /// No description provided for @savedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved offline'**
  String get savedOffline;

  /// No description provided for @openOriginal.
  ///
  /// In en, this message translates to:
  /// **'Read at the source'**
  String get openOriginal;

  /// No description provided for @summarize.
  ///
  /// In en, this message translates to:
  /// **'Summarize'**
  String get summarize;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summaryTitle;

  /// No description provided for @summarySource.
  ///
  /// In en, this message translates to:
  /// **'Summary from the collected text of {source}'**
  String summarySource(String source);

  /// No description provided for @summaryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Summaries are not configured on this server yet. The full story stays available at the source.'**
  String get summaryUnavailable;

  /// No description provided for @markRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get markRead;

  /// No description provided for @markUnread.
  ///
  /// In en, this message translates to:
  /// **'Mark as unread'**
  String get markUnread;

  /// No description provided for @sourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sourcesTitle;

  /// No description provided for @sourcesSub.
  ///
  /// In en, this message translates to:
  /// **'Chosen feeds feed the edition, with validation before saving.'**
  String get sourcesSub;

  /// No description provided for @feedUrl.
  ///
  /// In en, this message translates to:
  /// **'Feed address (RSS or Atom)'**
  String get feedUrl;

  /// No description provided for @sourceName.
  ///
  /// In en, this message translates to:
  /// **'Source name'**
  String get sourceName;

  /// No description provided for @sourceTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get sourceTopic;

  /// No description provided for @validate.
  ///
  /// In en, this message translates to:
  /// **'Validate feed'**
  String get validate;

  /// No description provided for @feedValid.
  ///
  /// In en, this message translates to:
  /// **'Feed checked: {count} stories, latest is “{title}”.'**
  String feedValid(int count, String title);

  /// No description provided for @feedInvalid.
  ///
  /// In en, this message translates to:
  /// **'This feed could not be read. Check the address and try again.'**
  String get feedInvalid;

  /// No description provided for @saveSource.
  ///
  /// In en, this message translates to:
  /// **'Save source'**
  String get saveSource;

  /// No description provided for @suggested.
  ///
  /// In en, this message translates to:
  /// **'Sources to add in one tap'**
  String get suggested;

  /// No description provided for @sourcesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No sources yet'**
  String get sourcesEmptyTitle;

  /// No description provided for @sourcesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a first source so Verla can collect a first edition.'**
  String get sourcesEmptyBody;

  /// No description provided for @addSelected.
  ///
  /// In en, this message translates to:
  /// **'Add selected'**
  String get addSelected;

  /// No description provided for @newTopic.
  ///
  /// In en, this message translates to:
  /// **'New topic'**
  String get newTopic;

  /// No description provided for @chooseTopic.
  ///
  /// In en, this message translates to:
  /// **'Choose a topic'**
  String get chooseTopic;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @lastCollect.
  ///
  /// In en, this message translates to:
  /// **'Last collection'**
  String get lastCollect;

  /// No description provided for @neverCollected.
  ///
  /// In en, this message translates to:
  /// **'Not collected yet'**
  String get neverCollected;

  /// No description provided for @articlesInSource.
  ///
  /// In en, this message translates to:
  /// **'{count} stories'**
  String articlesInSource(int count);

  /// No description provided for @editSource.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editSource;

  /// No description provided for @deleteSource.
  ///
  /// In en, this message translates to:
  /// **'Remove source'**
  String get deleteSource;

  /// No description provided for @deleteSourceConfirm.
  ///
  /// In en, this message translates to:
  /// **'This source and its stories leave the edition.'**
  String get deleteSourceConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @logo.
  ///
  /// In en, this message translates to:
  /// **'Source logo'**
  String get logo;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTitle;

  /// No description provided for @savedFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get savedFavorites;

  /// No description provided for @savedOfflineTab.
  ///
  /// In en, this message translates to:
  /// **'Offline reading'**
  String get savedOfflineTab;

  /// No description provided for @savedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Favorite a story or save it for offline.'**
  String get savedEmpty;

  /// No description provided for @topicsTitle.
  ///
  /// In en, this message translates to:
  /// **'Followed topics'**
  String get topicsTitle;

  /// No description provided for @topicsSub.
  ///
  /// In en, this message translates to:
  /// **'The lead story comes from followed topics first.'**
  String get topicsSub;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @topicsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Topics appear when sources have topics.'**
  String get topicsEmpty;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @avatar.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get avatar;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get saved;

  /// No description provided for @digestTitle.
  ///
  /// In en, this message translates to:
  /// **'E-mail digest'**
  String get digestTitle;

  /// No description provided for @digestBody.
  ///
  /// In en, this message translates to:
  /// **'Unread stories by e-mail at the chosen hour (UTC).'**
  String get digestBody;

  /// No description provided for @digestOn.
  ///
  /// In en, this message translates to:
  /// **'Send digest'**
  String get digestOn;

  /// No description provided for @digestHour.
  ///
  /// In en, this message translates to:
  /// **'At this hour'**
  String get digestHour;

  /// No description provided for @digestSendNow.
  ///
  /// In en, this message translates to:
  /// **'Send digest now'**
  String get digestSendNow;

  /// No description provided for @digestSent.
  ///
  /// In en, this message translates to:
  /// **'Digest on its way with {count} stories.'**
  String digestSent(int count);

  /// No description provided for @smtpUnavailable.
  ///
  /// In en, this message translates to:
  /// **'E-mail is not configured on this server yet, so the digest cannot be sent.'**
  String get smtpUnavailable;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get passwordChanged;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Account, sources and saved stories are deleted. This cannot be undone.'**
  String get deleteAccountConfirm;

  /// No description provided for @billingTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan and payments'**
  String get billingTitle;

  /// No description provided for @currentPlan.
  ///
  /// In en, this message translates to:
  /// **'Current plan'**
  String get currentPlan;

  /// No description provided for @payWith.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get payWith;

  /// No description provided for @installments.
  ///
  /// In en, this message translates to:
  /// **'Installments'**
  String get installments;

  /// No description provided for @installmentsValue.
  ///
  /// In en, this message translates to:
  /// **'{count}x'**
  String installmentsValue(int count);

  /// No description provided for @payPartNow.
  ///
  /// In en, this message translates to:
  /// **'Pay part now'**
  String get payPartNow;

  /// No description provided for @amountNow.
  ///
  /// In en, this message translates to:
  /// **'Amount to pay now (R\$)'**
  String get amountNow;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Start payment'**
  String get checkout;

  /// No description provided for @openCheckout.
  ///
  /// In en, this message translates to:
  /// **'Open checkout'**
  String get openCheckout;

  /// No description provided for @pixCopy.
  ///
  /// In en, this message translates to:
  /// **'Pix copy-and-paste'**
  String get pixCopy;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get copied;

  /// No description provided for @providerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This payment method is not configured on this server yet. Choose another one.'**
  String get providerUnavailable;

  /// No description provided for @paymentsHistory.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsHistory;

  /// No description provided for @paymentPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get paymentPending;

  /// No description provided for @paymentPartial.
  ///
  /// In en, this message translates to:
  /// **'Partially paid'**
  String get paymentPartial;

  /// No description provided for @paymentPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paymentPaid;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @payRemainder.
  ///
  /// In en, this message translates to:
  /// **'Pay the rest with Pix'**
  String get payRemainder;

  /// No description provided for @noPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments yet.'**
  String get noPayments;

  /// No description provided for @searchStories.
  ///
  /// In en, this message translates to:
  /// **'Search stories'**
  String get searchStories;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something failed. Try again.'**
  String get errorGeneric;

  /// No description provided for @errorCredentials.
  ///
  /// In en, this message translates to:
  /// **'E-mail or password does not match.'**
  String get errorCredentials;

  /// No description provided for @errorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This e-mail already has an account. Sign in instead.'**
  String get errorEmailInUse;

  /// No description provided for @errorShortPassword.
  ///
  /// In en, this message translates to:
  /// **'Password needs at least 8 characters.'**
  String get errorShortPassword;

  /// No description provided for @errorInvalidData.
  ///
  /// In en, this message translates to:
  /// **'Check the fields and try again.'**
  String get errorInvalidData;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @editionNumber.
  ///
  /// In en, this message translates to:
  /// **'Edition'**
  String get editionNumber;

  /// No description provided for @byAuthor.
  ///
  /// In en, this message translates to:
  /// **'by {author}'**
  String byAuthor(String author);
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
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
