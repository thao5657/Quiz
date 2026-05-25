// lib/services/exam_result_service.dart
// ============================================================
// TUẦN 4 - BACKEND: Service Layer cho kết quả thi
// Lưu kết quả thi vào SQLite thay vì SharedPreferences
// để nhất quán với toàn bộ hệ thống lưu trữ.
// ============================================================

import '../database/database_helper.dart';
import '../models/exam_result.dart';

class ExamResultService {
  final DatabaseHelper _db;

  ExamResultService({DatabaseHelper? db})
      : _db = db ?? DatabaseHelper.instance;

  // ──────────────────────────────────────────────
  // CREATE
  // ──────────────────────────────────────────────

  /// Lưu kết quả thi vào SQLite. Trả về id mới được tạo.
  Future<int> saveResult(ExamResult result) async {
    return await _db.insertExamResult(result);
  }

  // ──────────────────────────────────────────────
  // READ
  // ──────────────────────────────────────────────

  /// Lấy toàn bộ lịch sử thi, mới nhất trước.
  Future<List<ExamResult>> getAllResults() async {
    return await _db.getAllExamResults();
  }

  /// Lấy kết quả thi theo mode ('exam' hoặc 'practice').
  Future<List<ExamResult>> getResultsByMode(String mode) async {
    final all = await _db.getAllExamResults();
    return all.where((r) => r.mode == mode).toList();
  }

  /// Lấy kết quả thi theo chủ đề.
  Future<List<ExamResult>> getResultsByTopic(String topic) async {
    final all = await _db.getAllExamResults();
    return all.where((r) => r.topic == topic).toList();
  }

  /// Thống kê tổng quan.
  Future<ExamStats> getStats() async {
    final all = await _db.getAllExamResults();
    if (all.isEmpty) return ExamStats.empty();

    final examOnly = all.where((r) => r.mode == 'exam').toList();
    final passed = examOnly.where((r) => r.passed).length;
    final totalExam = examOnly.length;
    final avgScore = all.isEmpty
        ? 0.0
        : all.fold(0.0, (sum, r) => sum + r.percentage) / all.length;

    return ExamStats(
      totalAttempts: all.length,
      examAttempts: totalExam,
      passedExams: passed,
      failedExams: totalExam - passed,
      passRate: totalExam == 0 ? 0.0 : (passed / totalExam) * 100,
      averageScore: avgScore,
      bestScore: all.map((r) => r.percentage).reduce((a, b) => a > b ? a : b),
    );
  }

  // ──────────────────────────────────────────────
  // DELETE
  // ──────────────────────────────────────────────

  /// Xóa toàn bộ lịch sử thi.
  Future<int> clearAllResults() async {
    return await _db.deleteAllExamResults();
  }
}

// ──────────────────────────────────────────────
// Data class cho thống kê
// ──────────────────────────────────────────────
class ExamStats {
  final int totalAttempts;
  final int examAttempts;
  final int passedExams;
  final int failedExams;
  final double passRate;
  final double averageScore;
  final double bestScore;

  const ExamStats({
    required this.totalAttempts,
    required this.examAttempts,
    required this.passedExams,
    required this.failedExams,
    required this.passRate,
    required this.averageScore,
    required this.bestScore,
  });

  factory ExamStats.empty() => const ExamStats(
        totalAttempts: 0,
        examAttempts: 0,
        passedExams: 0,
        failedExams: 0,
        passRate: 0,
        averageScore: 0,
        bestScore: 0,
      );
}
