import 'dart:async';
import 'package:flutter/material.dart';
import '../data/app_theme.dart';
import '../data/questions.dart';
import '../models/question.dart';
import '../models/exam_result.dart';
import '../database/database_helper.dart';
import 'result_screen.dart';

class ExamScreen extends StatefulWidget {
  final bool isExamMode;
  const ExamScreen({super.key, this.isExamMode = true});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  List<Question> _questions = [];
  late List<int?> _answers;
  int _currentIndex = 0;
  int _secondsLeft = AppConstants.examTimeLimitMinutes * 60;
  Timer? _timer;
  bool _submitted = false;
  bool _loading = true;
  final DateTime _startTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    // Ưu tiên đọc từ SQLite, fallback về QuestionBank nếu DB rỗng
    final dbList = await DatabaseHelper.instance.getAllQuestions();
    List<Question> questions;

    if (dbList.isNotEmpty) {
      questions = dbList.map((q) => _toQuestion(q)).toList();
    } else {
      questions = QuestionBank.allQuestions;
    }

    // Lấy ngẫu nhiên 25 câu (ưu tiên có câu điểm liệt)
    questions.shuffle();
    final critical = questions.where((q) => q.isCritical).toList();
    final normal = questions.where((q) => !q.isCritical).toList();
    final examQuestions = <Question>[];
    if (critical.isNotEmpty) examQuestions.add(critical.first);
    for (final q in normal) {
      if (examQuestions.length >= AppConstants.examQuestionCount) break;
      examQuestions.add(q);
    }
    // Nếu chưa đủ 25, thêm câu điểm liệt còn lại
    for (int i = 1; i < critical.length; i++) {
      if (examQuestions.length >= AppConstants.examQuestionCount) break;
      examQuestions.add(critical[i]);
    }
    examQuestions.shuffle();

    setState(() {
      _questions = examQuestions;
      _answers = List.filled(_questions.length, null);
      _loading = false;
    });

    if (widget.isExamMode) _startTimer();
  }

  Question _toQuestion(QuestionDB q) => Question(
        id: q.id ?? 0,
        text: q.text,
        options: q.options,
        correctIndex: q.correctIndex,
        explanation: q.explanation,
        isCritical: q.isCritical,
        topic: q.topic,
        imagePath: q.imagePath,
      );

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 0) {
        t.cancel();
        _submitExam();
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _selectAnswer(int index) {
    if (_submitted) return;
    setState(() => _answers[_currentIndex] = index);
  }

  void _submitExam() {
    _timer?.cancel();
    if (_submitted) return;
    _submitted = true;

    int correct = 0;
    bool failedCritical = false;
    final results = <QuestionResult>[];

    for (int i = 0; i < _questions.length; i++) {
      final isCorrect = _answers[i] == _questions[i].correctIndex;
      if (isCorrect) correct++;
      if (_questions[i].isCritical && !isCorrect) failedCritical = true;
      results.add(QuestionResult(
        question: _questions[i],
        selectedIndex: _answers[i],
        isCorrect: isCorrect,
      ));
    }

    final passed = correct >= AppConstants.passingScore && !failedCritical;
    final timeTaken = AppConstants.examTimeLimitMinutes * 60 - _secondsLeft;

    final result = ExamResult(
      date: _startTime,
      totalQuestions: _questions.length,
      correctAnswers: correct,
      timeTakenSeconds: timeTaken,
      passed: passed,
      failedCritical: failedCritical,
      questionResults: results,
      mode: 'exam',
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
    );
  }

  void _confirmSubmit() {
    final answered = _answers.where((a) => a != null).length;
    final unanswered = _questions.length - answered;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Nộp bài?'),
        content: Text(unanswered > 0
            ? 'Còn $unanswered câu chưa trả lời. Bạn có chắc muốn nộp bài không?'
            : 'Bạn đã trả lời tất cả $answered câu. Nộp bài?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tiếp tục làm')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _submitExam();
            },
            child: const Text('Nộp bài'),
          ),
        ],
      ),
    );
  }

  String get _timeString {
    final m = _secondsLeft ~/ 60;
    final s = _secondsLeft % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  Color get _timerColor {
    if (_secondsLeft > 300) return Colors.white;
    if (_secondsLeft > 60) return Colors.yellow;
    return Colors.red[200]!;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppTheme.surface,
        appBar: AppBar(title: const Text('Thi thử GPLX A1')),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppTheme.primary),
              SizedBox(height: 16),
              Text('Đang tải câu hỏi...'),
            ],
          ),
        ),
      );
    }

    final question = _questions[_currentIndex];
    final answered = _answers.where((a) => a != null).length;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Thi thử GPLX A1'),
        actions: [
          if (widget.isExamMode)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Row(
                children: [
                  Icon(Icons.timer_outlined, color: _timerColor, size: 18),
                  const SizedBox(width: 4),
                  Text(_timeString,
                      style: TextStyle(
                          color: _timerColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                ],
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          Container(
            color: AppTheme.primary,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value:
                        _questions.isEmpty ? 0 : answered / _questions.length,
                    backgroundColor: Colors.white30,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 10),
                Text('$answered/${_questions.length}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          // Question navigation dots
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: _questions.length,
              itemBuilder: (_, i) {
                Color color;
                if (i == _currentIndex) {
                  color = AppTheme.primary;
                } else if (_answers[i] != null) {
                  color = AppTheme.success.withOpacity(0.7);
                } else {
                  color = Colors.grey[300]!;
                }
                return GestureDetector(
                  onTap: () => setState(() => _currentIndex = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(right: 6),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text('${i + 1}',
                          style: TextStyle(
                              color: i == _currentIndex || _answers[i] != null
                                  ? Colors.white
                                  : Colors.grey[600],
                              fontSize: 11,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                );
              },
            ),
          ),
          // Question content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (question.isCritical)
                    Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border:
                            Border.all(color: AppTheme.error.withOpacity(0.3)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: AppTheme.error, size: 14),
                          SizedBox(width: 4),
                          Text('Câu điểm liệt',
                              style: TextStyle(
                                  color: AppTheme.error,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Câu ${_currentIndex + 1}: ${question.text}',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...List.generate(question.options.length, (i) {
                    final isSelected = _answers[_currentIndex] == i;
                    return GestureDetector(
                      onTap: () => _selectAnswer(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primary.withOpacity(0.08)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primary
                                : Colors.grey[200]!,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected
                                    ? AppTheme.primary
                                    : Colors.grey[100],
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.primary
                                      : Colors.grey[300]!,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  String.fromCharCode(65 + i),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey[600],
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                question.options[i],
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isSelected
                                      ? AppTheme.primaryDark
                                      : Colors.black87,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          // Navigation buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, -2))
              ],
            ),
            child: Row(
              children: [
                if (_currentIndex > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => setState(() => _currentIndex--),
                      child: const Text('← Trước'),
                    ),
                  ),
                if (_currentIndex > 0) const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _currentIndex < _questions.length - 1
                      ? ElevatedButton(
                          onPressed: () => setState(() => _currentIndex++),
                          child: const Text('Tiếp theo →'),
                        )
                      : ElevatedButton(
                          onPressed: _confirmSubmit,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.success),
                          child: const Text('Nộp bài'),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
