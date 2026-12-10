import 'dart:typed_data';

import 'save_file_io.dart' if (dart.library.js_interop) 'save_file_web.dart'
    as impl;

/// Saves [bytes] as a file the user can find. On the web the browser downloads
/// it; on desktop it goes to the Downloads folder. Returns where it went (a
/// path on desktop, the file name on the web).
Future<String> saveFile(String name, Uint8List bytes, String mimeType) =>
    impl.saveFile(name, bytes, mimeType);
