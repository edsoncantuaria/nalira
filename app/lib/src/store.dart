import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'models.dart';

/// App state: session, locale, my edition (with an offline cache of the
/// last edition and of every story I saved), sources, pastas, topics,
/// payments, the river scope and the article open in the reading pane.
class AppState extends ChangeNotifier {
  AppState({Api? api}) : api = api ?? Api();

  final Api api;
  final _secure = const FlutterSecureStorage();

  User? user;
  String localeCode = 'en';
  Edition? edition;
  bool editionFromCache = false;
  List<Source> sources = [];
  List<SuggestedSource> suggested = [];
  List<Folder> folders = [];
  List<TopicInfo> topics = [];
  List<Article> favorites = [];
  List<Article> offlineArticles = [];
  List<Payment> payments = [];
  Map<String, bool> providers = {};
  bool loading = false;
  String? resetToken;
  Scope scope = const Scope.edition();
  List<Article>? scopeArticles;
  Article? reading;
  bool columnCollapsed = false;
  ReadingStats? stats;

  bool get signedIn => user != null;

  Future<void> restore() async {
    resetToken = Uri.base.queryParameters['reset'];
    final prefs = await SharedPreferences.getInstance();
    localeCode = prefs.getString('locale') ?? 'en';
    columnCollapsed = prefs.getBool('column_collapsed') ?? false;
    try {
      final token = await _secure.read(key: 'nalira_token');
      if (token != null && token.isNotEmpty) {
        api.token = token;
        final res = await api.get('/api/auth/me');
        user = User.fromJson(res['user'] as Json);
        localeCode = user!.locale;
      }
    } on Exception {
      // Offline or expired session: I start from the landing and can
      // still read my cached edition after signing in again.
      api.token = null;
    }
    notifyListeners();
  }

  Future<void> setLocale(String code) async {
    localeCode = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', code);
    notifyListeners();
  }

  Future<void> _saveSession(String token, User signedUser) async {
    user = signedUser;
    localeCode = signedUser.locale;
    await _secure.write(key: 'nalira_token', value: token);
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    final result = await api.register(name, email, password, localeCode);
    await _saveSession(result.token, result.user);
  }

  Future<void> login(String email, String password) async {
    final result = await api.login(email, password);
    await _saveSession(result.token, result.user);
  }

  Future<void> signOut() async {
    await api.logout();
    await _secure.delete(key: 'nalira_token');
    user = null;
    edition = null;
    sources = [];
    folders = [];
    favorites = [];
    offlineArticles = [];
    stats = null;
    reading = null;
    scope = const Scope.edition();
    notifyListeners();
  }

  Future<void> refreshMe() async {
    final res = await api.get('/api/auth/me');
    user = User.fromJson(res['user'] as Json);
    notifyListeners();
  }

