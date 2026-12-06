import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../bloc/market_stats_bloc.dart';
import '../widgets/market_stats_content.dart';

class MarketStatsPage extends StatefulWidget {
  const MarketStatsPage({super.key, required this.active});

  final bool active;

  @override
  State<MarketStatsPage> createState() => _MarketStatsPageState();
}

class _MarketStatsPageState extends State<MarketStatsPage> {
  late final _bloc = sl<MarketStatsBloc>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load({bool refresh = false}) {
    _bloc.add(MarketStatsLoadRequested(refresh: refresh));
  }

  @override
  void didUpdateWidget(covariant MarketStatsPage old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _load(refresh: true);
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: const MarketStatsContent(),
    );
  }
}
