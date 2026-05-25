// lib/database/database_helper.dart
// ============================================================
// TUẦN 4 - BACKEND: Tầng truy cập dữ liệu (Data Access Layer)
// Thêm bảng exam_results để lưu lịch sử thi bằng SQLite
// thay vì SharedPreferences.
// ============================================================

import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/question.dart';
import '../models/exam_result.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Dùng constructor này khi test (cho phép dùng DB riêng)
  DatabaseHelper.forTesting();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gplx_questions.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    if (kIsWeb) {
      // Web: in-memory
      return await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(version: 2, onCreate: _createDB, onUpgrade: _upgradeDB),
      );
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,           // Tăng version để trigger onUpgrade
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  /// Tạo bảng lần đầu (version 1 → 2)
  Future _createDB(Database db, int version) async {
    // Bảng câu hỏi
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

    // Bảng kết quả thi (MỚI - Tuần 4)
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
  }

  /// Nâng cấp từ version cũ: thêm bảng exam_results nếu chưa có
  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS exam_results (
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
    }
  }

  // ════════════════════════════════════════════
  // QUESTIONS - CRUD
  // ════════════════════════════════════════════

  Future<int> insertQuestion(QuestionDB q) async {
    final db = await database;
    return await db.insert('questions', q.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<QuestionDB>> getAllQuestions() async {
    final db = await database;
    final result = await db.query('questions', orderBy: 'id ASC');
    return result.map((map) => QuestionDB.fromMap(map)).toList();
  }

  Future<List<QuestionDB>> getQuestionsByTopic(String topic) async {
    final db = await database;
    final result = await db.query('questions',
        where: 'topic = ?', whereArgs: [topic], orderBy: 'id ASC');
    return result.map((map) => QuestionDB.fromMap(map)).toList();
  }

  Future<int> updateQuestion(QuestionDB q) async {
    final db = await database;
    return await db
        .update('questions', q.toMap(), where: 'id = ?', whereArgs: [q.id]);
  }

  Future<int> deleteQuestion(int id) async {
    final db = await database;
    return await db.delete('questions', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAllQuestions() async {
    final db = await database;
    return await db.delete('questions');
  }

  Future<int> getCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM questions');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<QuestionDB>> searchQuestions(String keyword) async {
    final db = await database;
    final result = await db.query(
      'questions',
      where: 'text LIKE ?',
      whereArgs: ['%$keyword%'],
      orderBy: 'id ASC',
    );
    return result.map((map) => QuestionDB.fromMap(map)).toList();
  }

  Future<void> seedFromQuestionBank(List<Question> questions) async {
    final db = await database;
    final batch = db.batch();
    for (final q in questions) {
      batch.insert(
        'questions',
        QuestionDB.fromQuestion(q).toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  // ════════════════════════════════════════════
  // EXAM RESULTS - CRUD (MỚI - Tuần 4)
  // ════════════════════════════════════════════

  /// Lưu một kết quả thi. Trả về id mới.
  Future<int> insertExamResult(ExamResult result) async {
    final db = await database;
    return await db.insert('exam_results', _resultToMap(result));
  }

  /// Lấy tất cả kết quả, mới nhất trước.
  Future<List<ExamResult>> getAllExamResults() async {
    final db = await database;
    final rows = await db.query('exam_results', orderBy: 'id DESC');
    return rows.map(_resultFromMap).toList();
  }

  /// Xóa toàn bộ lịch sử thi. Trả về số hàng bị xóa.
  Future<int> deleteAllExamResults() async {
    final db = await database;
    return await db.delete('exam_results');
  }

  // ──── helpers (private) ────

  Map<String, dynamic> _resultToMap(ExamResult r) => {
        'date': r.date.toIso8601String(),
        'totalQuestions': r.totalQuestions,
        'correctAnswers': r.correctAnswers,
        'timeTakenSeconds': r.timeTakenSeconds,
        'passed': r.passed ? 1 : 0,
        'failedCritical': r.failedCritical ? 1 : 0,
        'mode': r.mode,
        'topic': r.topic,
      };

  ExamResult _resultFromMap(Map<String, dynamic> map) => ExamResult(
        date: DateTime.parse(map['date'] as String),
        totalQuestions: map['totalQuestions'] as int,
        correctAnswers: map['correctAnswers'] as int,
        timeTakenSeconds: map['timeTakenSeconds'] as int,
        passed: (map['passed'] as int) == 1,
        failedCritical: (map['failedCritical'] as int) == 1,
        questionResults: const [], // chi tiết không lưu vào DB
        mode: map['mode'] as String,
        topic: map['topic'] as String?,
      );
}

// ════════════════════════════════════════════
// QuestionDB model (không thay đổi so với bản cũ)
// ════════════════════════════════════════════
class QuestionDB {
  int? id;
  String text;
  List<String> options;
  int correctIndex;
  String? explanation;
  bool isCritical;
  String topic;
  String? imagePath;

  QuestionDB({
    this.id,
    required this.text,
    required this.options,
    required this.correctIndex,
    this.explanation,
    this.isCritical = false,
    required this.topic,
    this.imagePath,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'text': text,
        'option0': options[0],
        'option1': options[1],
        'option2': options[2],
        'option3': options[3],
        'correctIndex': correctIndex,
        'explanation': explanation,
        'isCritical': isCritical ? 1 : 0,
        'topic': topic,
        'imagePath': imagePath,
      };

  factory QuestionDB.fromMap(Map<String, dynamic> map) => QuestionDB(
        id: map['id'] as int?,
        text: map['text'] as String,
        options: [
          map['option0'] as String,
          map['option1'] as String,
          map['option2'] as String,
          map['option3'] as String,
        ],
        correctIndex: map['correctIndex'] as int,
        explanation: map['explanation'] as String?,
        isCritical: (map['isCritical'] as int) == 1,
        topic: map['topic'] as String,
        imagePath: map['imagePath'] as String?,
      );

  factory QuestionDB.fromQuestion(Question q) => QuestionDB(
        id: q.id,
        text: q.text,
        options: List<String>.from(q.options),
        correctIndex: q.correctIndex,
        explanation: q.explanation,
        isCritical: q.isCritical,
        topic: q.topic,
        imagePath: q.imagePath,
      );
}
