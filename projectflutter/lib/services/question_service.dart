// lib/services/question_service.dart
// ============================================================
// TUẦN 4 - BACKEND: Service Layer cho câu hỏi
// Tất cả business logic liên quan đến câu hỏi nằm ở đây.
// Screens chỉ gọi QuestionService, KHÔNG gọi DatabaseHelper trực tiếp.
// ============================================================

import '../database/database_helper.dart';
import '../models/question.dart';

class QuestionService {
  final DatabaseHelper _db;

  // Cho phép inject DatabaseHelper (tiện cho unit test)
  QuestionService({DatabaseHelper? db})
      : _db = db ?? DatabaseHelper.instance;

  // ──────────────────────────────────────────────
  // CREATE
  // ──────────────────────────────────────────────

  /// Thêm một câu hỏi mới. Trả về id của câu được chèn.
  /// Ném [ArgumentError] nếu câu hỏi không hợp lệ.
  Future<int> addQuestion(QuestionDB question) async {
    _validateQuestion(question);
    return await _db.insertQuestion(question);
  }

  // ──────────────────────────────────────────────
  // READ
  // ──────────────────────────────────────────────

  /// Lấy tất cả câu hỏi.
  Future<List<QuestionDB>> getAllQuestions() async {
    return await _db.getAllQuestions();
  }

  /// Lấy câu hỏi theo chủ đề.
  Future<List<QuestionDB>> getQuestionsByTopic(String topic) async {
    if (topic.trim().isEmpty) throw ArgumentError('Topic không được rỗng');
    return await _db.getQuestionsByTopic(topic.trim());
  }

  /// Tìm kiếm câu hỏi theo từ khóa.
  Future<List<QuestionDB>> searchQuestions(String keyword) async {
    if (keyword.trim().isEmpty) return await getAllQuestions();
    return await _db.searchQuestions(keyword.trim());
  }

  /// Đếm tổng số câu hỏi.
  Future<int> getTotalCount() async {
    return await _db.getCount();
  }

  /// Lấy danh sách các chủ đề không trùng lặp.
  Future<List<String>> getDistinctTopics() async {
    final all = await _db.getAllQuestions();
    return all.map((q) => q.topic).toSet().toList()..sort();
  }

  /// Lấy câu hỏi "điểm liệt" (isCritical = true).
  Future<List<QuestionDB>> getCriticalQuestions() async {
    final all = await _db.getAllQuestions();
    return all.where((q) => q.isCritical).toList();
  }

  // ──────────────────────────────────────────────
  // UPDATE
  // ──────────────────────────────────────────────

  /// Cập nhật câu hỏi. Trả về số hàng được cập nhật (0 hoặc 1).
  Future<int> updateQuestion(QuestionDB question) async {
    if (question.id == null) throw ArgumentError('id không được null khi update');
    _validateQuestion(question);
    return await _db.updateQuestion(question);
  }

  // ──────────────────────────────────────────────
  // DELETE
  // ──────────────────────────────────────────────

  /// Xóa câu hỏi theo id.
  Future<int> deleteQuestion(int id) async {
    if (id <= 0) throw ArgumentError('id phải lớn hơn 0');
    return await _db.deleteQuestion(id);
  }

  /// Xóa toàn bộ câu hỏi.
  Future<int> deleteAllQuestions() async {
    return await _db.deleteAllQuestions();
  }

  // ──────────────────────────────────────────────
  // SEED
  // ──────────────────────────────────────────────

  /// Import câu hỏi từ QuestionBank tĩnh vào SQLite.
  Future<void> seedFromQuestionBank(List<Question> questions) async {
    if (questions.isEmpty) return;
    await _db.seedFromQuestionBank(questions);
  }

  // ──────────────────────────────────────────────
  // BUSINESS LOGIC / VALIDATION (private)
  // ──────────────────────────────────────────────

  void _validateQuestion(QuestionDB q) {
    if (q.text.trim().isEmpty) {
      throw ArgumentError('Nội dung câu hỏi không được rỗng');
    }
    if (q.options.length != 4) {
      throw ArgumentError('Câu hỏi phải có đúng 4 đáp án');
    }
    for (final opt in q.options) {
      if (opt.trim().isEmpty) {
        throw ArgumentError('Đáp án không được rỗng');
      }
    }
    if (q.correctIndex < 0 || q.correctIndex > 3) {
      throw ArgumentError('correctIndex phải trong khoảng 0-3');
    }
    if (q.topic.trim().isEmpty) {
      throw ArgumentError('Chủ đề không được rỗng');
    }
  }
}
