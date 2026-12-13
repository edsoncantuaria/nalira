import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'models.dart';

/// App state: session, locale, my edition (with an offline cache of the
/// last edition and of every story I saved), sources, topics and payments.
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
  List<TopicInfo> topics = [];
  List<Article> favorites = [];
  List<Article> offlineArticles = [];
  List<Payment> payments = [];
  Map<String, bool> providers = {};
  bool loading = false;
  String? resetToken;

  bool get signedIn => user != null;

  Future<void> restore() async {
    resetToken = Uri.base.queryParameters['reset'];
    final prefs = await SharedPreferences.getInstance();
    localeCode = prefs.getString('locale') ?? 'en';
    try {
      final token = await _secure.read(key: 'verla_token');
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
    await _secure.write(key: 'verla_token', value: token);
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
    await _secure.delete(key: 'verla_token');
    user = null;
    edition = null;
    sources = [];
    favorites = [];
    offlineArticles = [];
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
