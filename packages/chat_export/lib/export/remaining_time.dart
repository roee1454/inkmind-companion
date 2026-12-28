/// How long the copy still takes, from how far it came in the time it had. Null while that says too little.
Duration? remainingTime({required double percent, required Duration elapsed}) {
  if (percent < 3 || percent >= 100 || elapsed < const Duration(seconds: 30)) return null;
  return elapsed * ((100 - percent) / percent);
}

/// In words, and no finer than the estimate is.
String remainingWords(Duration left) {
  final minutes = (left.inSeconds / 60).ceil();
  return switch (minutes) {
    <= 1 => 'עוד פחות מדקה',
    2 => 'עוד כשתי דקות',
    <= 10 => 'עוד כ־$minutes דקות',
    <= 50 => 'עוד כ־${(minutes / 5).round() * 5} דקות',
    <= 75 => 'עוד כשעה',
    <= 105 => 'עוד כשעה וחצי',
    <= 150 => 'עוד כשעתיים',
    _ => 'עוד כ־${(minutes / 60).round()} שעות',
  };
}
