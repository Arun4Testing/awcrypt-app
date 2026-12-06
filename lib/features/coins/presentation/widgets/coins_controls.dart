import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/coins_bloc.dart';
import '../../domain/entity/coins_query_entity.dart';

const _sortLabels = {
  'name': 'Name',
  'price': 'Price',
  'volume': 'Volume',
  'change_24h': '24h change',
};

const _filterLabels = {
  'all': 'All',
  'gainers': 'Gainers',
  'losers': 'Losers',
  'watchlisted': 'Watchlisted',
};

class CoinsControls extends StatelessWidget {
  const CoinsControls({super.key, required this.search});

  final TextEditingController search;

  void _openSort(BuildContext context, CoinsQuery query) {
    final bloc = context.read<CoinsBloc>();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Sort by',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            ..._sortLabels.entries.map((entry) {
              final selected = query.sort == entry.key;

              return ListTile(
                title: Text(
                  entry.value,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
                trailing: selected ? const Icon(Icons.check_rounded) : null,
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.pop(context);
                  bloc.add(CoinsSortChanged(entry.key));
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bloc = context.read<CoinsBloc>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        children: [
          // Search
          Container(
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: cs.onSurface, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: cs.onSurface,
                  offset: const Offset(2, 3),
                ),
              ],
            ),
            child: ValueListenableBuilder<TextEditingValue>(
              valueListenable: search,
              builder: (_, value, __) => TextField(
                controller: search,
                onChanged: (v) => bloc.add(CoinsSearchChanged(v)),
                textInputAction: TextInputAction.search,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
                decoration: InputDecoration(
                  hintText: 'Search coins',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: value.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            search.clear();
                            bloc.add(const CoinsSearchChanged(''));
                          },
                        ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Filters and sorting
          BlocBuilder<CoinsBloc, CoinsState>(
            buildWhen: (a, b) => a.query != b.query,
            builder: (context, state) {
              final query = state.query;

              return Column(
                children: [
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      children: _filterLabels.entries.map((entry) {
                        return _FilterPill(
                          label: entry.value,
                          selected: query.filter == entry.key,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            bloc.add(CoinsFilterChanged(entry.key));
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => _openSort(context, query),
                          child: Row(
                            children: [
                              const Icon(Icons.swap_vert_rounded),
                              const SizedBox(width: 6),
                              Text(
                                (_sortLabels[query.sort] ?? '').toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              const Icon(Icons.expand_more_rounded),
                            ],
                          ),
                        ),
                        const Spacer(),
                        _OrderButton(
                          descending: query.order == 'desc',
                          onTap: () {
                            HapticFeedback.selectionClick();
                            bloc.add(const CoinsOrderToggled());
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          Divider(height: 1, thickness: 1, color: cs.onSurface),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: selected ? cs.inverseSurface : cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: cs.onSurface, width: 1.5),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: cs.secondary,
                      offset: const Offset(1.5, 2),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? cs.onInverseSurface : cs.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderButton extends StatelessWidget {
  const _OrderButton({
    required this.descending,
    required this.onTap,
  });

  final bool descending;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: cs.secondary,
          shape: BoxShape.circle,
          border: Border.all(color: cs.onSurface, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: cs.onSurface,
              offset: const Offset(1.5, 2),
            ),
          ],
        ),
        child: AnimatedRotation(
          turns: descending ? 0 : 0.5,
          duration: const Duration(milliseconds: 250),
          child: Icon(
            Icons.arrow_downward_rounded,
            size: 18,
            color: cs.onSecondary,
          ),
        ),
      ),
    );
  }
}
