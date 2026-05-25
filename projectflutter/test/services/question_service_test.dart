// test/services/question_service_test.dart
// ============================================================
// TUẦN 4 - UNIT TEST: Kiểm thử QuestionService
//
// Cách chạy:
//   flutter test test/services/question_service_test.dart
//
// Dùng SQLite in-memory (sqflite_ffi) để test độc lập,
// không cần thiết bị thật hay emulator.
// ============================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';

import 'package:gplx_a1/database/database_helper.dart';
import 'package:gplx_a1/services/question_service.dart';

// ── Helper: tạo DB in-memory dùng cho test ──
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

// ── Fake DatabaseHelper dùng DB in-memory ──
class _TestDatabaseHelper extends DatabaseHelper {
  final Database _db;
  _TestDatabaseHelper(this._db) : super.forTesting();

  @override
  Future<Database> get database async => _db;
}

// ── Dữ liệu mẫu dùng trong test ──
QuestionDB _makeQuestion({
  int? id,
  String text = 'Biển báo nào cấm đi ngược chiều?',
  int correctIndex = 0,
  bool isCritical = false,
  String topic = 'Biển báo',
}) =>
    QuestionDB(
      id: id,
      text: text,
      options: ['Biển P.102', 'Biển W.201', 'Biển R.302', 'Biển I.407'],
      correctIndex: correctIndex,
      explanation: 'Biển P.102 cấm đi ngược chiều',
      isCritical: isCritical,
      topic: topic,
    );

