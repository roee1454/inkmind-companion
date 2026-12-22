import '../../../theme/display_look.dart';

/// What the display page says about the choices. All of it is asked of a resolved [DisplayLook].

/// The choices in a word or two, for the row in the settings list.
String displaySummary(DisplayLook look) => look.whole?.label ?? 'אישי';

/// The line under the switch at the top of the page. [byDevice]: nobody chose less motion, the device asks for it.
String wholeLookText(DisplayLook look, {required bool byDevice}) {
  final whole = look.whole;
  if (whole == WholeLook.calm && byDevice) return 'המכשיר ביקש פחות תנועה, ולכן הכול עומד במקום.';
  return switch (whole) {
    WholeLook.calm => 'הכול עומד במקום. המראה שבחרתם למטה נשאר.',
    WholeLook.regular => 'הדיו מגיב לנגיעה ולא מטפטף.',
    WholeLook.gentle => 'הדיו נמתח ונרגע, ומטפטף רק בכניסה.',
    WholeLook.lively => 'הדיו נמתח, מטפטף ונשפך.',
    null => 'בחירה אישית: ${_mix(look)}.',
  };
}

String _mix(DisplayLook look) {
  final parts = look.components.label, signIn = look.signIn.label;
  if (look.calm == CalmScope.components) {
    return look.components == look.signIn ? '$parts בכול, פחות תנועה ברכיבים' : 'רכיבים $parts עם פחות תנועה, כניסה $signIn';
  }
  return look.components == look.signIn ? '$parts בכול' : 'רכיבים $parts, כניסה $signIn';
}

(String, String) navLookWords(NavLook look) => switch (look) {
  NavLook.plain => ('רגיל', 'לבן, בלי דיו'),
  NavLook.ink => ('דיו', 'לבן, עם שוליים רטובים'),
};

(String, String) iconLookWords(IconLook look) => switch (look) {
  IconLook.regular => ('רגיל', 'קווים נקיים'),
  IconLook.ink => ('דיו', 'ציורים בכתם של דיו'),
};

(String, String) componentsWords(InkLook look) => (
  look.label,
  switch (look) {
    InkLook.none => 'המראה שהיה לפני הדיו',
    InkLook.regular => 'הדיו מחליק ממקום למקום',
    InkLook.gentle => 'הדיו נמתח ונרגע',
    InkLook.lively => 'הדיו גם מטפטף',
  },
);

(String, String) signInWords(InkLook look) => (
  look.label,
  switch (look) {
    InkLook.none => 'עמוד נקי',
    InkLook.regular => 'הדיו כמעט לא זז',
    InkLook.gentle => 'הדיו נושם ומטפטף',
    InkLook.lively => 'הדיו נשפך ונאסף לתפריט',
  },
);

/// The line under the sign-in looks.
String signInFooter(DisplayLook look) => look.signInCalm
    ? '״פחות תנועה״ פועל, ולכן המסכים מופיעים בלי תזוזה.'
    : 'חל גם על סרטון הפתיחה ועל מסך הטעינה.';
