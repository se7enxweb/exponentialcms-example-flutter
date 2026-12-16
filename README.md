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

## Other clients

The same contract, generated for other platforms. The contract itself is described in the
[headless guides](https://github.com/se7enxweb/exponential/tree/main/doc/eng-us/headless) and on
[eZpedia](https://ezpedia.exponential.earth/en/exp/headless).

- TypeScript: [@exponentialcms/client-typescript](https://www.npmjs.com/package/@exponentialcms/client-typescript) on npm
- Dart and Flutter: [exponentialcms_client](https://pub.dev/packages/exponentialcms_client) on pub.dev
- PHP: [se7enxweb/exponentialcms-client-php](https://packagist.org/packages/se7enxweb/exponentialcms-client-php) on Packagist
- Python: [exponentialcms-client](https://pypi.org/project/exponentialcms-client/) on PyPI
- Ruby: [exponentialcms-client](https://rubygems.org/gems/exponentialcms-client) on RubyGems
- Rust: [exponentialcms-client](https://crates.io/crates/exponentialcms-client) on crates.io
- Go: [exponentialcms-client-go](https://pkg.go.dev/github.com/se7enxweb/exponentialcms-client-go)
- .NET (C#): [ExponentialCMS.Client](https://www.nuget.org/packages/ExponentialCMS.Client) on NuGet
- PowerShell: [ExponentialCMS](https://www.powershellgallery.com/packages/ExponentialCMS) on the PowerShell Gallery, built on the .NET client
- Kotlin and Java (Android, JVM): [earth.exponential:exponentialcms-client](https://central.sonatype.com/artifact/earth.exponential/exponentialcms-client) on Maven Central
- Swift and Objective-C: [exponentialcms-client-swift](https://swiftpackageindex.com/se7enxweb/exponentialcms-client-swift) for Swift Package Manager
- C++/Qt (KDE): [exponentialcms-client-qt](https://github.com/se7enxweb/exponentialcms-client-qt)
- Vala/GObject (GNOME): [exponentialcms-client-vala](https://github.com/se7enxweb/exponentialcms-client-vala)
- C++/WinRT (Windows 10 and 11): [exponentialcms-client-cppwinrt](https://github.com/se7enxweb/exponentialcms-client-cppwinrt)
- C for Windows (WinHTTP; Windows 2000 to 11): [exponentialcms-client-win32](https://github.com/se7enxweb/exponentialcms-client-win32)
- C for 32-bit DOS (DJGPP, Watt-32): [exponentialcms-client-dos](https://github.com/se7enxweb/exponentialcms-client-dos)
- Haiku: [exponentialcms-client-haiku](https://github.com/se7enxweb/exponentialcms-client-haiku), native C++ on the Network Kit
- Amiga: [exponentialcms-client-amiga](https://github.com/se7enxweb/exponentialcms-client-amiga), AmigaOS 3.x, 4.x and MorphOS

## License

MIT OR LGPL-2.1-or-later OR GPL-2.0-or-later, at your choice. See [LICENSING.md](LICENSING.md).