// ════════════════════════════════════════════
// TEST SUITE
// ════════════════════════════════════════════
void main() {
  late Database db;
  late _TestDatabaseHelper dbHelper;
  late QuestionService service;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  setUp(() async {
    db = await _openTestDB();
    dbHelper = _TestDatabaseHelper(db);
    service = QuestionService(db: dbHelper);
  });

  tearDown(() async {
    await db.close();
  });

  // ─────────────────────────────────────────
  // NHÓM 1: addQuestion
  // ─────────────────────────────────────────
  group('addQuestion', () {
    test('TC-Q01: Thêm câu hỏi hợp lệ - trả về id > 0', () async {
      // Kịch bản: thêm 1 câu hỏi đầy đủ thông tin
      // Kết quả mong đợi: id trả về là số nguyên dương
      final id = await service.addQuestion(_makeQuestion());
      expect(id, greaterThan(0));
    });

    test('TC-Q02: Thêm câu hỏi - lấy lại đúng nội dung', () async {
      // Kịch bản: thêm câu hỏi rồi đọc lại từ DB
      // Kết quả mong đợi: text khớp với dữ liệu vừa lưu
      await service.addQuestion(_makeQuestion(text: 'Tốc độ tối đa trong khu dân cư?'));
      final list = await service.getAllQuestions();
      expect(list.first.text, equals('Tốc độ tối đa trong khu dân cư?'));
    });

    test('TC-Q03: Thêm câu hỏi rỗng nội dung - ném ArgumentError', () async {
      // Kịch bản: text = '' (trống)
      // Kết quả mong đợi: ném ArgumentError với message phù hợp
      expect(
        () => service.addQuestion(_makeQuestion(text: '')),
        throwsA(isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('không được rỗng'),
        )),
      );
    });

    test('TC-Q04: Thêm câu hỏi với correctIndex ngoài phạm vi - ném ArgumentError', () async {
      // Kịch bản: correctIndex = 5 (chỉ hợp lệ 0-3)
      // Kết quả mong đợi: ném ArgumentError
      expect(
        () => service.addQuestion(_makeQuestion(correctIndex: 5)),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('TC-Q05: Thêm câu hỏi với chủ đề rỗng - ném ArgumentError', () async {
      // Kịch bản: topic = ''
      // Kết quả mong đợi: ném ArgumentError
      expect(
        () => service.addQuestion(_makeQuestion(topic: '')),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  // ─────────────────────────────────────────
  // NHÓM 2: getAllQuestions
  // ─────────────────────────────────────────
  group('getAllQuestions', () {
    test('TC-Q06: DB rỗng - trả về danh sách trống', () async {
      // Kịch bản: chưa có câu nào trong DB
      // Kết quả mong đợi: list rỗng
      final list = await service.getAllQuestions();
      expect(list, isEmpty);
    });

    test('TC-Q07: Thêm 3 câu - getAllQuestions trả về đúng 3 câu', () async {
      // Kịch bản: thêm 3 câu hỏi
      // Kết quả mong đợi: length = 3
      await service.addQuestion(_makeQuestion(text: 'Câu 1'));
      await service.addQuestion(_makeQuestion(text: 'Câu 2'));
      await service.addQuestion(_makeQuestion(text: 'Câu 3'));
      final list = await service.getAllQuestions();
      expect(list.length, equals(3));
    });
  });

  // ─────────────────────────────────────────
  // NHÓM 3: getQuestionsByTopic
  // ─────────────────────────────────────────
  group('getQuestionsByTopic', () {
    test('TC-Q08: Lọc đúng chủ đề', () async {
      // Kịch bản: thêm câu chủ đề A và B, lọc theo A
      // Kết quả mong đợi: chỉ trả về câu của chủ đề A
      await service.addQuestion(_makeQuestion(text: 'Câu A', topic: 'Biển báo'));
      await service.addQuestion(_makeQuestion(text: 'Câu B', topic: 'Quy tắc'));
      final result = await service.getQuestionsByTopic('Biển báo');
      expect(result.length, equals(1));
      expect(result.first.text, equals('Câu A'));
    });

    test('TC-Q09: Chủ đề không tồn tại - trả về rỗng', () async {
      // Kịch bản: tìm chủ đề 'ABCXYZ' không tồn tại
      // Kết quả mong đợi: list rỗng
      await service.addQuestion(_makeQuestion(topic: 'Biển báo'));
      final result = await service.getQuestionsByTopic('ABCXYZ');
      expect(result, isEmpty);
    });

    test('TC-Q10: Topic rỗng - ném ArgumentError', () async {
      // Kịch bản: topic = ''
      // Kết quả mong đợi: ném ArgumentError
      expect(
        () => service.getQuestionsByTopic(''),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  // ─────────────────────────────────────────
  // NHÓM 4: updateQuestion
  // ─────────────────────────────────────────
  group('updateQuestion', () {
    test('TC-Q11: Cập nhật nội dung câu hỏi thành công', () async {
      // Kịch bản: thêm câu rồi cập nhật text
      // Kết quả mong đợi: text mới được lưu
      final id = await service.addQuestion(_makeQuestion(text: 'Câu cũ'));
      final updated = _makeQuestion(id: id, text: 'Câu mới');
      await service.updateQuestion(updated);
      final list = await service.getAllQuestions();
      expect(list.first.text, equals('Câu mới'));
    });

    test('TC-Q12: Update không có id - ném ArgumentError', () async {
      // Kịch bản: gọi update với id = null
      // Kết quả mong đợi: ném ArgumentError
      expect(
        () => service.updateQuestion(_makeQuestion()),
        throwsA(isA<ArgumentError>()),
      );
    });
  });

  // ─────────────────────────────────────────
  // NHÓM 5: deleteQuestion
  // ─────────────────────────────────────────
  group('deleteQuestion', () {
    test('TC-Q13: Xóa đúng câu theo id', () async {
      // Kịch bản: thêm 2 câu, xóa câu đầu
      // Kết quả mong đợi: còn 1 câu trong DB
      final id = await service.addQuestion(_makeQuestion(text: 'Xóa câu này'));
      await service.addQuestion(_makeQuestion(text: 'Giữ lại'));
      await service.deleteQuestion(id);
      final list = await service.getAllQuestions();
      expect(list.length, equals(1));
      expect(list.first.text, equals('Giữ lại'));
    });

    test('TC-Q14: id <= 0 - ném ArgumentError', () async {
      // Kịch bản: id = 0 (không hợp lệ)
      // Kết quả mong đợi: ném ArgumentError
      expect(() => service.deleteQuestion(0), throwsA(isA<ArgumentError>()));
    });
  });

  // ─────────────────────────────────────────
  // NHÓM 6: searchQuestions
  // ─────────────────────────────────────────
  group('searchQuestions', () {
    test('TC-Q15: Tìm kiếm theo từ khóa khớp - trả về kết quả', () async {
      // Kịch bản: tìm 'tốc độ' trong 2 câu có/không khớp
      // Kết quả mong đợi: trả về đúng 1 câu
      await service.addQuestion(_makeQuestion(text: 'Tốc độ tối đa là bao nhiêu?'));
      await service.addQuestion(_makeQuestion(text: 'Biển báo nguy hiểm là gì?'));
      final result = await service.searchQuestions('tốc độ');
      expect(result.length, equals(1));
      expect(result.first.text, contains('Tốc độ'));
    });

    test('TC-Q16: Từ khóa rỗng - trả về tất cả câu hỏi', () async {
      // Kịch bản: keyword = '' (rỗng)
      // Kết quả mong đợi: trả về toàn bộ danh sách
      await service.addQuestion(_makeQuestion(text: 'Câu 1'));
      await service.addQuestion(_makeQuestion(text: 'Câu 2'));
      final result = await service.searchQuestions('');
      expect(result.length, equals(2));
    });
  });

  // ─────────────────────────────────────────
  // NHÓM 7: getTotalCount & getDistinctTopics
  // ─────────────────────────────────────────
  group('getTotalCount & getDistinctTopics', () {
    test('TC-Q17: Đếm đúng số câu sau khi thêm', () async {
      // Kịch bản: thêm 4 câu
      // Kết quả mong đợi: count = 4
      for (int i = 0; i < 4; i++) {
        await service.addQuestion(_makeQuestion(text: 'Câu $i'));
      }
      expect(await service.getTotalCount(), equals(4));
    });

    test('TC-Q18: getDistinctTopics - không trùng lặp', () async {
      // Kịch bản: thêm 4 câu với 2 chủ đề khác nhau (Biển báo, Quy tắc)
      // Kết quả mong đợi: 2 chủ đề, không trùng
      await service.addQuestion(_makeQuestion(topic: 'Biển báo'));
      await service.addQuestion(_makeQuestion(topic: 'Biển báo'));
      await service.addQuestion(_makeQuestion(topic: 'Quy tắc'));
      final topics = await service.getDistinctTopics();
      expect(topics.length, equals(2));
      expect(topics, containsAll(['Biển báo', 'Quy tắc']));
    });
  });

  // ─────────────────────────────────────────
  // NHÓM 8: getCriticalQuestions
  // ─────────────────────────────────────────
  group('getCriticalQuestions', () {
    test('TC-Q19: Lọc đúng câu điểm liệt', () async {
      // Kịch bản: thêm 3 câu, 1 câu isCritical = true
      // Kết quả mong đợi: getCriticalQuestions trả về 1 câu
      await service.addQuestion(_makeQuestion(text: 'Thường', isCritical: false));
      await service.addQuestion(_makeQuestion(text: 'Liệt', isCritical: true));
      await service.addQuestion(_makeQuestion(text: 'Thường 2', isCritical: false));
      final critical = await service.getCriticalQuestions();
      expect(critical.length, equals(1));
      expect(critical.first.isCritical, isTrue);
    });
  });

  // ─────────────────────────────────────────
  // NHÓM 9: deleteAllQuestions
  // ─────────────────────────────────────────
  group('deleteAllQuestions', () {
    test('TC-Q20: Xóa toàn bộ - DB trở về rỗng', () async {
      // Kịch bản: thêm 5 câu rồi xóa toàn bộ
      // Kết quả mong đợi: count = 0
      for (int i = 0; i < 5; i++) {
        await service.addQuestion(_makeQuestion(text: 'Câu $i'));
      }
      await service.deleteAllQuestions();
      expect(await service.getTotalCount(), equals(0));
    });
  });
}
