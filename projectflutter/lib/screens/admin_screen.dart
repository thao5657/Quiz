import 'package:flutter/material.dart';
import '../data/app_theme.dart';
import '../data/questions.dart';
import '../database/database_helper.dart';
import 'admin_add_edit_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  List<QuestionDB> _allQuestions = [];
  List<QuestionDB> _filteredQuestions = [];
  bool _loading = true;
  String _searchQuery = '';
  String _selectedTopic = 'Tất cả';
  final TextEditingController _searchCtrl = TextEditingController();

  List<String> get _topicFilters => ['Tất cả', ...QuestionBank.topics];

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadQuestions() async {
    setState(() => _loading = true);
    final list = await DatabaseHelper.instance.getAllQuestions();
    setState(() {
      _allQuestions = list;
      _applyFilter();
      _loading = false;
    });
  }

  void _applyFilter() {
    var filtered = List<QuestionDB>.from(_allQuestions);
    if (_selectedTopic != 'Tất cả') {
      filtered = filtered.where((q) => q.topic == _selectedTopic).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final kw = _searchQuery.toLowerCase();
      filtered =
          filtered.where((q) => q.text.toLowerCase().contains(kw)).toList();
    }
    _filteredQuestions = filtered;
  }

  Future<void> _seedData() async {
    final confirmed = await _confirm(
      'Import dữ liệu mẫu',
      'Thêm toàn bộ câu hỏi từ bộ câu hỏi có sẵn vào database?\n(Câu hỏi đã tồn tại sẽ được bỏ qua)',
    );
    if (!confirmed) return;

    setState(() => _loading = true);
    await DatabaseHelper.instance
        .seedFromQuestionBank(QuestionBank.allQuestions);
    await _loadQuestions();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã import dữ liệu mẫu thành công!'),
          backgroundColor: AppTheme.success,
        ),
      );
    }
  }

  Future<void> _deleteQuestion(QuestionDB q) async {
    final confirmed = await _confirm(
      'Xóa câu hỏi',
      'Bạn có chắc chắn muốn xóa câu hỏi này?\n\n"${q.text.length > 60 ? q.text.substring(0, 60) + '...' : q.text}"',
    );
    if (!confirmed) return;
    await DatabaseHelper.instance.deleteQuestion(q.id!);
    await _loadQuestions();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa câu hỏi'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  Future<void> _deleteAll() async {
    final confirmed = await _confirm(
      'Xóa tất cả',
      'Bạn có chắc muốn xóa TOÀN BỘ câu hỏi trong database?\nHành động này không thể hoàn tác!',
      isDestructive: true,
    );
    if (!confirmed) return;
    await DatabaseHelper.instance.deleteAllQuestions();
    await _loadQuestions();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã xóa toàn bộ câu hỏi'),
          backgroundColor: AppTheme.error,
        ),
      );
    }
  }

  Future<bool> _confirm(String title, String msg,
      {bool isDestructive = false}) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title,
            style: TextStyle(
                color: isDestructive ? AppTheme.error : AppTheme.primaryDark)),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Huỷ'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isDestructive ? AppTheme.error : AppTheme.primary,
              foregroundColor: Colors.white,
            ),
            child: Text(isDestructive ? 'Xóa' : 'Xác nhận'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _openAddEdit([QuestionDB? q]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AdminAddEditScreen(question: q),
      ),
    );
    if (changed == true) await _loadQuestions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Quản lý câu hỏi'),
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onSelected: (v) {
              if (v == 'seed') _seedData();
              if (v == 'delete_all') _deleteAll();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'seed',
                child: Row(children: [
                  Icon(Icons.download_rounded, color: AppTheme.primary),
                  SizedBox(width: 12),
                  Text('Import dữ liệu mẫu'),
                ]),
              ),
              const PopupMenuItem(
                value: 'delete_all',
                child: Row(children: [
                  Icon(Icons.delete_sweep_rounded, color: AppTheme.error),
                  SizedBox(width: 12),
                  Text('Xóa tất cả', style: TextStyle(color: AppTheme.error)),
                ]),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatsHeader(),
          _buildSearchBar(),
          _buildTopicChips(),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.primary))
                : _filteredQuestions.isEmpty
                    ? _buildEmpty()
                    : _buildList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddEdit(),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Thêm câu hỏi',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildStatsHeader() {
    final total = _allQuestions.length;
    final critical = _allQuestions.where((q) => q.isCritical).length;
    final topicCount = _allQuestions.map((q) => q.topic).toSet().length;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryDark, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          _statChip(Icons.quiz_rounded, '$total', 'Câu hỏi'),
          const SizedBox(width: 12),
          _statChip(Icons.warning_amber_rounded, '$critical', 'Điểm liệt'),
          const SizedBox(width: 12),
          _statChip(Icons.category_rounded, '$topicCount', 'Chủ đề'),
          const Spacer(),
          if (_filteredQuestions.length != total)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.accent.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_filteredQuestions.length} kết quả',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String value, String label) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 14),
            const SizedBox(width: 4),
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16)),
          ],
        ),
        Text(label,
            style: const TextStyle(color: Colors.white60, fontSize: 10)),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) {
          setState(() {
            _searchQuery = v;
            _applyFilter();
          });
        },
        decoration: InputDecoration(
          hintText: 'Tìm kiếm câu hỏi...',
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primary),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() {
                      _searchQuery = '';
                      _applyFilter();
                    });
                  },
                )
              : null,
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildTopicChips() {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _topicFilters.length,
        itemBuilder: (ctx, i) {
          final topic = _topicFilters[i];
          final selected = _selectedTopic == topic;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: Text(topic,
                  style: TextStyle(
                      fontSize: 12,
                      color: selected ? Colors.white : AppTheme.primaryDark,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal)),
              selected: selected,
              onSelected: (_) {
                setState(() {
                  _selectedTopic = topic;
                  _applyFilter();
                });
              },
              selectedColor: AppTheme.primary,
              backgroundColor: Colors.white,
              checkmarkColor: Colors.white,
              showCheckmark: false,
              side: BorderSide(
                  color: selected ? AppTheme.primary : Colors.grey.shade300),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: _filteredQuestions.length,
      itemBuilder: (ctx, i) => _buildQuestionCard(_filteredQuestions[i], i),
    );
  }

  Widget _buildQuestionCard(QuestionDB q, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 8),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '#${q.id}',
                    style: const TextStyle(
                        color: AppTheme.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                if (q.isCritical)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded,
                            color: AppTheme.error, size: 12),
                        SizedBox(width: 3),
                        Text('Điểm liệt',
                            style: TextStyle(
                                color: AppTheme.error,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                const Spacer(),
                InkWell(
                  onTap: () => _openAddEdit(q),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    child: const Icon(Icons.edit_rounded,
                        color: AppTheme.primary, size: 18),
                  ),
                ),
                const SizedBox(width: 2),
                InkWell(
                  onTap: () => _deleteQuestion(q),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    child: const Icon(Icons.delete_rounded,
                        color: AppTheme.error, size: 18),
                  ),
                ),
              ],
            ),
          ),
          // Question text
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              q.text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryDark,
                  height: 1.4),
            ),
          ),
          const SizedBox(height: 10),
          // Options
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: List.generate(q.options.length, (i) {
                final isCorrect = i == q.correctIndex;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        margin: const EdgeInsets.only(top: 1, right: 7),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCorrect
                              ? AppTheme.success
                              : Colors.grey.shade100,
                          border: Border.all(
                            color: isCorrect
                                ? AppTheme.success
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Center(
                          child: isCorrect
                              ? const Icon(Icons.check,
                                  size: 12, color: Colors.white)
                              : Text(
                                  ['A', 'B', 'C', 'D'][i],
                                  style: TextStyle(
                                      fontSize: 9,
                                      color: Colors.grey.shade500,
                                      fontWeight: FontWeight.bold),
                                ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          q.options[i],
                          style: TextStyle(
                              fontSize: 12,
                              color: isCorrect
                                  ? AppTheme.success
                                  : Colors.grey.shade700,
                              fontWeight: isCorrect
                                  ? FontWeight.w600
                                  : FontWeight.normal),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 10),
          // Topic tag
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Row(
              children: [
                Icon(Icons.label_rounded,
                    size: 13, color: Colors.grey.shade400),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    q.topic,
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        fontStyle: FontStyle.italic),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (q.explanation != null && q.explanation!.isNotEmpty)
                  Icon(Icons.lightbulb_rounded,
                      size: 13, color: AppTheme.warning),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_rounded, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            _searchQuery.isNotEmpty
                ? 'Không tìm thấy câu hỏi nào'
                : 'Chưa có câu hỏi nào',
            style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          if (_searchQuery.isEmpty && _selectedTopic == 'Tất cả')
            TextButton.icon(
              onPressed: _seedData,
              icon: const Icon(Icons.download_rounded),
              label: const Text('Import dữ liệu mẫu'),
            ),
        ],
      ),
    );
  }
}
