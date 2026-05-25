import 'package:flutter/material.dart';
import '../data/app_theme.dart';
import '../data/questions.dart';
import '../database/database_helper.dart';

class AdminAddEditScreen extends StatefulWidget {
  final QuestionDB? question; // null = add mode

  const AdminAddEditScreen({super.key, this.question});

  @override
  State<AdminAddEditScreen> createState() => _AdminAddEditScreenState();
}

class _AdminAddEditScreenState extends State<AdminAddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _textCtrl;
  late final List<TextEditingController> _optionCtrl;
  late final TextEditingController _explCtrl;
  late int _correctIndex;
  late bool _isCritical;
  late String _topic;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final q = widget.question;
    _textCtrl = TextEditingController(text: q?.text ?? '');
    _optionCtrl = List.generate(
      4,
      (i) => TextEditingController(
          text: q != null && i < q.options.length ? q.options[i] : ''),
    );
    _explCtrl = TextEditingController(text: q?.explanation ?? '');
    _correctIndex = q?.correctIndex ?? 0;
    _isCritical = q?.isCritical ?? false;
    _topic = q?.topic ?? QuestionBank.topics.first;
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    for (final c in _optionCtrl) {
      c.dispose();
    }
    _explCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final q = QuestionDB(
      id: widget.question?.id,
      text: _textCtrl.text.trim(),
      options: _optionCtrl.map((c) => c.text.trim()).toList(),
      correctIndex: _correctIndex,
      explanation: _explCtrl.text.trim().isEmpty ? null : _explCtrl.text.trim(),
      isCritical: _isCritical,
      topic: _topic,
    );

    try {
      if (widget.question == null) {
        await DatabaseHelper.instance.insertQuestion(q);
      } else {
        await DatabaseHelper.instance.updateQuestion(q);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _saving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: AppTheme.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.question != null;
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: Text(isEdit ? 'Sửa câu hỏi' : 'Thêm câu hỏi'),
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
        actions: [
          if (_saving)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                ),
              ),
            )
          else
            TextButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded, color: Colors.white),
              label: const Text('Lưu', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _section(
              'Nội dung câu hỏi',
              child: TextFormField(
                controller: _textCtrl,
                maxLines: 4,
                decoration: _inputDec('Nhập câu hỏi...'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Không được để trống'
                    : null,
              ),
            ),
            const SizedBox(height: 16),
            _section(
              'Các đáp án',
              child: Column(
                children: List.generate(4, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () => setState(() => _correctIndex = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(top: 14, right: 10),
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _correctIndex == i
                                  ? AppTheme.success
                                  : Colors.grey.shade200,
                              border: Border.all(
                                color: _correctIndex == i
                                    ? AppTheme.success
                                    : Colors.grey.shade400,
                                width: 2,
                              ),
                            ),
                            child: _correctIndex == i
                                ? const Icon(Icons.check,
                                    size: 14, color: Colors.white)
                                : Center(
                                    child: Text(
                                      ['A', 'B', 'C', 'D'][i],
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey.shade600,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                          ),
                        ),
                        Expanded(
                          child: TextFormField(
                            controller: _optionCtrl[i],
                            decoration:
                                _inputDec('Đáp án ${['A', 'B', 'C', 'D'][i]}'),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Nhập đáp án'
                                : null,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.success.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.success.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle,
                      color: AppTheme.success, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Đáp án đúng: ${[
                      'A',
                      'B',
                      'C',
                      'D'
                    ][_correctIndex]} — ${_optionCtrl[_correctIndex].text.isEmpty ? '(chưa nhập)' : _optionCtrl[_correctIndex].text}',
                    style: const TextStyle(
                        color: AppTheme.success,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _section(
              'Chủ đề',
              child: DropdownButtonFormField<String>(
                value: _topic,
                decoration: _inputDec('Chọn chủ đề'),
                isExpanded: true,
                items: QuestionBank.topics
                    .map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(t,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13))))
                    .toList(),
                onChanged: (v) => setState(() => _topic = v!),
              ),
            ),
            const SizedBox(height: 16),
            _section(
              'Giải thích (tuỳ chọn)',
              child: TextFormField(
                controller: _explCtrl,
                maxLines: 3,
                decoration: _inputDec('Nhập giải thích cho câu hỏi...'),
              ),
            ),
            const SizedBox(height: 16),
            _section(
              'Cài đặt',
              child: SwitchListTile.adaptive(
                value: _isCritical,
                onChanged: (v) => setState(() => _isCritical = v),
                title: const Text('Câu hỏi điểm liệt',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                subtitle: const Text('Sai câu này sẽ bị loại ngay',
                    style: TextStyle(fontSize: 12)),
                activeColor: AppTheme.error,
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save_rounded),
                label: Text(isEdit ? 'Cập nhật câu hỏi' : 'Thêm câu hỏi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _section(String label, {required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: AppTheme.primaryDark)),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  InputDecoration _inputDec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.error, width: 1.5),
        ),
      );
}
