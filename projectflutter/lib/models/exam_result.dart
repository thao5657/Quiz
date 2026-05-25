import 'question.dart';

class ExamResult {
  final DateTime date;
  final int totalQuestions;
  final int correctAnswers;
  final int timeTakenSeconds;
  final bool passed;
  final bool failedCritical;
  final List<QuestionResult> questionResults;
  final String mode; // 'exam' or 'practice'
  final String? topic;

  ExamResult({
    required this.date,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.timeTakenSeconds,
    required this.passed,
    required this.failedCritical,
    required this.questionResults,
    required this.mode,
    this.topic,
  });

  double get percentage => (correctAnswers / totalQuestions) * 100;

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'totalQuestions': totalQuestions,
        'correctAnswers': correctAnswers,
        'timeTakenSeconds': timeTakenSeconds,
        'passed': passed,
        'failedCritical': failedCritical,
        'mode': mode,
        'topic': topic,
      };

  factory ExamResult.fromJson(Map<String, dynamic> json) => ExamResult(
        date: DateTime.parse(json['date']),
        totalQuestions: json['totalQuestions'],
        correctAnswers: json['correctAnswers'],
        timeTakenSeconds: json['timeTakenSeconds'],
        passed: json['passed'],
        failedCritical: json['failedCritical'],
        questionResults: [],
        mode: json['mode'] ?? 'exam',
        topic: json['topic'],
      );
}

class QuestionResult {
  final Question question;
  final int? selectedIndex;
  final bool isCorrect;

  QuestionResult({
    required this.question,
    required this.selectedIndex,
    required this.isCorrect,
  });
}
