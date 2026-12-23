import 'package:exponentialcms_client/api.dart';
import 'package:http/http.dart' as http;

/// What the reader shows of a site: the API version answer and the content below the site's root.
class SiteSnapshot {
  SiteSnapshot(
      {required this.version, required this.root, required this.children});

  final Version version;
  final Content root;
  final List<Content> children;
}

/// Reads an Exponential site through its content REST API, anonymously.
class Reader {
  /// [site] is the address of the site (https://www.example.com); [httpClient] replaces the HTTP client in tests.
  Reader(String site, {http.Client? httpClient})
      : _api = ApiClient(
            basePath: '${site.replaceAll(RegExp(r'/+$'), '')}/api/content/v1') {
    if (httpClient != null) _api.client = httpClient;
  }

  final ApiClient _api;

  /// The version, the content at "/" and up to [limit] items below it.
  Future<SiteSnapshot> load({int limit = 20}) async {
    final version = await ContractApi(_api).getVersion();
    final root = await ContentApi(_api).resolvePath(urlAlias: '/');
    final location = root?.location;
    if (version == null || root == null || location == null) {
      throw StateError('The site answered without a version or a root.');
    }
    final locationId = location.id;
    final page = await ContentApi(_api).listChildren(locationId, limit: limit);
    return SiteSnapshot(
        version: version, root: root, children: page?.items ?? const []);
  }

  /// One content item by its id, with its fields.
  Future<Content?> content(int id) => ContentApi(_api).getContent(id);
}
