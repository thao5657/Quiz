// lib/screens/result_screen.dart

import 'package:flutter/material.dart';
import '../data/app_theme.dart';
import '../models/exam_result.dart';
import '../services/exam_result_service.dart';
import 'home_screen.dart';

class ResultScreen extends StatefulWidget {
  final ExamResult result;
  const ResultScreen({super.key, required this.result});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  // TUẦN 5: inject ExamResultService
  final _resultService = ExamResultService();

  // Điều khiển hiển thị danh sách câu hỏi
  bool _showReview = false;

  // Bộ lọc: null = tất cả, true = đúng, false = sai
  bool? _filterCorrect;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _scaleAnim = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();
    _saveResult();
  }

  /// TUẦN 5: Lưu kết quả thi qua ExamResultService (SQLite)
  Future<void> _saveResult() async {
    await _resultService.saveResult(widget.result);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<QuestionResult> get _filteredResults {
    final all = widget.result.questionResults;
    if (_filterCorrect == null) return all;
    return all.where((qr) => qr.isCorrect == _filterCorrect).toList();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final passed = r.passed;
    final color = passed ? AppTheme.success : AppTheme.error;
    final minutes = r.timeTakenSeconds ~/ 60;
    final seconds = r.timeTakenSeconds % 60;

    final correctCount = r.questionResults.where((qr) => qr.isCorrect).length;
    final wrongCount = r.questionResults.where((qr) => !qr.isCorrect).length;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // ─── Vòng tròn kết quả ────────────────────────────────────
              ScaleTransition(
                scale: _scaleAnim,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withOpacity(0.1),
                    border: Border.all(color: color, width: 3),
                  ),
                  child: Icon(
                    passed ? Icons.check_circle : Icons.cancel,
                    color: color,
                    size: 60,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Text(
                passed ? 'ĐẠT' : 'CHƯA ĐẠT',
                style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold, color: color),
              ),

              if (r.failedCritical)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.error.withOpacity(0.4)),
                  ),
                  child: Text(
                    '⚠️ Sai câu điểm liệt',
                    style: TextStyle(color: AppTheme.error, fontSize: 13),
                  ),
                ),

              const SizedBox(height: 24),

              // ─── Thống kê ─────────────────────────────────────────────
              _StatRow(
                label: 'Số câu đúng',
                value: '${r.correctAnswers} / ${r.totalQuestions}',
                color: color,
              ),
              _StatRow(
                label: 'Điểm số',
                value: '${r.percentage.toStringAsFixed(0)}%',
                color: color,
              ),
              _StatRow(
                label: 'Thời gian',
                value:
                    '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                color: AppTheme.primary,
              ),

              const SizedBox(height: 24),

              // ─── Nút xem lại đáp án ───────────────────────────────────
              if (r.questionResults.isNotEmpty)
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => setState(() => _showReview = !_showReview),
                    icon: Icon(
                      _showReview ? Icons.keyboard_arrow_up : Icons.list_alt,
                    ),
                    label: Text(_showReview ? 'Ẩn đáp án' : 'Xem lại đáp án'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primary,
                      side: const BorderSide(color: AppTheme.primary),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),

              // ─── Phần xem lại từng câu ────────────────────────────────
              if (_showReview && r.questionResults.isNotEmpty) ...[
                const SizedBox(height: 16),

                // Thanh bộ lọc
                _FilterBar(
                  current: _filterCorrect,
                  correctCount: correctCount,
                  wrongCount: wrongCount,
                  onChanged: (v) => setState(() => _filterCorrect = v),
                ),

                const SizedBox(height: 12),

                // Danh sách câu hỏi
                ..._filteredResults.asMap().entries.map((entry) {
                  final globalIndex = r.questionResults.indexOf(entry.value);
                  return _QuestionReviewCard(
                    number: globalIndex + 1,
                    qr: entry.value,
                  );
                }),
              ],

              const SizedBox(height: 32),

              // ─── Nút về trang chủ ─────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                    (_) => false,
                  ),
                  icon: const Icon(Icons.home),
                  label: const Text('Về trang chủ'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
//  Widget: Thanh bộ lọc Tất cả / Đúng / Sai
// ════════════════════════════════════════════════════════════
class _FilterBar extends StatelessWidget {
  final bool? current;
  final int correctCount;
  final int wrongCount;
  final ValueChanged<bool?> onChanged;

  const _FilterBar({
    required this.current,
    required this.correctCount,
    required this.wrongCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _FilterChip(
          label: 'Tất cả (${correctCount + wrongCount})',
          selected: current == null,
          color: AppTheme.primary,
          onTap: () => onChanged(null),
        ),
        const SizedBox(width: 8),
        _FilterChip(
          label: '✓ Đúng ($correctCount)',
          selected: current == true,
          color: AppTheme.success,
          onTap: () => onChanged(true),
        ),
        const SizedBox(width: 8),
        _FilterChip(
          label: '✗ Sai ($wrongCount)',
          selected: current == false,
          color: AppTheme.error,
          onTap: () => onChanged(false),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? color : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? color : Colors.grey.shade300),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    )
                  ]
                : [],
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : Colors.black54,
            ),
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
//  Widget: Card xem lại 1 câu hỏi
// ════════════════════════════════════════════════════════════
class _QuestionReviewCard extends StatefulWidget {
  final int number;
  final QuestionResult qr;

  const _QuestionReviewCard({required this.number, required this.qr});

  @override
  State<_QuestionReviewCard> createState() => _QuestionReviewCardState();
}

class _QuestionReviewCardState extends State<_QuestionReviewCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final q = widget.qr.question;
    final isCorrect = widget.qr.isCorrect;
    final selectedIdx = widget.qr.selectedIndex;
    final correctIdx = q.correctIndex;
    final borderColor = isCorrect ? AppTheme.success : AppTheme.error;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor.withOpacity(0.5),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header câu hỏi ────────────────────────────────
          InkWell(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Số thứ tự + badge đúng/sai
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: borderColor.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${widget.number}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: borderColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      q.text,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Icon kết quả
                  Icon(
                    isCorrect ? Icons.check_circle : Icons.cancel,
                    color: borderColor,
                    size: 22,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.black38,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          // ── Danh sách đáp án (khi mở rộng) ───────────────
          if (_expanded) ...[
            const Divider(height: 1, indent: 14, endIndent: 14),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
              child: Column(
                children: List.generate(q.options.length, (i) {
                  final isUserChoice = i == selectedIdx;
                  final isCorrectAnswer = i == correctIdx;

                  Color? bgColor;
                  Color? textColor;
                  IconData? trailingIcon;
                  Color? iconColor;

                  if (isCorrectAnswer) {
                    bgColor = AppTheme.success.withOpacity(0.1);
                    textColor = AppTheme.success;
                    trailingIcon = Icons.check_circle;
                    iconColor = AppTheme.success;
                  } else if (isUserChoice && !isCorrect) {
                    bgColor = AppTheme.error.withOpacity(0.1);
                    textColor = AppTheme.error;
                    trailingIcon = Icons.cancel;
                    iconColor = AppTheme.error;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: bgColor ?? Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: bgColor != null
                            ? (isCorrectAnswer
                                ? AppTheme.success.withOpacity(0.4)
                                : AppTheme.error.withOpacity(0.4))
                            : Colors.grey.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Label A/B/C/D
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: bgColor != null
                                ? (textColor ?? Colors.grey).withOpacity(0.15)
                                : Colors.grey.shade200,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              String.fromCharCode(65 + i), // A, B, C, D
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: textColor ?? Colors.black54,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            q.options[i],
                            style: TextStyle(
                              fontSize: 13,
                              color: textColor ?? Colors.black87,
                              fontWeight: (isCorrectAnswer || isUserChoice)
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        if (trailingIcon != null)
                          Icon(trailingIcon, color: iconColor, size: 18),
                      ],
                    ),
                  );
                }),
              ),
            ),

            // Ghi chú nếu người dùng không chọn
            if (selectedIdx == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        size: 14, color: Colors.orange.shade600),
                    const SizedBox(width: 4),
                    Text(
                      'Bạn chưa trả lời câu này',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange.shade700,
                          fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),

            // Giải thích (nếu có)
            if (q.explanation != null && q.explanation!.isNotEmpty)
              Container(
                margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF8E1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.warning.withOpacity(0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.lightbulb_outline,
                        size: 16, color: AppTheme.warning),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        q.explanation!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF5D4037),
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════
//  Widget: Stat row (giữ nguyên từ bản cũ)
// ════════════════════════════════════════════════════════════
class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 15, color: Colors.black54)),
          Text(value,
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
