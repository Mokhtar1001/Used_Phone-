import 'dart:js_interop';

@JS('gtag')
external void _gtag(String command, String name, [JSObject? params]);

class Analytics {
  static void pageView(String screen) =>
    _gtag('event', 'page_view', {
      'page_title': screen,
      'page_path': '/$screen',
    }.jsify() as JSObject);

  static void event(String name, [Map<String, Object>? params]) =>
      _gtag('event', name, params?.jsify() as JSObject?);
}