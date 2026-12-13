// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Verla';

  @override
  String get landingKicker => 'A daily edition, from chosen sources';

  @override
  String get landingHeadline => 'Chosen news, in one edition a day.';

  @override
  String get landingSub =>
      'Trusted RSS and Atom feeds, followed topics, and Verla collects, deduplicates and lays out the edition — with favorites, offline reading and an e-mail digest.';

  @override
  String get landingStart => 'Start edition';

  @override
  String get landingHaveAccount => 'Already have an account';

  @override
  String get landingRule1Title => 'Sources, validated';

  @override
  String get landingRule1Body =>
      'A feed address is checked for real before saving. No dead source enters the edition.';

  @override
  String get landingRule2Title => 'One story, once';

  @override
  String get landingRule2Body =>
      'The same headline from two sources appears once in the edition. Time spent reading, not skipping repeats.';

  @override
  String get landingRule3Title => 'What matters, kept';

  @override
  String get landingRule3Body =>
      'Favorites, offline reading and a summary that only uses the collected text, always with the source link.';

  @override
  String get landingPlans => 'Plan';

  @override
  String get planFree => 'Free';

  @override
  String get planPro => 'Pro';

  @override
  String get planFreeBody =>
      '5 sources, daily edition, favorites and offline reading.';

  @override
  String get planProBody =>
      '100 sources, summaries with source link, e-mail digest and priority collection.';

  @override
  String get perMonth => '/month';

  @override
  String get authLoginTitle => 'Open edition';

  @override
  String get authRegisterTitle => 'Create account';

  @override
  String get authForgotTitle => 'Reset password';

  @override
  String get authResetTitle => 'Set a new password';

  @override
  String get name => 'Name';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Password';

  @override
  String get newPassword => 'New password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get login => 'Sign in';

  @override
  String get register => 'Create account';

  @override
  String get forgot => 'Reset password';

  @override
  String get sendReset => 'Send recovery link';

  @override
  String get resetDone => 'Password set. Sign in now.';

  @override
  String get forgotSent =>
      'If the e-mail has an account, the recovery link is on its way.';

  @override
  String get back => 'Back';

  @override
  String get navEdition => 'Edition';

  @override
  String get navSources => 'Sources';

  @override
  String get navSaved => 'Saved';

  @override
  String get navTopics => 'Topics';

  @override
  String get navAccount => 'Account';

  @override
  String get editionTitle => 'Edition of the day';

  @override
  String get editionLead => 'Lead story';

  @override
  String unreadCount(int count) {
    return '$count unread';
  }

  @override
  String sourcesCount(int count) {
    return '$count sources';
  }

  @override
  String get collectNow => 'Collect now';

  @override
  String get collecting => 'Collecting sources…';

  @override
  String collectedNew(int count) {
    return '$count new stories in the edition';
  }

  @override
  String get editionEmptyTitle => 'Edition is empty';

  @override
  String get editionEmptyBody =>
      'Add the first source for Verla to collect the first edition.';

  @override
  String get addSource => 'Add a source';

  @override
  String get offlineBanner => 'Offline — showing the saved edition';

  @override
  String get read => 'Read';

  @override
  String get unread => 'Unread';

  @override
  String get favorite => 'Favorite';

  @override
  String get unfavorite => 'Remove favorite';

  @override
  String get saveOffline => 'Save offline';

  @override
  String get savedOffline => 'Saved offline';

  @override
  String get openOriginal => 'Read at the source';

  @override
  String get summarize => 'Summarize';

  @override
  String get summaryTitle => 'Summary';

  @override
  String summarySource(String source) {
    return 'Summary from the collected text of $source';
  }

  @override
  String get summaryUnavailable =>
      'Summaries are not configured on this server yet. The full story stays available at the source.';

  @override
  String get markRead => 'Mark as read';

  @override
  String get markUnread => 'Mark as unread';

  @override
  String get sourcesTitle => 'Sources';

  @override
  String get sourcesSub =>
      'Chosen feeds feed the edition, with validation before saving.';

  @override
  String get feedUrl => 'Feed address (RSS or Atom)';

  @override
  String get sourceName => 'Source name';

  @override
  String get sourceTopic => 'Topic';

  @override
  String get validate => 'Validate feed';

  @override
  String feedValid(int count, String title) {
    return 'Feed checked: $count stories, latest is “$title”.';
  }

  @override
  String get feedInvalid =>
      'This feed could not be read. Check the address and try again.';

  @override
  String get saveSource => 'Save source';

  @override
  String get suggested => 'Sources to add in one tap';

  @override
  String get sourcesEmptyTitle => 'No sources yet';

  @override
  String get sourcesEmptyBody =>
      'Add a first source so Verla can collect a first edition.';

  @override
  String get addSelected => 'Add selected';

  @override
  String get newTopic => 'New topic';

  @override
  String get chooseTopic => 'Choose a topic';

  @override
  String get moreActions => 'More actions';

  @override
  String get lastCollect => 'Last collection';

  @override
  String get neverCollected => 'Not collected yet';

  @override
  String articlesInSource(int count) {
    return '$count stories';
  }

  @override
  String get editSource => 'Edit';

  @override
  String get deleteSource => 'Remove source';

  @override
  String get deleteSourceConfirm =>
      'This source and its stories leave the edition.';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get logo => 'Source logo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get savedTitle => 'Saved';

  @override
  String get savedFavorites => 'Favorites';

  @override
  String get savedOfflineTab => 'Offline reading';

  @override
  String get savedEmpty =>
      'Nothing here yet. Favorite a story or save it for offline.';

  @override
  String get topicsTitle => 'Followed topics';

  @override
  String get topicsSub => 'The lead story comes from followed topics first.';

  @override
  String get following => 'Following';

  @override
  String get follow => 'Follow';

  @override
  String get topicsEmpty => 'Topics appear when sources have topics.';

  @override
  String get accountTitle => 'Account';

  @override
  String get profile => 'Profile';

  @override
  String get avatar => 'Photo';

  @override
  String get language => 'Language';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved.';

  @override
  String get digestTitle => 'E-mail digest';

  @override
  String get digestBody => 'Unread stories by e-mail at the chosen hour (UTC).';

  @override
  String get digestOn => 'Send digest';

  @override
  String get digestHour => 'At this hour';

  @override
  String get digestSendNow => 'Send digest now';

  @override
  String digestSent(int count) {
    return 'Digest on its way with $count stories.';
  }

  @override
  String get smtpUnavailable =>
      'E-mail is not configured on this server yet, so the digest cannot be sent.';

  @override
  String get changePassword => 'Change password';

  @override
  String get passwordChanged => 'Password changed.';

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirm =>
      'Account, sources and saved stories are deleted. This cannot be undone.';

  @override
  String get billingTitle => 'Plan and payments';

  @override
  String get currentPlan => 'Current plan';

  @override
  String get payWith => 'Payment method';

  @override
  String get installments => 'Installments';

  @override
  String installmentsValue(int count) {
    return '${count}x';
  }

  @override
  String get payPartNow => 'Pay part now';

  @override
  String get amountNow => 'Amount to pay now (R\$)';

  @override
  String get checkout => 'Start payment';

  @override
  String get openCheckout => 'Open checkout';

  @override
  String get pixCopy => 'Pix copy-and-paste';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied.';

  @override
  String get providerUnavailable =>
      'This payment method is not configured on this server yet. Choose another one.';

  @override
  String get paymentsHistory => 'Payments';

  @override
  String get paymentPending => 'Pending';

  @override
  String get paymentPartial => 'Partially paid';

  @override
  String get paymentPaid => 'Paid';

  @override
  String get remaining => 'Remaining';

  @override
  String get payRemainder => 'Pay the rest with Pix';

  @override
  String get noPayments => 'No payments yet.';

  @override
  String get searchStories => 'Search stories';

  @override
  String get errorGeneric => 'Something failed. Try again.';

  @override
  String get errorCredentials => 'E-mail or password does not match.';

  @override
  String get errorEmailInUse =>
      'This e-mail already has an account. Sign in instead.';

  @override
  String get errorShortPassword => 'Password needs at least 8 characters.';

  @override
  String get errorInvalidData => 'Check the fields and try again.';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Try again';

  @override
  String get editionNumber => 'Edition';

  @override
  String byAuthor(String author) {
    return 'by $author';
  }
}
