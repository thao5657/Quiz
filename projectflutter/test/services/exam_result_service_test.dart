// test/services/exam_result_service_test.dart
// ============================================================
// TUẦN 4 - UNIT TEST: Kiểm thử ExamResultService
//
// Cách chạy:
//   flutter test test/services/exam_result_service_test.dart
// ============================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';

import 'package:gplx_a1/database/database_helper.dart';
import 'package:gplx_a1/services/exam_result_service.dart';
import 'package:gplx_a1/models/exam_result.dart';

// ── DB in-memory cho test ──
Future<Database> _openTestDB() async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  return await databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: 2,
      onCreate: (db, v) async {
        await db.execute('''
          CREATE TABLE questions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            text TEXT NOT NULL,
            option0 TEXT NOT NULL,
            option1 TEXT NOT NULL,
            option2 TEXT NOT NULL,
            option3 TEXT NOT NULL,
            correctIndex INTEGER NOT NULL,
            explanation TEXT,
            isCritical INTEGER NOT NULL DEFAULT 0,
            topic TEXT NOT NULL,
            imagePath TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE exam_results (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            totalQuestions INTEGER NOT NULL,
            correctAnswers INTEGER NOT NULL,
            timeTakenSeconds INTEGER NOT NULL,
            passed INTEGER NOT NULL,
            failedCritical INTEGER NOT NULL,
            mode TEXT NOT NULL,
            topic TEXT
          )
        ''');
      },
    ),
  );
}

class _TestDatabaseHelper extends DatabaseHelper {
  final Database _db;
  _TestDatabaseHelper(this._db) : super.forTesting();

  @override
  Future<Database> get database async => _db;
}

// ── Dữ liệu mẫu ──
ExamResult _makeResult({
  bool passed = true,
  int correct = 22,
  int total = 25,
  String mode = 'exam',
  String? topic,
  bool failedCritical = false,
  int timeSecs = 900,
}) =>
    ExamResult(
      date: DateTime.now(),
      totalQuestions: total,
      correctAnswers: correct,
      timeTakenSeconds: timeSecs,
      passed: passed,
      failedCritical: failedCritical,
      questionResults: const [],
      mode: mode,
      topic: topic,
    );

