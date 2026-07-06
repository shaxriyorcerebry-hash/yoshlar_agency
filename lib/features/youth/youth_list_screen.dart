import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/error_handler.dart';
import '../../shared/widgets/ui_kit.dart';
import 'models/youth_model.dart';
import 'providers/youth_provider.dart';

// Youth status → rang xaritasi (holat pill uchun)
Color _youthStatusColor(YouthStatus s) => switch (s) {
      YouthStatus.active => AppColors.success,
      YouthStatus.graduated => const Color(0xFF3B82F6),
      YouthStatus.removed => AppColors.error,
    };

class YouthListScreen extends ConsumerStatefulWidget {
  final String? initialFilter;
  const YouthListScreen({super.key, this.initialFilter});

  @override
  ConsumerState<YouthListScreen> createState() => _YouthListScreenState();
}

class _YouthListScreenState extends ConsumerState<YouthListScreen> {
  String _search = '';
  YouthStatus? _filter;
  bool _unseenOnly = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    if (widget.initialFilter == 'unseen') _unseenOnly = true;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _search = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(l10nProvider);
    final asyncYouths = ref.watch(youthListProvider);
    final scheme = Theme.of(context).colorScheme;
    final allYouths = asyncYouths.valueOrNull ?? const <YouthModel>[];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        titleSpacing: 16,
        toolbarHeight: 64,
        title: Row(
          children: [
            Text(
              l10n.navYouth,
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(width: 10),
            CountPill(count: allYouths.length, unit: l10n.countUnit),
          ],
        ),
      ),
      body: Column(
        children: [
          _SearchBar(
            hintText: l10n.searchYouthHint,
            onChanged: _onSearchChanged,
          ),
          _FilterChips(
            youths: allYouths,
            selected: _filter,
            unseenOnly: _unseenOnly,
            onSelected: (s) => setState(() {
              _filter = s;
              _unseenOnly = false;
            }),
            onUnseenSelected: () => setState(() {
              _unseenOnly = !_unseenOnly;
              if (_unseenOnly) _filter = null;
            }),
            l10n: l10n,
          ),
          Expanded(
            child: asyncYouths.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (e, _) => _ErrorView(
                error: e,
                onRetry: () =>
                    ref.read(youthNotifierProvider.notifier).refresh(),
              ),
              data: (youths) {
                final filtered = youths.where((y) {
                  final matchSearch = _search.isEmpty ||
                      y.fullName
                          .toLowerCase()
                          .contains(_search.toLowerCase()) ||
                      y.phone.contains(_search);
                  final matchFilter = _unseenOnly
                      ? y.isUnseen
                      : (_filter == null || y.status == _filter);
                  return matchSearch && matchFilter;
                }).toList();

                Future<void> onRefresh() =>
                    ref.read(youthNotifierProvider.notifier).refresh();

                if (filtered.isEmpty) {
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: onRefresh,
                    child: ListView(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.5,
                          child: Center(
                            child: Text(
                              l10n.nothingFound,
                              style: GoogleFonts.inter(
                                  color: scheme.onSurfaceVariant),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: onRefresh,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _YouthCard(youth: filtered[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  const _SearchBar({required this.hintText, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surface,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        onChanged: onChanged,
        style: GoogleFonts.inter(fontSize: 14, color: scheme.onSurface),
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: Icon(Icons.search,
              size: 18, color: scheme.onSurfaceVariant),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                BorderSide(color: Theme.of(context).dividerColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                BorderSide(color: Theme.of(context).dividerColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide:
                const BorderSide(color: AppColors.primary, width: 2),
          ),
          filled: true,
          fillColor: Theme.of(context).scaffoldBackgroundColor,
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final List<YouthModel> youths;
  final YouthStatus? selected;
  final bool unseenOnly;
  final ValueChanged<YouthStatus?> onSelected;
  final VoidCallback onUnseenSelected;
  final AppStrings l10n;

  const _FilterChips({
    required this.youths,
    required this.selected,
    required this.unseenOnly,
    required this.onSelected,
    required this.onUnseenSelected,
    required this.l10n,
  });

  int _count(YouthStatus? s) =>
      s == null ? youths.length : youths.where((y) => y.status == s).length;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final statusFilters = <(String, YouthStatus?, Color)>[
      (l10n.all, null, AppColors.primary),
      (l10n.filterActive, YouthStatus.active, AppColors.success),
      (l10n.filterGraduated, YouthStatus.graduated, const Color(0xFF3B82F6)),
      (l10n.filterRemoved, YouthStatus.removed, AppColors.error),
    ];

    return Container(
      color: scheme.surface,
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ...statusFilters.map((f) {
              final isSelected = !unseenOnly && selected == f.$2;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterPill(
                  label: f.$1,
                  count: _count(f.$2),
                  selected: isSelected,
                  color: f.$3,
                  onTap: () => onSelected(f.$2),
                ),
              );
            }),
            FilterPill(
              label: l10n.filterUnseen,
              count: youths.where((y) => y.isUnseen).length,
              selected: unseenOnly,
              color: AppColors.warning,
              onTap: onUnseenSelected,
            ),
          ],
        ),
      ),
    );
  }
}

class _YouthCard extends StatelessWidget {
  final YouthModel youth;
  const _YouthCard({required this.youth});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => context.go('/home/youth/${youth.id}'),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Theme.of(context).dividerColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InitialsAvatar(initials: youth.initials, size: 52),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      youth.fullName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                StatusPill(
                  label: youth.status.label,
                  color: _youthStatusColor(youth.status),
                ),
              ],
            ),
            const SizedBox(height: 12),
            InfoChipRow(
              badge: youth.categoryNumber,
              text: youth.categoryLabel.isEmpty
                  ? youth.category
                  : youth.categoryLabel,
              showChevron: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends ConsumerWidget {
  final Object error;
  final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = ref.watch(l10nProvider);
    final msg = handleError(error).message;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded,
                size: 48, color: scheme.onSurfaceVariant),
            const SizedBox(height: 16),
            Text(
              msg,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l10n.retry),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

