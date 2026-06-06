// Conditional export: picks web or io implementation depending on target.
export 'server_url_io.dart' if (dart.library.html) 'server_url_web.dart';