// ════════════════════════════════════════════
// TEST SUITE
// ════════════════════════════════════════════
void main() {
  late Database db;
  late _TestDatabaseHelper dbHelper;
  late ExamResultService service;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() async {
    db = await _openTestDB();
    dbHelper = _TestDatabaseHelper(db);
    service = ExamResultService(db: dbHelper);
  });

  tearDown(() async {
    await db.close();
  });

  // ─────────────────────────────────────────
  // NHÓM 1: saveResult
  // ─────────────────────────────────────────
  group('saveResult', () {
    test('TC-R01: Lưu kết quả thi - trả về id > 0', () async {
      // Kịch bản: lưu 1 kết quả thi hợp lệ
      // Kết quả mong đợi: id trả về là số nguyên dương
      final id = await service.saveResult(_makeResult());
      expect(id, greaterThan(0));
    });

    test('TC-R02: Lưu kết quả rồi getAllResults - dữ liệu khớp', () async {
      // Kịch bản: lưu kết quả 22/25, đọc lại từ DB
      // Kết quả mong đợi: correctAnswers = 22, passed = true
      await service.saveResult(_makeResult(correct: 22, passed: true));
      final list = await service.getAllResults();
      expect(list.length, equals(1));
      expect(list.first.correctAnswers, equals(22));
      expect(list.first.passed, isTrue);
    });

    test('TC-R03: Lưu kết quả trượt (failedCritical)', () async {
      // Kịch bản: thí sinh bị điểm liệt (câu liệt sai)
      // Kết quả mong đợi: failedCritical = true, passed = false
      await service.saveResult(
        _makeResult(passed: false, failedCritical: true, correct: 20),
      );
      final list = await service.getAllResults();
      expect(list.first.failedCritical, isTrue);
      expect(list.first.passed, isFalse);
    });

    test('TC-R04: Lưu nhiều kết quả - sắp xếp mới nhất trước', () async {
      // Kịch bản: lưu 3 kết quả liên tiếp
      // Kết quả mong đợi: phần tử đầu tiên là kết quả lưu sau cùng
      await service.saveResult(_makeResult(correct: 10));
      await service.saveResult(_makeResult(correct: 15));
      await service.saveResult(_makeResult(correct: 20));
      final list = await service.getAllResults();
      expect(list.length, equals(3));
      expect(list.first.correctAnswers, equals(20)); // mới nhất
    });
  });

  // ─────────────────────────────────────────
  // NHÓM 2: getAllResults
  // ─────────────────────────────────────────
  group('getAllResults', () {
    test('TC-R05: DB rỗng - trả về danh sách trống', () async {
      // Kịch bản: chưa có kết quả nào
      // Kết quả mong đợi: list rỗng
      final list = await service.getAllResults();
      expect(list, isEmpty);
    });
  });

  // ─────────────────────────────────────────
  // NHÓM 3: getResultsByMode
  // ─────────────────────────────────────────
  group('getResultsByMode', () {
    test('TC-R06: Lọc theo mode "exam"', () async {
      // Kịch bản: lưu 2 kết quả exam và 1 practice
      // Kết quả mong đợi: getResultsByMode('exam') trả về 2
      await service.saveResult(_makeResult(mode: 'exam'));
      await service.saveResult(_makeResult(mode: 'exam'));
      await service.saveResult(_makeResult(mode: 'practice'));
      final exams = await service.getResultsByMode('exam');
      expect(exams.length, equals(2));
    });

    test('TC-R07: Lọc theo mode "practice"', () async {
      // Kịch bản: lưu 1 exam và 3 practice
      // Kết quả mong đợi: getResultsByMode('practice') trả về 3
      await service.saveResult(_makeResult(mode: 'exam'));
      await service.saveResult(_makeResult(mode: 'practice'));
      await service.saveResult(_makeResult(mode: 'practice'));
      await service.saveResult(_makeResult(mode: 'practice'));
      final practices = await service.getResultsByMode('practice');
      expect(practices.length, equals(3));
    });
  });

  // ─────────────────────────────────────────
  // NHÓM 4: getResultsByTopic
  // ─────────────────────────────────────────
  group('getResultsByTopic', () {
    test('TC-R08: Lọc theo chủ đề đúng', () async {
      // Kịch bản: 1 kết quả chủ đề 'Biển báo', 1 không có topic
      // Kết quả mong đợi: trả về đúng 1 kết quả
      await service.saveResult(_makeResult(topic: 'Biển báo'));
      await service.saveResult(_makeResult(topic: null));
      final result = await service.getResultsByTopic('Biển báo');
      expect(result.length, equals(1));
      expect(result.first.topic, equals('Biển báo'));
    });
  });

  // ─────────────────────────────────────────
  // NHÓM 5: getStats
  // ─────────────────────────────────────────
  group('getStats', () {
    test('TC-R09: Stats khi DB rỗng - tất cả bằng 0', () async {
      // Kịch bản: chưa có kết quả nào
      // Kết quả mong đợi: ExamStats.empty()
      final stats = await service.getStats();
      expect(stats.totalAttempts, equals(0));
      expect(stats.passRate, equals(0));
    });

    test('TC-R10: Tính passRate chính xác', () async {
      // Kịch bản: 3 lần thi, 2 đạt 1 trượt
      // Kết quả mong đợi: passRate ≈ 66.67%
      await service.saveResult(_makeResult(passed: true));
      await service.saveResult(_makeResult(passed: true));
      await service.saveResult(_makeResult(passed: false));
      final stats = await service.getStats();
      expect(stats.examAttempts, equals(3));
      expect(stats.passedExams, equals(2));
      expect(stats.failedExams, equals(1));
      expect(stats.passRate, closeTo(66.67, 0.1));
    });

    test('TC-R11: Tính averageScore chính xác', () async {
      // Kịch bản: 2 lần thi, 20/25 (80%) và 25/25 (100%)
      // Kết quả mong đợi: averageScore = 90%
      await service.saveResult(_makeResult(correct: 20, total: 25));
      await service.saveResult(_makeResult(correct: 25, total: 25));
      final stats = await service.getStats();
      expect(stats.averageScore, closeTo(90.0, 0.1));
    });

    test('TC-R12: Tính bestScore chính xác', () async {
      // Kịch bản: 3 kết quả với điểm 60%, 80%, 100%
      // Kết quả mong đợi: bestScore = 100%
      await service.saveResult(_makeResult(correct: 15, total: 25)); // 60%
      await service.saveResult(_makeResult(correct: 20, total: 25)); // 80%
      await service.saveResult(_makeResult(correct: 25, total: 25)); // 100%
      final stats = await service.getStats();
      expect(stats.bestScore, closeTo(100.0, 0.1));
    });
  });

  // ─────────────────────────────────────────
  // NHÓM 6: clearAllResults
  // ─────────────────────────────────────────
  group('clearAllResults', () {
    test('TC-R13: Xóa toàn bộ - DB trở về rỗng', () async {
      // Kịch bản: lưu 5 kết quả rồi clearAll
      // Kết quả mong đợi: getAllResults trả về []
      for (int i = 0; i < 5; i++) {
        await service.saveResult(_makeResult(correct: i + 15));
      }
      await service.clearAllResults();
      final list = await service.getAllResults();
      expect(list, isEmpty);
    });

    test('TC-R14: clearAll trên DB rỗng - không ném lỗi', () async {
      // Kịch bản: gọi clear khi chưa có gì
      // Kết quả mong đợi: thực thi bình thường, không exception
      expect(() => service.clearAllResults(), returnsNormally);
    });
  });
}
