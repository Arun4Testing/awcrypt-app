import 'dart:async';

import 'package:awcrypt/features/coins/domain/entity/coin_entity.dart';
import 'package:awcrypt/features/coins/presentation/pages/coin_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../domain/usecase/get_coin_chart_usecase.dart';
import '../../domain/usecase/get_coin_details_usecase.dart';
import '../bloc/chart_bloc.dart';
import '../bloc/details_bloc.dart';
import '../widgets/coin_details_content.dart';

class CoinDetailsPage extends StatefulWidget {
  const CoinDetailsPage({
    super.key,
    required this.id,
    this.initial,
  });

  final String id;
  final Coin? initial;

  @override
  State<CoinDetailsPage> createState() => _CoinDetailsPageState();
}

class _CoinDetailsPageState extends State<CoinDetailsPage> {
  late final DetailsBloc _details = DetailsBloc(
    sl<GetCoinDetailsUseCase>(),
    widget.id,
    initial: widget.initial,
  );

  late final ChartBloc _chart = ChartBloc(
    sl<GetCoinChartUseCase>(),
    widget.id,
  );

  @override
  void initState() {
    super.initState();
    _details.add(const DetailsLoadRequested());
    _chart.add(const ChartLoadRequested());
  }

  Future<void> _refresh() {
    final detailsDone = Completer<void>();
    final chartDone = Completer<void>();

    _details.add(DetailsLoadRequested(completer: detailsDone));
    _chart.add(ChartLoadRequested(completer: chartDone));

    return Future.wait([
      detailsDone.future,
      chartDone.future,
    ]);
  }

  @override
  void dispose() {
    _details.close();
    _chart.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _details),
        BlocProvider.value(value: _chart),
      ],
      child: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Background image: full screen, behind everything.
            Positioned.fill(
              child: Image.asset(
                'assets/images/background.png',
                fit: BoxFit.cover,
              ),
            ),
        
            Scaffold(
              backgroundColor: Colors.transparent, // no scaffold color
              appBar: AppBar(
                backgroundColor: Colors.transparent, // let the image show through
                title: BlocBuilder<DetailsBloc, DetailsState>(
                  builder: (_, state) => Text(
                    state is DetailsLoaded ? state.coin.name : 'Coin details',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                actions: [
                  BlocBuilder<DetailsBloc, DetailsState>(
                    builder: (_, state) => state is DetailsLoaded
                        ? StarButton(coin: state.coin)
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 6),
                ],
              ),
           
              body: CoinDetailsContent(onRefresh: _refresh),
            ),
          ],
        ),
      ),
    );
  }
}