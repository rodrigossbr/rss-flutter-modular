import 'package:web/web.dart' as web;

/// Opens [url] in a new browser tab using Wasm-compatible `package:web`.
void openExternalUrl(String url) {
  web.window.open(url, '_blank', 'noopener,noreferrer');
}
