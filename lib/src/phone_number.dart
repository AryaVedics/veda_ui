// Finding the number to call in what a person wrote about someone: "Dr. Rao,
// 0211 555 0199, Mon 8-18". Used by the apps that keep a pharmacy, a dentist, a
// vet or a person to call.

const _to = r'\s*(?:-|–|—|to|bis)\s*';

/// What often stands beside a number and is none: opening hours, "24/7", a
/// time, "2nd". Each becomes a break, so it is never read as part of it.
final _beside = [
  RegExp(r'(?<![\d/])24\s*/\s*7(?![\d/])'),
  RegExp('(?<![\\d.])\\d{1,2}[.:]\\d{2}$_to\\d{1,2}[.:]\\d{2}(?![\\d.])'),
  RegExp(r'(?<!\d)\d{1,2}:\d{2}(?!\d)'),
  // a date: "since 24.12.2026", "2026-12-24"
  RegExp(r'(?<![\d./-])\d{1,2}([./-])\d{1,2}\1(?:19|20)\d{2}(?![./-]?\d)'),
  RegExp(r'(?<![\d./-])(?:19|20)\d{2}([./-])\d{1,2}\1\d{1,2}(?![./-]?\d)'),
  RegExp(
    '(?<!\\d)(?:\\d{1,2}$_to)?\\d{1,2}\\s?(?:am|pm|a\\.m|p\\.m|uhr|h)\\b',
    caseSensitive: false,
  ),
  RegExp(r'(?<!\d)\d{1,3}(?=[A-Za-z])'),
];

final _run = RegExp(r'\+?[\d(][\d \t\u00a0().\-–/]{5,}\d');
final _hoursAfter = RegExp(r'\s(\d{1,2})\s*[-–]\s*(\d{1,2})$');
final _hoursBefore = RegExp(r'^(\d{1,2})\s*[-–]\s*(\d{1,2})\s');

int _digits(String s) => s.replaceAll(RegExp(r'\D'), '').length;
bool _hours(RegExpMatch m) => int.parse(m[1]!) <= 24 && int.parse(m[2]!) <= 24;

/// The first phone number in [text], as a phone dials it; null when there is
/// none.
String? phoneIn(String text) {
  // "+41 (0)44": the nought is not dialled after a country's number
  var t = text.replaceAllMapped(
    RegExp(r'(\+[\d \t]+)\(0\)'),
    (m) => '${m[1]} ',
  );
  for (final b in _beside) {
    t = t.replaceAll(b, ';');
  }
  for (final m in _run.allMatches(t)) {
    var s = m[0]!;
    // "0211 555 0199 8-18"; a short number may really end in two such parts
    if (_hoursAfter.firstMatch(s) case final h?
        when _hours(h) && _digits(s.substring(0, h.start)) >= 9) {
      s = s.substring(0, h.start);
    }
    if (_hoursBefore.firstMatch(s) case final h?
        when _hours(h) && _digits(s.substring(h.end)) >= 7) {
      s = s.substring(h.end);
    }
    // a part that begins with 0 begins a number of its own: "room 12 0211 ..."
    if (!s.startsWith(RegExp(r'[+(]*0|\+'))) {
      for (final g in RegExp(r'(?<!\d)0').allMatches(s)) {
        if (_digits(s.substring(0, g.start)) < 7 &&
            _digits(s.substring(g.start)) >= 9) {
          s = s.substring(g.start);
          break;
        }
      }
    }
    // two numbers written one after the other: the first
    if (_digits(s) > 15) {
      for (final g in RegExp(r'(?<!\d)0').allMatches(s)) {
        if (_digits(s.substring(0, g.start)) >= 7) {
          s = s.substring(0, g.start);
          break;
        }
      }
    }
    if (_digits(s) case final n when n >= 6 && n <= 15) {
      return s.replaceAll(RegExp(r'[^\d+]'), '');
    }
  }
  return null;
}
