/// One question of a health form with the customer's answer; `alert` marks an answer staff should look at.
class HealthAnswer {
  const HealthAnswer({required this.question, required this.answer, required this.alert});

  final String question;
  final String answer;
  final bool alert;
}
