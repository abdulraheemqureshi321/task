import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:task/controllers/summary_block/summary_block.dart';
import 'package:task/controllers/summary_block/summary_event.dart';
import 'package:task/controllers/summary_block/summary_state.dart';
import '../../models/summary_model.dart';
import '../../services/auth_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/responsive.dart';

class SummariesScreen extends StatefulWidget {
  const SummariesScreen({super.key});
  @override State<SummariesScreen> createState() => _SummariesScreenState();
}

class _SummariesScreenState extends State<SummariesScreen> {
  final _categories = ['All','general','technology','business','sports','health','entertainment'];
  String    _filterCat  = 'All';
  DateTime? _filterDate;

  String get _uid => AuthService().currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    context.read<SummaryBloc>().add(
      LoadSummaries(_uid, filterCategory: _filterCat, filterDate: _filterDate));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(colorScheme: const ColorScheme.dark(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _filterDate = picked);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface, elevation: 0,
        title: Text('My Summaries',
          style: TextStyle(color: AppColors.textPrimary, fontSize: r.fs(18, tablet: 20), fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // ── Category chips ────────────────────────
          SizedBox(
            height: r.filterBarH,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: r.sm, vertical: r.xs),
              itemCount: _categories.length,
              itemBuilder: (_, i) {
                final cat      = _categories[i];
                final selected = cat == _filterCat;
                return GestureDetector(
                  onTap: () { setState(() => _filterCat = cat); _load(); },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: EdgeInsets.only(right: r.xs),
                    padding: EdgeInsets.symmetric(horizontal: r.md, vertical: 6),
                    decoration: BoxDecoration(
                      color:  selected ? AppColors.primary : AppColors.card,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: 0.8),
                    ),
                    child: Text(
                      cat[0].toUpperCase() + cat.substring(1),
                      style: TextStyle(
                        color: selected ? Colors.white : AppColors.textSecondary,
                        fontSize: r.fs(12, tablet: 13),
                        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // ── Date filter row ───────────────────────
          Padding(
            padding: EdgeInsets.symmetric(horizontal: r.sm),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_month_rounded, color: AppColors.primary, size: 18),
                  label: Text(
                    _filterDate == null ? 'Filter by Date' : DateFormat('MMM dd, yyyy').format(_filterDate!),
                    style: TextStyle(color: AppColors.primary, fontSize: r.fs(13, tablet: 14)),
                  ),
                ),
                if (_filterDate != null)
                  GestureDetector(
                    onTap: () { setState(() => _filterDate = null); _load(); },
                    child: const Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 18),
                  ),
              ],
            ),
          ),

          // ── Summaries ─────────────────────────────
          Expanded(
            child: BlocBuilder<SummaryBloc, SummaryState>(
              builder: (_, state) {
                if (state is SummaryLoading) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                }
                if (state is SummaryError) {
                  return Center(child: Text(state.message,
                    style: TextStyle(color: AppColors.error, fontSize: r.fs(13, tablet: 14))));
                }
                if (state is SummariesLoaded) {
                  if (state.summaries.isEmpty) {
                    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.summarize_outlined, color: AppColors.textSecondary, size: 52),
                      SizedBox(height: r.sm),
                      Text('No summaries yet', style: TextStyle(color: AppColors.textSecondary, fontSize: r.fs(14, tablet: 15))),
                      SizedBox(height: r.xs),
                      Text('Go to News and tap "Summarize & Save"',
                        style: TextStyle(color: AppColors.textSecondary.withOpacity(0.6), fontSize: r.fs(12, tablet: 13))),
                    ]));
                  }
                  if (r.gridCols > 1) {
                    return GridView.builder(
                      padding: EdgeInsets.all(r.sm),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: r.gridCols,
                        crossAxisSpacing: r.sm, mainAxisSpacing: r.sm,
                        childAspectRatio: 1.05,
                      ),
                      itemCount: state.summaries.length,
                      itemBuilder: (_, i) => _SummaryCard(summary: state.summaries[i]),
                    );
                  }
                  return ListView.builder(
                    padding: EdgeInsets.all(r.sm),
                    itemCount: state.summaries.length,
                    itemBuilder: (_, i) => _SummaryCard(summary: state.summaries[i]),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Summary card ──────────────────────────────
class _SummaryCard extends StatelessWidget {
  final SummaryModel summary;
  const _SummaryCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    return Container(
      margin: EdgeInsets.only(bottom: r.sm),
      padding: EdgeInsets.all(r.sm),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(r.radius),
        border: Border.all(color: AppColors.primaryDim, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category + date row
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: r.xs * 1.2, vertical: 3),
                decoration: BoxDecoration(color: AppColors.primaryDim, borderRadius: BorderRadius.circular(6)),
                child: Text(summary.category.toUpperCase(),
                  style: TextStyle(color: AppColors.primary, fontSize: r.fs(10, tablet: 11), fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              ),
              const Spacer(),
              Icon(Icons.access_time_rounded, color: AppColors.textSecondary, size: r.fs(12, tablet: 13)),
              SizedBox(width: 4),
              Text(DateFormat('MMM dd, yyyy').format(summary.createdAt),
                style: TextStyle(color: AppColors.textSecondary, fontSize: r.fs(11, tablet: 12))),
            ],
          ),
          SizedBox(height: r.xs),

          // Title
          Text(summary.title,
            style: TextStyle(color: AppColors.textPrimary, fontSize: r.fs(14, tablet: 15), fontWeight: FontWeight.bold, height: 1.4),
            maxLines: 2, overflow: TextOverflow.ellipsis),
          SizedBox(height: r.xs),

          Divider(color: AppColors.border, height: r.sm),

          // Summary body
          Text(summary.summary,
            style: TextStyle(color: AppColors.textSecondary, fontSize: r.fs(13, tablet: 14), height: 1.6)),
        ],
      ),
    );
  }
}