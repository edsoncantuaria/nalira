// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Nalira';

  @override
  String get landingKicker => 'A daily edition, from chosen sources';

  @override
  String get landingHeadline => 'Chosen news, in one edition a day.';

  @override
  String get landingSub =>
      'Trusted RSS and Atom feeds, followed topics, and Nalira collects, deduplicates and lays out the edition — with favorites, offline reading and an e-mail digest.';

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
      'Add the first source for Nalira to collect the first edition.';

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
      'Add a first source so Nalira can collect a first edition.';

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

  @override
  String get naliraConfirm => 'Confirm';

  @override
  String get undo => 'Undo';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get markedAllRead => 'Stories marked as read';

  @override
  String get scopeSubtitle => 'Filtered river: pasta, topic or source';

  @override
  String get closeReading => 'Close reading';

  @override
  String get navSearch => 'Search';

  @override
  String get searchTitle => 'Search stories';

  @override
  String get searchSub =>
      'Search every collected story, with topic, source and unread filters.';

  @override
  String get filterUnread => 'Unread';

  @override
  String get filterTopic => 'Topic';

  @override
  String get filterSource => 'Source';

  @override
  String get filterAll => 'All';

  @override
  String searchResults(int count) {
    return '$count results';
  }

  @override
  String get searchEmpty => 'No story matches this search.';

  @override
  String get expandColumn => 'Expand sources column';

  @override
  String get collapseColumn => 'Collapse sources column';

  @override
  String get folders => 'Pastas';

  @override
  String get newFolder => 'New pasta';

  @override
  String get foldersEmpty =>
      'No pasta yet. Group related sources into a pasta.';

  @override
  String get foldersTreeEmpty => 'No pasta yet';

  @override
  String get folderName => 'Pasta name';

  @override
  String get folder => 'Pasta';

  @override
  String get noFolder => 'No pasta';

  @override
  String get saveFolder => 'Save pasta';

  @override
  String get renameFolder => 'Rename pasta';

  @override
  String get deleteFolder => 'Delete pasta';

  @override
  String get folderDeleted => 'Pasta deleted. The sources stay in the reader.';

  @override
  String deleteFolderConfirm(String name) {
    return 'Delete the pasta $name? The sources inside keep collecting and stay in the reader.';
  }

  @override
  String get delete => 'Delete';

  @override
  String sourcesInFolder(int count) {
    return '$count sources';
  }

  @override
  String get moveToFolder => 'Move to pasta';

  @override
  String get mySources => 'Sources';

  @override
  String get topicsFollowed => 'Followed topics';

  @override
  String get topicsFollowedEmpty =>
      'Follow a topic on the sources screen to lift it in the edition.';

  @override
  String get sourcesTreeEmpty => 'No source yet. Add one to start the edition.';

  @override
  String get sourceDeleted =>
      'Source removed. The collected stories of other sources stay.';

  @override
  String get opmlExport => 'Export OPML';

  @override
  String get opmlImport => 'Import OPML';

  @override
  String opmlExported(String filename) {
    return 'OPML saved as $filename';
  }

  @override
  String opmlImported(int imported, int duplicated) {
    return 'OPML imported: $imported sources, $duplicated already existed.';
  }

  @override
  String get opmlPasteTitle => 'Paste the OPML';

  @override
  String get opmlPasteBody =>
      'Paste the content of the OPML file to import the feeds listed there.';

  @override
  String get reportTitle => 'Reading report';

  @override
  String get reportUnavailable =>
      'The reading report appears after the first collection.';

  @override
  String get reportRead => 'Read';

  @override
  String get reportUnread => 'Unread';

  @override
  String get reportFavorites => 'Favorites';

  @override
  String get reportOffline => 'Offline';

  @override
  String get reportLast7 => 'Last 7 days';

  @override
  String get reportCollected => 'Collected';

  @override
  String get reportReadLabel => 'Read';

  @override
  String get exportData => 'Export data';

  @override
  String exportDone(String filename) {
    return 'Data exported as $filename';
  }

  @override
  String get landingLimitNote =>
      'Summaries and the e-mail digest need environment keys; without them the feature says so, it never fakes.';

  @override
  String get landingHowTitle => 'How it works';

  @override
  String get landingStep1Title => 'Choose sources and pastas';

  @override
  String get landingStep1Body =>
      'A feed address is validated for real before saving. Pastas group related sources; topics lift stories in the edition.';

  @override
  String get landingStep2Title => 'Collection with deduplication';

  @override
  String get landingStep2Body =>
      'The same headline from two sources appears once, by canonical URL and normalized title.';

  @override
  String get landingStep3Title => 'Clean reading, favorites, offline';

  @override
  String get landingStep3Body =>
      'The collected text opens without the source page clutter; favorites and offline saving stay on the device too.';

  @override
  String get landingStep4Title => 'Digest at the chosen hour';

  @override
  String get landingStep4Body =>
      'The unread stories of the day go by e-mail at the hour chosen in the account.';

  @override
  String get landingProofKicker => 'Live proof of the interface';

  @override
  String get proofReset => 'Restart the proof';

  @override
  String get proofTopicsTitle => 'Pick the topics and the edition assembles';

  @override
  String get proofTopicsBody =>
      'The proof uses labeled example stories to show the real flow: topics, deduplication, reading and digest.';

  @override
  String get proofTopicsLabel => 'Example topics';

  @override
  String get proofTopicCity => 'City';

  @override
  String get proofTopicWorld => 'World';

  @override
  String get proofTopicTech => 'Tech';

  @override
  String get proofAssemble => 'Assemble edition';

  @override
  String get proofAssembleNote =>
      'The same rule as the real reader: what enters once, does not repeat.';

  @override
  String get proofEditionLabel => 'Edition of the day';

  @override
  String get proofEditionTitle => 'Deduplicated edition, newest first';

  @override
  String get proofDuplicateNote =>
      'Same headline via two sources — shown once.';

  @override
  String get proofEditionNote => 'Tap a story to open the clean reading.';

  @override
  String get proofStory1Title =>
      'Summit closes climate deal after a night of negotiation';

  @override
  String get proofStory1Source => 'Fio do Mundo';

  @override
  String get proofStory2Title =>
      'Central market opens on Saturday with regional producers';

  @override
  String get proofStory2Source => 'Jornal da Cidade';

  @override
  String get proofStory3Title =>
      'Public library extends hours and opens a reading room';

  @override
  String get proofStory3Source => 'Jornal da Cidade';

  @override
  String get proofStory4Title =>
      'Feed readers grow again as social feeds tire people out';

  @override
  String get proofStory4Source => 'Circuito';

  @override
  String get proofReadingKicker => 'Clean reading';

  @override
  String get proofReadingBody =>
      'The collected text opens in clean reading, without the crowded source page. The optional summary uses only this text and always returns the source link.';

  @override
  String get proofFavorite => 'Favorite';

  @override
  String get proofOffline => 'Save offline';

  @override
  String get proofBackEdition => 'Back to the edition';

  @override
  String get proofDigestNext => 'Set the digest';

  @override
  String get proofDigestTitle => 'E-mail digest';

  @override
  String get proofDigestHeading => 'Choose the hour of the digest';

  @override
  String get proofDigestBody =>
      'At the chosen hour, the unread stories of the day go by e-mail, with the source of each one.';

  @override
  String proofDigestSent(String hour) {
    return 'Digest set for $hour:00. At that hour, the unread stories go to the e-mail.';
  }

  @override
  String get proofBackReading => 'Back to reading';

  @override
  String get landingFaq => 'Questions';

  @override
  String get faq1Q => 'Does the summary invent anything?';

  @override
  String get faq1A =>
      'No. The summary is sent only when an OpenRouter key is configured, and it uses only the collected text. Without the key the button says so, honestly.';

  @override
  String get faq2Q => 'Can sources come from another reader?';

  @override
  String get faq2A =>
      'Yes. Sources import from OPML and export back to OPML, with every feed validated on import.';

  @override
  String get faq3Q => 'How much does Pro cost?';

  @override
  String get faq3A =>
      'R\$ 19.90 a month, with Pix, Mercado Pago or Stripe, in 1 to 12 installments. Part can be paid now and the rest later; the plan turns on only when fully paid.';

  @override
  String get faq4Q => 'Where does the reading happen?';

  @override
  String get faq4A =>
      'On Android, on the web and on iOS. The edition caches for offline reading, and every account state (sources, pastas, favorites, read marks) syncs on sign-in.';

  @override
  String get landingFooterNote =>
      'News content belongs to its sources; Nalira stores what the feeds publish and always links back to the original. Domains and payment providers are configured by environment at deploy time.';

  @override
  String get planNote =>
      'Payment providers are configured by environment at deploy; a provider without a key fails with a clear error.';
}
