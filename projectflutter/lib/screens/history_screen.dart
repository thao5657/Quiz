// lib/screens/history_screen.dart
// ============================================================
// TUẦN 5 - TÍCH HỢP: Dùng ExamResultService (SQLite) thay
// vì đọc thẳng từ SharedPreferences.
// ============================================================

import 'package:flutter/material.dart';
import '../data/app_theme.dart';
import '../models/exam_result.dart';
import '../services/exam_result_service.dart'; // ← Tuần 5

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // TUẦN 5: dùng ExamResultService
  final _service = ExamResultService();

  List<ExamResult> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  /// TUẦN 5: Đọc lịch sử từ SQLite qua service
  Future<void> _loadHistory() async {
    final results = await _service.getAllResults();
    setState(() {
      _history = results;
      _loading = false;
    });
  }

  Future<void> _clearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xoá lịch sử?'),
        content:
            const Text('Tất cả lịch sử thi sẽ bị xoá. Bạn có chắc không?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Huỷ')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Xoá'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      // TUẦN 5: xóa qua service
      await _service.clearAllResults();
      setState(() => _history = []);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Lịch sử thi'),
        backgroundColor: const Color(0xFF6A1B9A),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _clearHistory,
              tooltip: 'Xoá lịch sử',
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _history.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history_rounded,
                          size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      Text('Chưa có lịch sử thi',
                          style: TextStyle(
                              fontSize: 16, color: Colors.grey[500])),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _history.length,
                  itemBuilder: (_, i) => _HistoryCard(result: _history[i]),
                ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final ExamResult result;
  const _HistoryCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final passed = result.passed;
    final color = passed ? AppTheme.success : AppTheme.error;
    final m = result.timeTakenSeconds ~/ 60;
    final s = result.timeTakenSeconds % 60;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.1),
            ),
            child: Center(
              child: Icon(passed ? Icons.check_circle : Icons.cancel,
                  color: color, size: 26),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  passed ? 'Đạt' : 'Chưa đạt',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                      fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  '${result.correctAnswers}/${result.totalQuestions} câu đúng  •  ${result.percentage.toStringAsFixed(0)}%',
                  style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                ),
                if (result.topic != null)
                  Text(
                    'Chủ đề: ${result.topic}',
                    style:
                        TextStyle(fontSize: 12, color: Colors.purple[300]),
                  ),
                Text(
                  _formatDate(result.date),
                  style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${result.correctAnswers}đ',
                  style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}',
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
