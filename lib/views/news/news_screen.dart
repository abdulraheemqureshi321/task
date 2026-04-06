import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:task/controllers/auth_block/auth_block.dart';
import 'package:task/controllers/auth_block/auth_event.dart';
import 'package:task/controllers/news_block/news_block.dart';
import 'package:task/controllers/news_block/news_event.dart';
import 'package:task/controllers/news_block/news_state.dart';
import 'package:task/controllers/summary_block/summary_block.dart';
import 'package:task/controllers/summary_block/summary_event.dart';
import 'package:task/controllers/summary_block/summary_state.dart';
import '../../models/article_model.dart';
import '../../services/auth_service.dart';
import '../../utils/app_theme.dart';
import '../../utils/responsive.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});
  @override State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final _categories = ['general','technology','business','sports','health','entertainment'];
  String    _selectedCat  = 'general';
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    context.read<NewsBloc>().add(FetchByCategory(_selectedCat));
  }

  void _onCategoryTap(String cat) {
    setState(() { _selectedCat = cat; _selectedDate = null; });
    context.read<NewsBloc>().add(FetchByCategory(cat));
  }

  Future<void> _pickDate() async {
    final r = R(context);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(colorScheme: const ColorScheme.dark(primary: AppColors.primary)),
        child: child!,
      ),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
      context.read<NewsBloc>().add(FetchByDate(_selectedCat, picked));
    }
  }

  void _clearDate() {
    setState(() => _selectedDate = null);
    context.read<NewsBloc>().add(FetchByCategory(_selectedCat));
  }

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('News Feed',
          style: TextStyle(color: AppColors.textPrimary, fontSize: r.fs(18, tablet: 20), fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.textSecondary),
            tooltip: 'Logout',
            onPressed: () => context.read<AuthBloc>().add(LogoutRequested()),
          ),
        ],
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
                final selected = cat == _selectedCat;
                return GestureDetector(
                  onTap: () => _onCategoryTap(cat),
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
                    _selectedDate == null ? 'Filter by Date' : DateFormat('MMM dd, yyyy').format(_selectedDate!),
                    style: TextStyle(color: AppColors.primary, fontSize: r.fs(13, tablet: 14)),
                  ),
                ),
                if (_selectedDate != null)
                  GestureDetector(
                    onTap: _clearDate,
                    child: const Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 18),
                  ),
              ],
            ),
          ),

          // ── Articles ──────────────────────────────
          Expanded(
            child: BlocBuilder<NewsBloc, NewsState>(
              builder: (_, state) {
                if (state is NewsLoading) {
                  return const Center(child: CircularProgressIndicator(color: AppColors.primary));
                }
                if (state is NewsError) {
                  return _ErrorWidget(message: state.message);
                }
                if (state is NewsLoaded) {
                  if (state.articles.isEmpty) {
                    return const _EmptyWidget(message: 'No articles found for this filter.');
                  }
                  // Grid on tablet / desktop
                  if (r.gridCols > 1) {
                    return GridView.builder(
                      padding: EdgeInsets.all(r.sm),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: r.gridCols,
                        crossAxisSpacing: r.sm,
                        mainAxisSpacing:  r.sm,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: state.articles.length,
                      itemBuilder: (_, i) => _ArticleCard(article: state.articles[i]),
                    );
                  }
                  return ListView.builder(
                    padding: EdgeInsets.all(r.sm),
                    itemCount: state.articles.length,
                    itemBuilder: (_, i) => _ArticleCard(article: state.articles[i]),
                  );
                }
                return const _EmptyWidget(message: 'Select a category to load news.');
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Article card ──────────────────────────────
class _ArticleCard extends StatefulWidget {
  final ArticleModel article;
  const _ArticleCard({required this.article});
  @override State<_ArticleCard> createState() => _ArticleCardState();
}

class _ArticleCardState extends State<_ArticleCard> {
  bool _busy = false;
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final r = R(context);
    return BlocListener<SummaryBloc, SummaryState>(
      listener: (_, state) {
        if (state is SummarySaved) {
          setState(() { _busy = false; _done = true; });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅  Summary saved!'), backgroundColor: AppColors.success));
        }
        if (state is SummaryError) {
          setState(() => _busy = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: AppColors.error));
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: r.sm),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(r.radius),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            if (widget.article.urlToImage.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(r.radius)),
                child: Image.network(
                  widget.article.urlToImage,
                  height: r.imageH, width: double.infinity, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                  loadingBuilder: (_, child, progress) =>
                    progress == null ? child
                      : SizedBox(height: 120, child: const Center(
                          child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2))),
                ),
              ),

            Padding(
              padding: EdgeInsets.all(r.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category badge
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: r.xs * 1.2, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primaryDim,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(widget.article.category.toUpperCase(),
                      style: TextStyle(color: AppColors.primary, fontSize: r.fs(10, tablet: 11), fontWeight: FontWeight.bold, letterSpacing: 0.6)),
                  ),
                  SizedBox(height: r.xs),

                  // Title
                  Text(widget.article.title,
                    style: TextStyle(color: AppColors.textPrimary, fontSize: r.fs(14, tablet: 15), fontWeight: FontWeight.bold, height: 1.4),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
                  SizedBox(height: r.xs),

                  // Description
                  Text(widget.article.description,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: r.fs(12, tablet: 13), height: 1.5),
                    maxLines: 3, overflow: TextOverflow.ellipsis),
                  SizedBox(height: r.sm),

                  // Summarize button
                  SizedBox(
                    width: double.infinity, height: r.buttonH,
                    child: ElevatedButton.icon(
                      onPressed: _busy || _done ? null : () {
                        final uid = AuthService().currentUser?.uid ?? '';
                        setState(() => _busy = true);
                        context.read<SummaryBloc>().add(SummarizeArticle(widget.article, uid));
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _done ? AppColors.success : AppColors.primary,
                        disabledBackgroundColor: _done ? AppColors.success : AppColors.border,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.radius * 0.7)),
                        elevation: 0,
                      ),
                      icon: _busy
                        ? SizedBox(width: 16, height: 16,
                            child: const CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Icon(_done ? Icons.check_rounded : Icons.auto_awesome_rounded,
                            size: r.fs(15, tablet: 16), color: Colors.white),
                      label: Text(
                        _done ? 'Saved!' : _busy ? 'Summarizing...' : 'Summarize & Save',
                        style: TextStyle(fontSize: r.fs(13, tablet: 14), fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────
class _ErrorWidget extends StatelessWidget {
  final String message;
  const _ErrorWidget({required this.message});
  @override
  Widget build(BuildContext context) {
    final r = R(context);
    return Center(child: Padding(
      padding: EdgeInsets.all(r.md),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.wifi_off_rounded, color: AppColors.error, size: 40),
        SizedBox(height: r.sm),
        Text(message, style: TextStyle(color: AppColors.textSecondary, fontSize: r.fs(13, tablet: 14)), textAlign: TextAlign.center),
      ]),
    ));
  }
}

class _EmptyWidget extends StatelessWidget {
  final String message;
  const _EmptyWidget({required this.message});
  @override
  Widget build(BuildContext context) {
    final r = R(context);
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.article_outlined, color: AppColors.textSecondary, size: 48),
      SizedBox(height: r.sm),
      Text(message, style: TextStyle(color: AppColors.textSecondary, fontSize: r.fs(13, tablet: 14))),
    ]));
  }
}