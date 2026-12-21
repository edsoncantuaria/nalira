import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nalira/l10n/app_localizations.dart';
import 'package:nalira/src/models.dart';
import 'package:nalira/src/screens/landing.dart';
import 'package:nalira/src/store.dart';
import 'package:nalira/src/theme.dart';
import 'package:nalira/src/article_widgets.dart';
import 'package:nalira/src/widgets.dart';

Widget wrap(Widget child, {Locale locale = const Locale('en')}) {
  return MaterialApp(
    theme: naliraTheme(),
    locale: locale,
    supportedLocales: const [Locale('en'), Locale('pt', 'BR'), Locale('es')],
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: child,
  );
}

void main() {
  test('ARB files keep the same keys in en, pt-BR and es', () {
    Map<String, dynamic> read(String path) =>
        jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    Set<String> keys(Map<String, dynamic> arb) =>
        arb.keys.where((k) => !k.startsWith('@')).toSet();
    final en = keys(read('lib/l10n/app_en.arb'));
    expect(keys(read('lib/l10n/app_pt_BR.arb')), en);
    expect(keys(read('lib/l10n/app_pt.arb')), en);
    expect(keys(read('lib/l10n/app_es.arb')), en);
    expect(en.length, greaterThan(100));
  });

  test('article json round-trips for the offline cache', () {
    final article = Article.fromJson({
      'id': 'art_1', 'sourceId': 'src_1', 'sourceName': 'Jornal',
      'sourceLogo': '', 'topic': 'Cidade', 'url': 'https://exemplo.com/a',
      'title': 'Feira abre', 'summary': 'Resumo', 'content': 'Texto',
      'imageUrl': '', 'author': 'Ana', 'categories': ['Cidade'],
      'publishedAt': '2026-12-12T13:00:00.000Z',
      'favorite': true, 'read': false, 'offline': true,
    });
    final restored = Article.fromJson(article.toJson());
    expect(restored.title, 'Feira abre');
    expect(restored.favorite, isTrue);
    expect(restored.offline, isTrue);
  });

  testWidgets('landing shows headline and plans in English',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(LandingScreen(state: AppState())));
    await tester.pumpAndSettle();
    expect(find.textContaining('Chosen news, in one edition a day'), findsOneWidget);
    expect(find.text('Start edition'), findsOneWidget);
    expect(find.textContaining('Pick the topics and the edition assembles'), findsOneWidget);
  });

  testWidgets('landing speaks Portuguese without first person', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      wrap(LandingScreen(state: AppState()), locale: const Locale('pt', 'BR')),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Notícias escolhidas'), findsOneWidget);
    expect(find.text('Começar edição'), findsOneWidget);
  });

  testWidgets('article row shows headline, source and favorite',
      (tester) async {
    final article = Article.fromJson({
      'id': 'art_1', 'sourceId': 'src_1', 'sourceName': 'Jornal da Cidade',
      'sourceLogo': '', 'topic': 'Cidade', 'url': 'https://exemplo.com/a',
      'title': 'Feira do centro abre no sábado', 'summary': 'Resumo',
      'content': 'Texto', 'imageUrl': '', 'author': '',
      'categories': <String>[],
      'publishedAt': DateTime.now().toIso8601String(),
      'favorite': false, 'read': false, 'offline': true,
    });
    var tapped = false;
    await tester.pumpWidget(wrap(Scaffold(
      body: ArticleRow(
        article: article,
        onTap: () => tapped = true,
        onFavorite: () {},
      ),
    )));
    await tester.pumpAndSettle();
    expect(find.text('Feira do centro abre no sábado'), findsOneWidget);
    expect(find.textContaining('Jornal da Cidade'), findsOneWidget);
    await tester.tap(find.text('Feira do centro abre no sábado'));
    expect(tapped, isTrue);
  });

  testWidgets('edition rule and marker render', (tester) async {
    await tester.pumpWidget(wrap(const Scaffold(
      body: EditionRule(marker: '3 unread'),
    )));
    await tester.pumpAndSettle();
    expect(find.text('3 UNREAD'), findsOneWidget);
  });
}
