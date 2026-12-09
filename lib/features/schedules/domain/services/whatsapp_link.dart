/// Helpers for WhatsApp "click to chat" links (https://wa.me/<number>?text=...).
///
/// This opens a chat with the message already typed; the sender still taps
/// "send". Sending without any tap needs the WhatsApp Business API and a
/// server, which is a separate integration.
library;

String _toAscii(String input) {
  final sb = StringBuffer();
  for (final r in input.runes) {
    if (r >= 0x0660 && r <= 0x0669) {
      sb.writeCharCode(0x30 + (r - 0x0660)); // Arabic-Indic digits
    } else if (r >= 0x06F0 && r <= 0x06F9) {
      sb.writeCharCode(0x30 + (r - 0x06F0)); // Persian digits
    } else {
      sb.writeCharCode(r);
    }
  }
  return sb.toString();
}

/// Turns what a person typed ("0100 123 4567", "+20 100…", "٠١٠٠…") into
/// digits-only international format, or null when it cannot be a valid number.
String? normalizeWhatsAppNumber(String raw, {String countryCode = '20'}) {
  final cc = countryCode.replaceAll(RegExp(r'[^0-9]'), '');
  var text = _toAscii(raw).trim();
  if (text.isEmpty) return null;

  final hadPlus = text.startsWith('+');
  var digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) return null;

  if (hadPlus) {
    // already international
  } else if (digits.startsWith('00')) {
    digits = digits.substring(2);
  } else if (digits.startsWith('0')) {
    digits = '$cc${digits.substring(1)}'; // local format: drop the trunk 0
  } else if (cc.isNotEmpty && digits.startsWith(cc) && digits.length >= 11) {
    // already carries the country code without a plus
  } else {
    digits = '$cc$digits';
  }

  if (digits.length < 8 || digits.length > 15) return null;
  return digits;
}

/// The chat link with [text] prefilled.
Uri whatsAppUri(String number, String text) =>
    Uri.parse('https://wa.me/$number?text=${Uri.encodeComponent(text)}');

/// Converts Arabic-Indic / Persian digits to ASCII so numeric fields typed on an
/// Arabic keyboard parse correctly.
String toAsciiDigits(String input) => _toAscii(input);
