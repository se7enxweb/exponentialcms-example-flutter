import 'package:exponentialcms_client/api.dart';
import 'package:flutter/material.dart';

import 'reader.dart';

/// The public demo installation; any Exponential 6.0.15 site with the content API on works.
const defaultSite = 'https://demo.exponential.earth';

void main() => runApp(const ReaderApp());

/// A content reader for an Exponential site.
class ReaderApp extends StatelessWidget {
  const ReaderApp({super.key, this.reader});

  /// The reader to use; null: one for [defaultSite].
  final Reader? reader;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exponential reader',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: HomePage(reader: reader ?? Reader(defaultSite)),
    );
  }
}

/// The front page of the site and the content below it.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.reader});

  final Reader reader;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<SiteSnapshot> _snapshot = widget.reader.load();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exponential reader')),
      body: FutureBuilder<SiteSnapshot>(
        future: _snapshot,
        builder: (context, state) {
          if (state.hasError) {
            return _Message(
              text: 'The site could not be read: ${state.error}',
              onRetry: () => setState(() => _snapshot = widget.reader.load()),
            );
          }
          final site = state.data;
          if (site == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: () async {
              final next = widget.reader.load();
              setState(() => _snapshot = next);
              await next;
            },
            child: ListView(
              children: [
                ListTile(
                  title: Text(site.root.name,
                      style: Theme.of(context).textTheme.titleLarge),
                  subtitle: Text(
                      'Kernel ${site.version.kernel}, schema ${site.version.schemaHash}'),
                ),
                const Divider(),
                for (final item in site.children)
                  ListTile(
                    title: Text(item.name),
                    subtitle: Text(item.className),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) =>
                          ContentPage(reader: widget.reader, item: item),
                    )),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// One content item with its fields.
class ContentPage extends StatelessWidget {
  const ContentPage({super.key, required this.reader, required this.item});

  final Reader reader;
  final Content item;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(item.name)),
      body: FutureBuilder<Content?>(
        future: reader.content(item.id),
        builder: (context, state) {
          if (state.hasError) {
            return _Message(
                text: 'The content could not be read: ${state.error}');
          }
          final content = state.data;
          if (content == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(content.className,
                  style: Theme.of(context).textTheme.labelLarge),
              if (content.published != null)
                Text('Published ${content.published!.toLocal()}'),
              const SizedBox(height: 12),
              for (final field in _fields(content).entries)
                if (field.value is String && (field.value as String).isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('${field.key}: ${field.value}'),
                  ),
            ],
          );
        },
      ),
    );
  }
}

/// The fields of [content] by identifier; the contract types them as a
/// free-form object, and a JSON object arrives here as a map.
Map<String, Object?> _fields(Content content) {
  final fields = content.fields;
  return fields is Map ? fields.cast<String, Object?>() : const {};
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(text, textAlign: TextAlign.center),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Try again')),
        ]),
      ),
    );
  }
}
