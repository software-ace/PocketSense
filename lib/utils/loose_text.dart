/// [text] as matching compares it: any letter case, without Arabic
/// diacritics or tatweel, and with the Arabic letter forms people type
/// interchangeably as one (أ إ آ ٱ → ا, ة → ه, ى → ي), so "ارز" finds
/// "أرز". One letter for one letter, except the dropped marks.
String looseText(String text) => text
    .trim()
    .toLowerCase()
    .replaceAll(RegExp('[ً-ٰٟـ]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي');
