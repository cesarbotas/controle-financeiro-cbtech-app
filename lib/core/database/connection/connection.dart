// Conditional export: uses [connection_native] on mobile/desktop and
// [connection_web] when compiling for the web.
export 'connection_stub.dart'
    if (dart.library.io) 'connection_native.dart'
    if (dart.library.js_interop) 'connection_web.dart';
