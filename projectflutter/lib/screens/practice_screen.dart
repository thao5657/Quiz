import 'package:flutter/material.dart';
import '../data/app_theme.dart';
import '../data/questions.dart';
import '../models/question.dart';
import '../database/database_helper.dart';

class PracticeScreen extends StatefulWidget {
  final String topic;
  const PracticeScreen({super.key, required this.topic});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  List<Question> _questions = [];
  int _currentIndex = 0;
  int? _selectedAnswer;
  bool _answered = false;
  int _correctCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    // Ưu tiên đọc từ SQLite, fallback về QuestionBank nếu DB rỗng
    final dbList =
        await DatabaseHelper.instance.getQuestionsByTopic(widget.topic);
    List<Question> questions;

    if (dbList.isNotEmpty) {
      questions = dbList.map((q) => _toQuestion(q)).toList();
    } else {
      questions = QuestionBank.getByTopic(widget.topic);
    }

    questions.shuffle();
    setState(() {
      _questions = questions;
      _loading = false;
    });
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

  void _selectAnswer(int index) {
    if (_answered) return;
    setState(() {
      _selectedAnswer = index;
      _answered = true;
      if (index == _questions[_currentIndex].correctIndex) {
        _correctCount++;
      }
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _answered = false;
      });
    } else {
      _showSummary();
    }
  }

  void _showSummary() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Kết quả luyện tập',
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$_correctCount / ${_questions.length}',
              style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Trả lời đúng ${(_correctCount / _questions.length * 100).toStringAsFixed(0)}%',
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Về chủ đề'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _currentIndex = 0;
                _selectedAnswer = null;
                _answered = false;
                _correctCount = 0;
                _questions.shuffle();
              });
            },
            child: const Text('Làm lại'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        backgroundColor: AppTheme.surface,
        appBar: AppBar(
          title: Text(widget.topic, style: const TextStyle(fontSize: 15)),
          backgroundColor: AppTheme.accent,
        ),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: AppTheme.accent),
              SizedBox(height: 16),
              Text('Đang tải câu hỏi...'),
            ],
          ),
        ),
      );
    }

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(widget.topic),
          backgroundColor: AppTheme.accent,
        ),
        body: const Center(child: Text('Không có câu hỏi cho chủ đề này')),
      );
    }

    final question = _questions[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text(widget.topic, style: const TextStyle(fontSize: 15)),
        backgroundColor: AppTheme.accent,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                '${_currentIndex + 1}/${_questions.length}',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accent),
            minHeight: 4,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (question.isCritical)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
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
                  const SizedBox(height: 16),
                  ...List.generate(question.options.length, (i) {
                    final isCorrect = i == question.correctIndex;
                    final isSelected = i == _selectedAnswer;
                    return GestureDetector(
                      onTap: () => _selectAnswer(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _answered
                              ? (isCorrect
                                  ? AppTheme.success.withOpacity(0.1)
                                  : isSelected
                                      ? AppTheme.error.withOpacity(0.1)
                                      : Colors.white)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _answered
                                ? (isCorrect
                                    ? AppTheme.success
                                    : isSelected
                                        ? AppTheme.error
                                        : Colors.grey[200]!)
                                : Colors.grey[200]!,
                            width:
                                _answered && (isCorrect || isSelected) ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _answered
                                    ? (isCorrect
                                        ? AppTheme.success
                                        : isSelected
                                            ? AppTheme.error
                                            : Colors.grey[100])
                                    : Colors.grey[100],
                              ),
                              child: Center(
                                child: _answered && (isCorrect || isSelected)
                                    ? Icon(
                                        isCorrect ? Icons.check : Icons.close,
                                        size: 16,
                                        color: Colors.white)
                                    : Text(
                                        String.fromCharCode(65 + i),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey[700],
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
                                  color: _answered && isCorrect
                                      ? AppTheme.success
                                      : _answered && isSelected
                                          ? AppTheme.error
                                          : Colors.black87,
                                  fontWeight:
                                      _answered && (isCorrect || isSelected)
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
                  if (_answered && question.explanation != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppTheme.primary.withOpacity(0.2)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.lightbulb_outline,
                              color: AppTheme.primary, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              question.explanation!,
                              style: const TextStyle(
                                  fontSize: 13, color: AppTheme.primaryDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          if (_answered)
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _nextQuestion,
                  child: Text(_currentIndex < _questions.length - 1
                      ? 'Câu tiếp theo'
                      : 'Xem kết quả'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
