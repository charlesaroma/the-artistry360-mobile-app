// ─── Films Filter Bar ─────────────────────────────────────────────
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'package:artistry360_stream/domain/models/taxonomy.dart';
import 'package:artistry360_stream/domain/use_cases/browse_films.dart';
import 'package:artistry360_stream/ui/core/themes/tokens.dart';
import 'package:artistry360_stream/ui/core/themes/typography.dart';
import 'package:artistry360_stream/ui/core/ui/app_button.dart';
import 'package:artistry360_stream/ui/core/ui/app_chip.dart';
import 'package:artistry360_stream/ui/core/ui/app_sheet.dart';

/// The pinned glass bar on Films: type tabs, then Genre, Access and Sort,
/// then the active filters as removable chips with Clear all.
class FilmsFilterBar extends SliverPersistentHeaderDelegate {
  FilmsFilterBar({required this.filter, required this.genres, required this.onChange});

  final FilmFilter filter;
  final List<Tag> genres;
  final ValueChanged<FilmFilter> onChange;

  static const _row = 52.0;
  double get _height => _row * (filter.isFiltered ? 3 : 2) + AppSpace.sm;

  @override
  double get minExtent => _height;
  @override
  double get maxExtent => _height;

  @override
  bool shouldRebuild(FilmsFilterBar old) => old.filter != filter || old.genres != genres;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final active = [
      for (final g in genres)
        if (filter.genres.contains(g.id)) (g.name, () => onChange(filter.copyWith(genres: [...filter.genres]..remove(g.id)))),
      for (final a in filter.access) (accessLabels[a] ?? a, () => onChange(filter.copyWith(access: [...filter.access]..remove(a)))),
    ];
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: ColoredBox(
          color: AppColors.surface.withValues(alpha: 0.78),
          child: Column(children: [
            // ── Tabs ──
            _Scroller(children: [
              for (final t in filmTabs) AppChip(label: t.label, selected: t.id == filter.tab, onTap: () => onChange(FilmFilter(tab: t.id, sort: filter.sort))),
            ]),
            // ── Genre · Access · Sort ──
            _Scroller(children: [
              _MenuButton(
                label: filter.genres.isEmpty ? 'Genre' : 'Genre · ${filter.genres.length}',
                active: filter.genres.isNotEmpty,
                onTap: genres.isEmpty ? null : () => _pickMany(context, 'Genre', {for (final g in genres) g.id: g.name}, filter.genres, (v) => onChange(filter.copyWith(genres: v))),
              ),
              _MenuButton(
                label: filter.access.isEmpty ? 'Access' : 'Access · ${filter.access.length}',
                active: filter.access.isNotEmpty,
                onTap: () => _pickMany(context, 'Access', accessLabels, filter.access, (v) => onChange(filter.copyWith(access: v))),
              ),
              _MenuButton(label: filter.sort.label, icon: Icons.swap_vert_rounded, onTap: () => _pickSort(context)),
            ]),
            // ── Active filters ──
            if (filter.isFiltered)
              _Scroller(children: [
                for (final (label, remove) in active) AppChip(label: label, selected: true, onRemove: remove),
                TextButton(
                  onPressed: () => onChange(filter.cleared()),
                  style: TextButton.styleFrom(foregroundColor: AppColors.brand, minimumSize: const Size(48, 40)),
                  child: const Text('Clear all'),
                ),
              ]),
            const Divider(height: AppSpace.sm, thickness: 0.5),
          ]),
        ),
      ),
    );
  }

  Future<void> _pickSort(BuildContext context) async {
    final picked = await showAppSheet<FilmSort>(
      context,
      title: 'Sort by',
      child: ListView(shrinkWrap: true, children: [
        for (final s in FilmSort.values)
          ListTile(
            title: Text(s.label, style: AppText.body),
            trailing: s == filter.sort ? const Icon(Icons.check_rounded, color: AppColors.brand) : null,
            onTap: () => Navigator.pop(context, s),
          ),
      ]),
    );
    if (picked != null) onChange(filter.copyWith(sort: picked));
  }

  /// A sheet of checkboxes; Show applies them all at once.
  Future<void> _pickMany(BuildContext context, String title, Map<String, String> options, List<String> current, ValueChanged<List<String>> apply) async {
    final picked = await showAppSheet<List<String>>(context, title: title, child: _ManyPicker(options: options, initial: current));
    if (picked != null) apply(picked);
  }
}

class _ManyPicker extends StatefulWidget {
  const _ManyPicker({required this.options, required this.initial});
  final Map<String, String> options;
  final List<String> initial;

  @override
  State<_ManyPicker> createState() => _ManyPickerState();
}

class _ManyPickerState extends State<_ManyPicker> {
  late final _chosen = {...widget.initial};

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Flexible(
        child: ListView(shrinkWrap: true, children: [
          for (final MapEntry(key: id, value: name) in widget.options.entries)
            CheckboxListTile(
              value: _chosen.contains(id),
              title: Text(name, style: AppText.body),
              activeColor: AppColors.brand,
              checkColor: Colors.black,
              onChanged: (on) => setState(() => on! ? _chosen.add(id) : _chosen.remove(id)),
            ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.xl, AppSpace.md, AppSpace.xl, 0),
        child: Row(children: [
          TextButton(onPressed: () => setState(_chosen.clear), child: const Text('Reset')),
          const Spacer(),
          AppButton(label: 'Show', onPressed: () => Navigator.pop(context, _chosen.toList())),
        ]),
      ),
    ]);
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.label, required this.onTap, this.active = false, this.icon = Icons.expand_more_rounded});
  final String label;
  final VoidCallback? onTap;
  final bool active;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final fg = active ? AppColors.brand : AppColors.textPrimary;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.pillAll,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.only(left: 14, right: 10),
          decoration: BoxDecoration(
            borderRadius: AppRadii.pillAll,
            border: Border.all(color: active ? AppColors.brand.withValues(alpha: 0.6) : AppColors.borderSubtle),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: AppText.caption.copyWith(color: fg, fontSize: 13)),
            const SizedBox(width: 4),
            Icon(icon, size: 18, color: fg),
          ]),
        ),
      ),
    );
  }
}

/// One horizontally scrolling line of chips, 52 dp tall.
class _Scroller extends StatelessWidget {
  const _Scroller({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: FilmsFilterBar._row,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.screen, vertical: 8),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.sm),
        itemBuilder: (_, i) => Center(child: children[i]),
      ),
    );
  }
}
