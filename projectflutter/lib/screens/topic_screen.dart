import 'package:flutter/material.dart';
import '../data/app_theme.dart';
import '../data/questions.dart';
import '../database/database_helper.dart';
import 'practice_screen.dart';

class TopicScreen extends StatefulWidget {
  const TopicScreen({super.key});

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  // topic -> số câu hỏi
  Map<String, int> _topicCounts = {};
  List<String> _topics = [];
  bool _loading = true;

  static const List<IconData> topicIcons = [
    Icons.rule_rounded,
    Icons.signpost_rounded,
    Icons.linear_scale_rounded,
    Icons.speed_rounded,
    Icons.emoji_people_rounded,
    Icons.build_rounded,
    Icons.map_rounded,
  ];

  static const List<Color> topicColors = [
    Color(0xFF1565C0),
    Color(0xFF2E7D32),
    Color(0xFF6A1B9A),
    Color(0xFFE65100),
    Color(0xFF00838F),
    Color(0xFFC62828),
    Color(0xFF4527A0),
  ];

  @override
  void initState() {
    super.initState();
    _loadTopics();
  }

  Future<void> _loadTopics() async {
    final dbList = await DatabaseHelper.instance.getAllQuestions();

    if (dbList.isNotEmpty) {
      // Lấy danh sách chủ đề và đếm từ SQLite
      final Map<String, int> counts = {};
      for (final q in dbList) {
        counts[q.topic] = (counts[q.topic] ?? 0) + 1;
      }
      // Giữ thứ tự theo QuestionBank.topics, thêm chủ đề mới nếu có
      final orderedTopics = <String>[];
      for (final t in QuestionBank.topics) {
        if (counts.containsKey(t)) orderedTopics.add(t);
      }
      for (final t in counts.keys) {
        if (!orderedTopics.contains(t)) orderedTopics.add(t);
      }
      setState(() {
        _topics = orderedTopics;
        _topicCounts = counts;
        _loading = false;
      });
    } else {
      // Fallback về QuestionBank nếu DB rỗng
      final Map<String, int> counts = {};
      for (final t in QuestionBank.topics) {
        counts[t] = QuestionBank.getByTopic(t).length;
      }
      setState(() {
        _topics = QuestionBank.topics;
        _topicCounts = counts;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Luyện tập theo chủ đề'),
        backgroundColor: AppTheme.accent,
      ),
      body: _loading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppTheme.accent),
                  SizedBox(height: 16),
                  Text('Đang tải chủ đề...'),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _topics.length,
              itemBuilder: (context, index) {
                final topic = _topics[index];
                final count = _topicCounts[topic] ?? 0;
                final color = topicColors[index % topicColors.length];
                final icon = topicIcons[index % topicIcons.length];

                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PracticeScreen(topic: topic),
                    ),
                  ),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(0.12),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(icon, color: color, size: 26),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                topic,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$count câu hỏi',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$count câu',
                            style: TextStyle(
                              color: color,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.arrow_forward_ios_rounded,
                            size: 14, color: Colors.grey[400]),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