  Future<void> loadEdition() async {
    loading = true;
    notifyListeners();
    try {
      final res = await api.get('/api/edition');
      edition = Edition.fromJson(res);
      editionFromCache = false;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('edition_cache', jsonEncode(res));
    } on Exception {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString('edition_cache');
      if (cached != null) {
        edition = Edition.fromJson(jsonDecode(cached) as Json);
        editionFromCache = true;
      } else {
        rethrow;
      }
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<int> collectAll() async {
    final res = await api.post('/api/collect');
    await loadEdition();
    await loadSources();
    return (res['inserted'] as num?)?.toInt() ?? 0;
  }

  Future<void> loadSources() async {
    final res = await api.get('/api/sources');
    sources = (res['sources'] as List<dynamic>)
        .map((s) => Source.fromJson(s as Json))
        .toList();
    if (suggested.isEmpty) {
      final sug = await api.get('/api/suggested-sources');
      suggested = (sug['sources'] as List<dynamic>)
          .map((s) => SuggestedSource.fromJson(s as Json))
          .toList();
    }
    notifyListeners();
  }

  Future<void> loadFolders() async {
    final res = await api.get('/api/folders');
    folders = (res['folders'] as List<dynamic>)
        .map((f) => Folder.fromJson(f as Json))
        .toList();
    notifyListeners();
  }

  Future<void> createFolder(String name) async {
    await api.post('/api/folders', {'name': name});
    await loadFolders();
  }

  Future<void> renameFolder(String id, String name) async {
    await api.patch('/api/folders/$id', {'name': name});
    await loadFolders();
  }

  Future<void> deleteFolder(String id) async {
    await api.delete('/api/folders/$id');
    if (scope.type == 'folder' && scope.id == id) {
      scope = const Scope.edition();
    }
    await loadFolders();
    await loadSources();
    await loadEdition();
  }

  Future<void> setSourceFolder(String sourceId, String folderId) async {
    await api.patch('/api/sources/$sourceId', {'folderId': folderId});
    await loadSources();
    await loadFolders();
  }

  Future<void> setScope(Scope value) async {
    scope = value;
    scopeArticles = null;
    reading = null;
    notifyListeners();
    if (value.isEdition) return;
    await reloadScope();
  }

  /// Reloads the scoped river (pasta, topic or source).
  Future<void> reloadScope() async {
    final s = scope;
    if (s.isEdition) return;
    final params = <String>[
      'limit=60',
      if (s.type == 'source') 'sourceId=${s.id}',
      if (s.type == 'topic') 'topic=${Uri.encodeQueryComponent(s.label)}',
      if (s.type == 'folder') 'folderId=${s.id}',
    ];
    try {
      final res = await api.get('/api/articles?${params.join('&')}');
      scopeArticles = (res['articles'] as List<dynamic>)
          .map((a) => Article.fromJson(a as Json))
          .toList();
    } on Exception {
      scopeArticles = [];
    }
    notifyListeners();
  }

  void openReader(Article article) {
    reading = article;
    notifyListeners();
  }

  void closeReader() {
    reading = null;
    notifyListeners();
  }

  Future<void> setColumnCollapsed(bool value) async {
    columnCollapsed = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('column_collapsed', value);
    notifyListeners();
  }

  /// Marks every unread story in the current scope read and returns the
  /// ids that were unread (for the undo action).
  Future<List<String>> markAllRead() async {
    final body = <String, dynamic>{
      if (scope.type == 'source') 'sourceId': scope.id,
      if (scope.type == 'topic') 'topic': scope.label,
      if (scope.type == 'folder') 'folderId': scope.id,
    };
    final res = await api.post('/api/articles/read-all', body);
    await loadEdition();
    return (res['ids'] as List<dynamic>).map((v) => v as String).toList();
  }

  Future<void> undoReadAll(List<String> ids) async {
    await api.post('/api/articles/read-all/undo', {'ids': ids});
    await loadEdition();
  }

  /// Search across the collected stories on the server.
  Future<List<Article>> searchArticles(
    String query, {
    String topic = '',
    String sourceId = '',
    bool unreadOnly = false,
  }) async {
    final params = <String>[
      'search=${Uri.encodeQueryComponent(query)}',
      'limit=60',
      if (topic.isNotEmpty) 'topic=${Uri.encodeQueryComponent(topic)}',
      if (sourceId.isNotEmpty) 'sourceId=$sourceId',
      if (unreadOnly) 'unread=1',
    ];
    final res = await api.get('/api/articles?${params.join('&')}');
    return (res['articles'] as List<dynamic>)
        .map((a) => Article.fromJson(a as Json))
        .toList();
  }

  Future<void> loadStats() async {
    final res = await api.get('/api/stats');
    stats = ReadingStats.fromJson(res);
    notifyListeners();
  }

  /// OPML of my sources (server build); the caller downloads or imports.
  Future<String> exportOpml() async {
    final res = await api.getRaw('/api/sources/opml');
    return res;
  }

  Future<({int imported, int duplicated, List<String> failed})> importOpml(
      String xml) async {
    final res = await api.post('/api/sources/opml', {'opml': xml});
    await loadSources();
    await loadFolders();
    await loadEdition();
    return (
      imported: (res['imported'] as num).toInt(),
      duplicated: (res['duplicated'] as num).toInt(),
      failed: (res['failed'] as List<dynamic>)
          .map((f) => ((f as Json)['url'] ?? '').toString())
          .where((u) => u.isNotEmpty)
          .toList(),
    );
  }

  Future<void> loadTopics() async {
    final res = await api.get('/api/topics');
    topics = (res['topics'] as List<dynamic>)
        .map((t) => TopicInfo.fromJson(t as Json))
        .toList();
    notifyListeners();
  }

  Future<void> setFollowed(List<String> followed) async {
    await api.put('/api/topics/followed', {'topics': followed});
    await loadTopics();
    await loadEdition();
  }

  Future<void> loadSaved() async {
    try {
      final fav = await api.get('/api/articles?favorite=1&limit=100');
      favorites = (fav['articles'] as List<dynamic>)
          .map((a) => Article.fromJson(a as Json))
          .toList();
      final off = await api.get('/api/articles?offline=1&limit=100');
      offlineArticles = (off['articles'] as List<dynamic>)
          .map((a) => Article.fromJson(a as Json))
          .toList();
    } on Exception {
      // Offline: my saved stories come from the local cache.
      offlineArticles = await cachedOfflineArticles();
    }
    notifyListeners();
  }

  Future<List<Article>> cachedOfflineArticles() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('offline_articles') ?? '[]';
    return (jsonDecode(raw) as List<dynamic>)
        .map((a) => Article.fromJson(a as Json))
        .toList();
  }

  Future<void> _cacheOffline(Article article) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await cachedOfflineArticles();
    current.removeWhere((a) => a.id == article.id);
    if (article.offline) current.insert(0, article);
    await prefs.setString(
      'offline_articles',
      jsonEncode(current.take(100).map((a) => a.toJson()).toList()),
    );
  }

  Future<Article> loadArticle(String id) async {
    try {
      final res = await api.get('/api/articles/$id');
      return Article.fromJson(res['article'] as Json);
    } on Exception {
      final cached = await cachedOfflineArticles();
      for (final article in cached) {
        if (article.id == id) return article;
      }
      rethrow;
    }
  }

  Future<Article> setArticleState(
    String id, {bool? favorite, bool? read, bool? offline}) async {
    final res = await api.patch('/api/articles/$id/state', {
      'favorite': ?favorite,
      'read': ?read,
      'offline': ?offline,
    });
    final article = Article.fromJson(res['article'] as Json);
    if (offline != null) await _cacheOffline(article);
    notifyListeners();
    return article;
  }

  Future<void> loadPayments() async {
    final plans = await api.get('/api/billing/plans');
    final rawProviders = plans['providers'] as Json? ?? {};
    providers = rawProviders.map((k, v) => MapEntry(k, v == true));
    final res = await api.get('/api/billing/payments');
    payments = (res['payments'] as List<dynamic>)
        .map((p) => Payment.fromJson(p as Json))
        .toList();
    notifyListeners();
  }
}
