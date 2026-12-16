import 'dart:convert';

import 'package:exponentialcms_example_flutter/main.dart';
import 'package:exponentialcms_example_flutter/reader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, Object?> content(int id, String name, int locationId) => {
      'id': id,
      'remoteId': 'r$id',
      'classIdentifier': 'folder',
      'className': 'Folder',
      'name': name,
      'language': 'eng-GB',
      'languages': ['eng-GB'],
      'mainLanguage': 'eng-GB',
      'published': '2026-12-01T10:00:00+00:00',
      'modified': '2026-12-02T10:00:00+00:00',
      'ownerId': 14,
      'sectionId': 1,
      'mainLocationId': locationId,
      'url': '/${name.toLowerCase()}',
      'location': {
        'id': locationId,
        'remoteId': 'l$locationId',
        'contentId': id,
        'parentId': 1,
        'pathString': '/1/$locationId/',
        'depth': 1,
        'priority': 0,
        'hidden': false,
        'invisible': false,
        'urlAlias': '/${name.toLowerCase()}',
        'href': '/locations/$locationId',
        'childrenHref': '/locations/$locationId/children',
      },
      'href': '/content/$id',
      'fields': {'title': '$name title'},
    };

void main() {
  final site = MockClient((request) async {
    final path = request.url.path;
    Object? body;
    if (path.endsWith('/version')) {
      body = {
        'api': 1,
        'apiVersions': [1],
        'kernel': '6.0.15',
        'siteaccess': 'site',
        'classes': 2,
        'schemaHash': 'abc123def456',
        'openapi': {
          'version': '3.1.0',
          'url': 'https://example.com/api/openapi.json',
          'hash': 'abc123def456'
        },
        'graphql': {
          'enabled': true,
          'url': 'https://example.com/api/graphql',
          'sdlUrl': 'https://example.com/api/graphql/schema.graphql',
          'schemaHash': 'x'
        },
      };
    } else if (path.endsWith('/resolve')) {
      body = content(1, 'Home', 2);
    } else if (path.endsWith('/locations/2/children')) {
      body = {
        'items': [content(10, 'News', 11), content(20, 'About', 21)],
        'total': 2,
        'limit': 20,
        'offset': 0,
        'nextCursor': '',
        'links': {'self': '/locations/2/children', 'next': '', 'prev': ''},
      };
    } else if (path.endsWith('/content/10')) {
      body = content(10, 'News', 11);
    }
    if (body == null) return http.Response('{"status":404}', 404);
    return http.Response(jsonEncode(body), 200,
        headers: {'content-type': 'application/json'});
  });

  test("Reader.load reads the version, the root and its children", () async {
    final snapshot =
        await Reader("https://example.com", httpClient: site).load();
    expect(snapshot.root.name, "Home");
    expect(snapshot.children.map((c) => c.name), ["News", "About"]);
  });

  testWidgets(
      'shows the front page and the content below it, and opens an item',
      (tester) async {
    await tester.pumpWidget(
        ReaderApp(reader: Reader('https://example.com', httpClient: site)));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('News'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);

    await tester.tap(find.text('News'));
    await tester.pumpAndSettle();
    expect(find.text('title: News title'), findsOneWidget);
  });
}
