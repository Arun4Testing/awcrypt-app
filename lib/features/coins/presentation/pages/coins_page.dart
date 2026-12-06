import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/di/injection.dart';
import '../bloc/coins_bloc.dart';
import '../widgets/coins_controls.dart';
import '../widgets/coins_content.dart';

class CoinsPage extends StatefulWidget {
  const CoinsPage({super.key, required this.active});

  final bool active;

  @override
  State<CoinsPage> createState() => _CoinsPageState();
}

class _CoinsPageState extends State<CoinsPage> with WidgetsBindingObserver {
  late final _bloc = sl<CoinsBloc>();
  final _search = TextEditingController();
  final _scroll = ScrollController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scroll.addListener(_onScroll);
    _bloc.add(const CoinsLoadRequested());

    _timer = Timer.periodic(AppConstants.refreshInterval, (_) {
      if (mounted && widget.active) {
        _bloc.add(const CoinsRefreshRequested());
      }
    });
  }

  void _onScroll() {
    if (_scroll.hasClients && _scroll.position.extentAfter < 700) {
      _bloc.add(const CoinsLoadMoreRequested());
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.active) {
      _bloc.add(const CoinsRefreshIfStaleRequested());
    }
  }

  Future<void> _refresh() {
    final completer = Completer<void>();
    _bloc.add(CoinsRefreshRequested(completer: completer));
    return completer.future;
  }

  void _clearFilters() {
    _search.clear();
    _bloc.add(const CoinsFiltersCleared());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _scroll
      ..removeListener(_onScroll)
      ..dispose();
    _search.dispose();
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _bloc,
      child: Column(
        children: [
          CoinsControls(search: _search),
          Expanded(
            child: CoinsContent(
              scrollController: _scroll,
              onRefresh: _refresh,
              onClear: _clearFilters,
            ),
          ),
        ],
      ),
    );
  }
}
