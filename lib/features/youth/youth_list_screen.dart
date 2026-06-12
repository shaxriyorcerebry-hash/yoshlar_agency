import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/status_badge.dart';
import 'models/youth_model.dart';
import 'providers/youth_provider.dart';

class YouthListScreen extends ConsumerStatefulWidget {
  const YouthListScreen({super.key});

  @override
  ConsumerState<YouthListScreen> createState() => _YouthListScreenState();
}

class _YouthListScreenState extends ConsumerState<YouthListScreen> {
  String _search = '';
  YouthStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = ref.watch(l10nProvider);
    final asyncYouths = ref.watch(youthListProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(l10n.navYouth),
        centerTitle: false,
      ),
      body: Column(
        children: [
          _SearchBar(
            hintText: l10n.searchHint,
            onChanged: (v) => setState(() => _search = v),
          ),
          _FilterChips(
            selected: _filter,
            onSelected: (s) => setState(() => _filter = s),
            l10n: l10n,
          ),
          Expanded(
            child: asyncYouths.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (e, _) => Center(
                child: Text(
                  '${l10n.errorPrefix} $e',
                  style: GoogleFonts.inter(color: scheme.onSurfaceVariant),
                ),
              ),
              data: (youths) {
                final filtered = youths.where((y) {
                  final matchSearch = _search.isEmpty ||
                      y.fullName
                          .toLowerCase()
                          .contains(_search.toLowerCase()) ||
                      y.phone.contains(_search);
                  final matchFilter =
                      _filter == null || y.status == _filter;
                  return matchSearch && matchFilter;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Text(
                      l10n.nothingFound,
                      style: GoogleFonts.inter(
                          color: scheme.onSurfaceVariant),
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _YouthCard(youth: filtered[i]),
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

class _FilterChips extends ConsumerWidget {
  final YouthStatus? selected;
  final ValueChanged<YouthStatus?> onSelected;
  final AppStrings l10n;

  const _FilterChips({
    required this.selected,
    required this.onSelected,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filters = <(String, YouthStatus?)>[
      (l10n.all, null),
      (l10n.filterActive, YouthStatus.active),
      (l10n.filterGraduated, YouthStatus.graduated),
      (l10n.filterRemoved, YouthStatus.removed),
    ];

    return Container(
      color: scheme.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((f) {
            final isSelected = selected == f.$2;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(f.$1),
                selected: isSelected,
                onSelected: (_) => onSelected(f.$2),
                selectedColor: isDark
                    ? AppColors.primary.withValues(alpha: 0.2)
                    : const Color(0xFFF0FDF9),
                labelStyle: GoogleFonts.inter(
                  fontSize: 13,
                  color: isSelected
                      ? AppColors.primary
                      : scheme.onSurfaceVariant,
                  fontWeight: isSelected
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
                side: BorderSide(
                  color: isSelected
                      ? AppColors.primary
                      : Theme.of(context).dividerColor,
                ),
                backgroundColor: scheme.surface,
              ),
            );
          }).toList(),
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).dividerColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withValues(alpha: isDark ? 0.25 : 0.06),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          children: [
            _InitialsAvatar(initials: youth.initials),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    youth.fullName,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    youth.district,
                    style: GoogleFonts.inter(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.phone_outlined,
                          size: 12, color: scheme.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text(
                        youth.phone,
                        style: GoogleFonts.inter(
                            fontSize: 12,
                            color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusBadge.youth(youth.status),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: Theme.of(context).dividerColor),
                  ),
                  child: Text(
                    youth.category,
                    style: GoogleFonts.inter(
                        fontSize: 11,
                        color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  final String initials;
  const _InitialsAvatar({required this.initials});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
          color: AppColors.avatarBg, shape: BoxShape.circle),
      child: Center(
        child: Text(
          initials,
          style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
