/// Languages ECHO ships with.
///
/// Amharic is the reference language: every story is complete in Amharic.
/// Afaan Oromoo and Tigrinya cover every app screen plus chapter 1 of each
/// story. English is the authoring/review language.
enum Lang {
  am('አማርኛ', 'Amharic', 'አማ'),
  om('Afaan Oromoo', 'Oromo', 'AO'),
  ti('ትግርኛ', 'Tigrinya', 'ትግ'),
  en('English', 'English', 'EN');

  const Lang(this.nativeName, this.englishName, this.short);

  /// Name shown in the language switcher, always in its own script.
  final String nativeName;
  final String englishName;

  /// Two-letter badge, in the language's own script (e.g. on the compact
  /// language button).
  final String short;
}

/// Set to false to hide English from the language switcher in a release
/// build (it stays available as the authoring fallback).
const bool kShowEnglishInSwitcher = true;

List<Lang> get switcherLanguages => [
  Lang.am,
  Lang.om,
  Lang.ti,
  if (kShowEnglishInSwitcher) Lang.en,
];

/// A piece of story content in several languages.
///
/// Amharic is required (the full story exists in Amharic). Missing
/// translations fall back to Amharic so a story never shows a blank line.
class Tx {
  const Tx({required this.am, required this.en, this.om, this.ti});

  final String am;
  final String en;
  final String? om;
  final String? ti;

  String of(Lang lang) => switch (lang) {
    Lang.am => am,
    Lang.en => en,
    Lang.om => om ?? am,
    Lang.ti => ti ?? am,
  };

  /// Whether this text exists in [lang] without falling back.
  bool has(Lang lang) => switch (lang) {
    Lang.am || Lang.en => true,
    Lang.om => om != null,
    Lang.ti => ti != null,
  };
}
