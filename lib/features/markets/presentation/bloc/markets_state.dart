import 'package:equatable/equatable.dart';
import 'package:pulsetrade/features/markets/domain/entities/market_pair.dart';

enum MarketsStatus { initial, loading, loaded, error }

class MarketsState extends Equatable {
  const MarketsState({
    this.status = MarketsStatus.initial,
    this.allMarkets = const [],
    this.filteredMarkets = const [],
    this.searchQuery = '',
    this.filter = MarketFilter.all,
    this.timeframe = MarketTimeframe.h1,
    this.errorMessage,
  });

  final MarketsStatus status;
  final List<MarketPair> allMarkets;
  final List<MarketPair> filteredMarkets;
  final String searchQuery;
  final MarketFilter filter;
  final MarketTimeframe timeframe;
  final String? errorMessage;

  MarketsState copyWith({
    MarketsStatus? status,
    List<MarketPair>? allMarkets,
    List<MarketPair>? filteredMarkets,
    String? searchQuery,
    MarketFilter? filter,
    MarketTimeframe? timeframe,
    String? errorMessage,
    bool clearError = false,
  }) {
    return MarketsState(
      status: status ?? this.status,
      allMarkets: allMarkets ?? this.allMarkets,
      filteredMarkets: filteredMarkets ?? this.filteredMarkets,
      searchQuery: searchQuery ?? this.searchQuery,
      filter: filter ?? this.filter,
      timeframe: timeframe ?? this.timeframe,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        allMarkets,
        filteredMarkets,
        searchQuery,
        filter,
        timeframe,
        errorMessage,
      ];
}
