class Question {
  final int id;
  final String text;
  final List<String> options;
  final int correctIndex;
  final String? explanation;
  final bool isCritical;
  final String topic;
  final String? imagePath;

  const Question({
    required this.id,
    required this.text,
    required this.options,
    required this.correctIndex,
    this.explanation,
    this.isCritical = false,
    required this.topic,
    this.imagePath,
  });
}
