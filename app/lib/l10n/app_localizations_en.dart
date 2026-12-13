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
  String get landingKicker => 'My edition, from my sources';

  @override
  String get landingHeadline =>
      'I read the news I chose, in one edition a day.';

  @override
  String get landingSub =>
      'I add the RSS and Atom feeds I trust, follow my topics, and Verla collects, deduplicates and lays out my edition — with favorites, offline reading and an e-mail digest.';

  @override
  String get landingStart => 'I start my edition';

  @override
  String get landingHaveAccount => 'I already have an account';

  @override
  String get landingRule1Title => 'My sources, validated';

  @override
  String get landingRule1Body =>
      'I paste a feed address and Verla checks it for real before I save it. No dead source enters my edition.';

  @override
  String get landingRule2Title => 'One story, once';

  @override
  String get landingRule2Body =>
      'The same headline from two sources appears once in my edition. I spend my time reading, not skipping repeats.';

  @override
  String get landingRule3Title => 'I keep what matters';

  @override
  String get landingRule3Body =>
      'I favorite, save for offline and ask for a summary that only uses the collected text, always with the source link.';

  @override
  String get landingPlans => 'My plan';

  @override
  String get planFree => 'Free';

  @override
  String get planPro => 'Pro';

  @override
  String get planFreeBody =>
      '5 sources, my daily edition, favorites and offline reading.';

  @override
  String get planProBody =>
      '100 sources, summaries with source link, e-mail digest and priority collection.';

  @override
  String get perMonth => '/month';

  @override
  String get authLoginTitle => 'I open my edition';

  @override
  String get authRegisterTitle => 'I create my account';

  @override
  String get authForgotTitle => 'I recover my password';

  @override
  String get authResetTitle => 'I set a new password';

  @override
  String get name => 'My name';

  @override
  String get email => 'My e-mail';

  @override
  String get password => 'My password';

  @override
  String get newPassword => 'My new password';

  @override
  String get currentPassword => 'My current password';

  @override
  String get login => 'Sign in';

  @override
  String get register => 'Create my account';

  @override
  String get forgot => 'I forgot my password';

  @override
  String get sendReset => 'Send my recovery link';

  @override
  String get resetDone => 'My password is set. I sign in now.';

  @override
  String get forgotSent =>
      'If my e-mail has an account, my recovery link is on its way.';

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
  String get editionTitle => 'My edition of the day';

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
  String get collecting => 'Collecting my sources…';

  @override
  String collectedNew(int count) {
    return '$count new stories in my edition';
  }

  @override
  String get editionEmptyTitle => 'My edition is empty';

  @override
  String get editionEmptyBody =>
      'I add my first source and Verla collects my first edition.';

  @override
  String get addSource => 'Add a source';

  @override
  String get offlineBanner => 'I am offline — showing my saved edition';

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
  String get summarize => 'Summarize for me';

  @override
  String get summaryTitle => 'My summary';

  @override
  String summarySource(String source) {
    return 'Summary from the collected text of $source';
  }

  @override
  String get summaryUnavailable =>
      'Summaries are not configured on this server yet. I can still read the full story at the source.';

  @override
  String get markRead => 'Mark as read';

  @override
  String get markUnread => 'Mark as unread';

  @override
  String get sourcesTitle => 'My sources';

  @override
  String get sourcesSub =>
      'The feeds I chose feed my edition. I validate before I save.';

  @override
  String get feedUrl => 'Feed address (RSS or Atom)';

  @override
  String get sourceName => 'Source name';

  @override
  String get sourceTopic => 'Topic';

  @override
  String get validate => 'Validate my feed';

  @override
  String feedValid(int count, String title) {
    return 'Feed checked: $count stories, latest is “$title”.';
  }

  @override
  String get feedInvalid =>
      'I could not read this feed. I check the address and try again.';

  @override
  String get saveSource => 'Save my source';

  @override
  String get suggested => 'Sources I can add in one tap';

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
      'I remove this source and its stories from my edition.';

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
  String get savedTitle => 'What I saved';

  @override
  String get savedFavorites => 'My favorites';

  @override
  String get savedOfflineTab => 'My offline reading';

  @override
  String get savedEmpty =>
      'Nothing here yet. I favorite a story or save it for offline.';

  @override
  String get topicsTitle => 'Topics I follow';

  @override
  String get topicsSub => 'My lead story comes from the topics I follow first.';

  @override
  String get following => 'Following';

  @override
  String get follow => 'Follow';

  @override
  String get topicsEmpty => 'My topics appear when my sources have topics.';

  @override
  String get accountTitle => 'My account';

  @override
  String get profile => 'My profile';

  @override
  String get avatar => 'My photo';

  @override
  String get language => 'My language';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved.';

  @override
  String get digestTitle => 'My e-mail digest';

  @override
  String get digestBody =>
      'I receive my unread stories by e-mail at the hour I choose (UTC).';

  @override
  String get digestOn => 'Send my digest';

  @override
  String get digestHour => 'At this hour';

  @override
  String get digestSendNow => 'Send my digest now';

  @override
  String digestSent(int count) {
    return 'My digest is on its way with $count stories.';
  }

  @override
  String get smtpUnavailable =>
      'E-mail is not configured on this server yet, so my digest cannot be sent.';

  @override
  String get changePassword => 'Change my password';

  @override
  String get passwordChanged => 'My password is changed.';

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountConfirm =>
      'I delete my account, my sources and my saved stories. This cannot be undone.';

  @override
  String get billingTitle => 'My plan and payments';

  @override
  String get currentPlan => 'My current plan';

  @override
  String get payWith => 'I pay with';

  @override
  String get installments => 'Installments';

  @override
  String installmentsValue(int count) {
    return '${count}x';
  }

  @override
  String get payPartNow => 'I pay part now';

  @override
  String get amountNow => 'Amount I pay now (R\$)';

  @override
  String get checkout => 'Start my payment';

  @override
  String get openCheckout => 'Open my checkout';

  @override
  String get pixCopy => 'My Pix copy-and-paste';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied.';

  @override
  String get providerUnavailable =>
      'This payment method is not configured on this server yet. I choose another one.';

  @override
  String get paymentsHistory => 'My payments';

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
  String get noPayments => 'I have no payments yet.';

  @override
  String get searchStories => 'Search my stories';

  @override
  String get errorGeneric => 'Something failed. I try again.';

  @override
  String get errorCredentials => 'My e-mail or password does not match.';

  @override
  String get errorEmailInUse =>
      'This e-mail already has an account. I sign in instead.';

  @override
  String get errorShortPassword => 'My password needs at least 8 characters.';

  @override
  String get errorInvalidData => 'I check the fields and try again.';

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
