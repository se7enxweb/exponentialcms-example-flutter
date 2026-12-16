# exponentialcms-example-flutter

A small Flutter content reader for an [Exponential](https://github.com/se7enxweb/exponential) site. It reads the site
anonymously through the content REST API (`/api/content/v1`) with the generated Dart client
[`exponentialcms_client`](https://pub.dev/packages/exponentialcms_client): the API version and schema hash, the
front page, the content below it, and each item's fields.

It is an example to read and copy, not a product: about 200 lines in `lib/`, one widget test with a stand-in server.

## Run it

```bash
flutter pub get
flutter run                 # Android, iOS, desktop (tested with Flutter 3.44)
flutter run -d chrome       # web: the site must allow the app's origin (rest.ini [CorsSettings])
```

It reads the public demo `https://demo.exponential.earth` by default; change `defaultSite` in `lib/main.dart` to your
own Exponential 6.0.15 site (the content API is on by default there).

## How it is built

- `lib/reader.dart`: the only code that talks to the site. `Reader.load()` calls `getVersion`, `resolvePath('/')` and
  `listChildren`; `Reader.content(id)` reads one item.
- `lib/main.dart`: the screens (front page list, item page, error with retry).
- `test/widget_test.dart`: the app against a stand-in HTTP client (`package:http/testing.dart`), no network.

Anonymous requests read what the site's Anonymous role may read. Never put a personal API key into an app you ship:
it would be readable by everybody who has the app.

## License

MIT OR LGPL-2.1-or-later OR GPL-2.0-or-later, at your choice. See [LICENSING.md](LICENSING.md).
