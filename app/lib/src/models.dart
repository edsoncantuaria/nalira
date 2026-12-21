typedef Json = Map<String, dynamic>;

String _s(Object? value) => value is String ? value : '';
int _i(Object? value) => value is num ? value.toInt() : 0;
bool _b(Object? value) => value == true;

class User {
  User.fromJson(Json json)
      : id = _s(json['id']),
        name = _s(json['name']),
        email = _s(json['email']),
        avatar = _s(json['avatar']),
        locale = _s(json['locale']).isEmpty ? 'en' : _s(json['locale']),
        plan = _s(json['plan']).isEmpty ? 'free' : _s(json['plan']),
        planUntil = json['planUntil'] as String?,
        digestEnabled = _b(json['digestEnabled']),
        digestHour = _i(json['digestHour']);

  final String id;
  final String name;
  final String email;
  final String avatar;
  final String locale;
  final String plan;
  final String? planUntil;
  final bool digestEnabled;
  final int digestHour;
}

class Source {
  Source.fromJson(Json json)
      : id = _s(json['id']),
        name = _s(json['name']),
        siteUrl = _s(json['siteUrl']),
        feedUrl = _s(json['feedUrl']),
        logo = _s(json['logo']),
        topic = _s(json['topic']),
        folderId = _s(json['folderId']),
        lastFetchAt = json['lastFetchAt'] as String?,
        lastError = _s(json['lastError']),
        articleCount = _i(json['articleCount']);

  final String id;
  final String name;
  final String siteUrl;
  final String feedUrl;
  final String logo;
  final String topic;
  final String folderId;
  final String? lastFetchAt;
  final String lastError;
  final int articleCount;
}

class Folder {
  Folder.fromJson(Json json)
      : id = _s(json['id']),
        name = _s(json['name']),
        sourceCount = _i(json['sourceCount']);

  final String id;
  final String name;
  final int sourceCount;
}

class SuggestedSource {
  SuggestedSource.fromJson(Json json)
      : name = _s(json['name']),
        feedUrl = _s(json['feedUrl']),
        topic = _s(json['topic']);

  final String name;
  final String feedUrl;
  final String topic;
}

class Article {
  Article.fromJson(Json json)
      : id = _s(json['id']),
        sourceId = _s(json['sourceId']),
        sourceName = _s(json['sourceName']),
        sourceLogo = _s(json['sourceLogo']),
        topic = _s(json['topic']),
        url = _s(json['url']),
        title = _s(json['title']),
        summary = _s(json['summary']),
        content = _s(json['content']),
        imageUrl = _s(json['imageUrl']),
        author = _s(json['author']),
        categories = (json['categories'] as List<dynamic>? ?? [])
            .map((c) => c.toString())
            .toList(),
        publishedAt = DateTime.tryParse(_s(json['publishedAt'])) ?? DateTime.now(),
        favorite = _b(json['favorite']),
        read = _b(json['read']),
        offline = _b(json['offline']);

  final String id;
  final String sourceId;
  final String sourceName;
  final String sourceLogo;
  final String topic;
  final String url;
  final String title;
  final String summary;
  final String content;
  final String imageUrl;
  final String author;
  final List<String> categories;
  final DateTime publishedAt;
  final bool favorite;
  final bool read;
  final bool offline;

  Json toJson() => {
        'id': id, 'sourceId': sourceId, 'sourceName': sourceName,
        'sourceLogo': sourceLogo, 'topic': topic, 'url': url, 'title': title,
        'summary': summary, 'content': content, 'imageUrl': imageUrl,
        'author': author, 'categories': categories,
        'publishedAt': publishedAt.toIso8601String(),
        'favorite': favorite, 'read': read, 'offline': offline,
      };
}

class EditionSection {
  EditionSection(this.topic, this.articles);
  final String topic;
  final List<Article> articles;
}

class Edition {
  Edition.fromJson(Json json)
      : date = _s(json['date']),
        lead = json['lead'] == null
            ? null
            : Article.fromJson(json['lead'] as Json),
        sections = (json['sections'] as List<dynamic>? ?? [])
            .map((section) {
              final map = section as Json;
              return EditionSection(
                _s(map['topic']),
                (map['articles'] as List<dynamic>? ?? [])
                    .map((a) => Article.fromJson(a as Json))
                    .toList(),
              );
            })
            .toList(),
        unread = _i(json['unread']),
        total = _i(json['total']),
        sources = _i(json['sources']);

  final String date;
  final Article? lead;
  final List<EditionSection> sections;
  final int unread;
  final int total;
  final int sources;

  bool get isEmpty => lead == null && sections.isEmpty;
}

class TopicInfo {
  TopicInfo.fromJson(Json json)
      : topic = _s(json['topic']),
        articles = _i(json['articles']),
        followed = _b(json['followed']);

  final String topic;
  final int articles;
  final bool followed;
}

class Payment {
  Payment.fromJson(Json json)
      : id = _s(json['id']),
        provider = _s(json['provider']),
        plan = _s(json['plan']),
        amountCents = _i(json['amountCents']),
        paidCents = _i(json['paidCents']),
        remainingCents = _i(json['remainingCents']),
        installments = _i(json['installments']),
        status = _s(json['status']),
        checkoutUrl = _s(json['checkoutUrl']),
        pixPayload = _s(json['pixPayload']),
        createdAt = _s(json['createdAt']);

  final String id;
  final String provider;
  final String plan;
  final int amountCents;
  final int paidCents;
  final int remainingCents;
  final int installments;
  final String status;
  final String checkoutUrl;
  final String pixPayload;
  final String createdAt;
}

String money(int cents) {
  final value = (cents / 100).toStringAsFixed(2).replaceAll('.', ',');
  return 'R\$ $value';
}

/// The scope the river shows: the whole edition, one pasta, one topic or
/// one source.
class Scope {
  const Scope.edition()
      : type = 'edition',
        id = '',
        label = '';
  const Scope.folder(this.id, this.label)
      : type = 'folder';
  const Scope.topic(this.label)
      : type = 'topic',
        id = '';
  const Scope.source(this.id, this.label)
      : type = 'source';

  final String type;
  final String id;
  final String label;

  bool get isEdition => type == 'edition';
}

/// Numbers of the reading report shown in the account.
class ReadingStats {
  ReadingStats.fromJson(Json json)
      : articles = _i(json['articles']),
        read = _i(json['read']),
        unread = _i(json['unread']),
        favorites = _i(json['favorites']),
        offline = _i(json['offline']),
        sources = _i(json['sources']),
        folders = _i(json['folders']),
        last7 = (json['last7'] as List<dynamic>? ?? [])
            .map((d) => DayStat.fromJson(d as Json))
            .toList(),
        topics = (json['topics'] as List<dynamic>? ?? [])
            .map((t) => TopicStat.fromJson(t as Json))
            .toList();

  final int articles;
  final int read;
  final int unread;
  final int favorites;
  final int offline;
  final int sources;
  final int folders;
  final List<DayStat> last7;
  final List<TopicStat> topics;
}

class DayStat {
  DayStat.fromJson(Json json)
      : date = _s(json['date']),
        collected = _i(json['collected']),
        read = _i(json['read']);

  final String date;
  final int collected;
  final int read;
}

class TopicStat {
  TopicStat.fromJson(Json json)
      : topic = _s(json['topic']),
        total = _i(json['total']),
        read = _i(json['read']);

  final String topic;
  final int total;
  final int read;
}
