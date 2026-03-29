import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_bus_finder/core/utils/app_logger.dart';
import 'package:local_bus_finder/core/utils/route_matcher.dart';
import 'package:local_bus_finder/features/auth/providers/auth_provider.dart';
import 'package:local_bus_finder/features/search/data/route_repository.dart';
import 'package:local_bus_finder/models/bus_route.dart';

final routeRepositoryProvider =
    Provider<RouteRepository>((ref) => RouteRepository());

final allStopsProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(routeRepositoryProvider).getAllStops();
});

final allRoutesProvider = FutureProvider<List<BusRoute>>((ref) {
  return ref.watch(routeRepositoryProvider).getAllRoutes();
});

enum SearchStatus { initial, loading, success, noResults, error }

class SearchState {
  final SearchStatus status;
  final List<RouteMatch> results;
  final String lastFrom;
  final String lastTo;
  final String? errorMessage;

  SearchState({
    this.status = SearchStatus.initial,
    this.results = const [],
    this.lastFrom = '',
    this.lastTo = '',
    this.errorMessage,
  });

  SearchState copyWith({
    SearchStatus? status,
    List<RouteMatch>? results,
    String? lastFrom,
    String? lastTo,
    String? errorMessage,
  }) {
    return SearchState(
      status: status ?? this.status,
      results: results ?? this.results,
      lastFrom: lastFrom ?? this.lastFrom,
      lastTo: lastTo ?? this.lastTo,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class SearchNotifier extends StateNotifier<SearchState> {
  final Ref ref;
  SearchNotifier(this.ref) : super(SearchState());

  Future<void> search({required String from, required String to}) async {
    AppLogger.search('Search started', data: {'from': from, 'to': to});
    state = state.copyWith(status: SearchStatus.loading);
    try {
      final routes = await ref.read(routeRepositoryProvider).getAllRoutes();
      AppLogger.search('Routes fetched for matching', data: {'totalRoutes': routes.length});
      final matches =
          RouteMatcher.findRoutes(allRoutes: routes, from: from, to: to);
      final newStatus = matches.isEmpty ? SearchStatus.noResults : SearchStatus.success;
      AppLogger.search('Search completed', data: {
        'from': from,
        'to': to,
        'matchCount': matches.length,
        'status': newStatus.name,
      });
      state = state.copyWith(
        status: newStatus,
        results: matches,
        lastFrom: from,
        lastTo: to,
      );
      await ref.read(authRepositoryProvider).saveSearch(from: from, to: to);
    } catch (e, st) {
      AppLogger.error('Search FAILED', error: e, stackTrace: st, data: {'from': from, 'to': to});
      state = state.copyWith(
        status: SearchStatus.error,
        errorMessage: e.toString(),
      );
    }
  }

  void reset() {
    AppLogger.search('Search state reset');
    state = SearchState();
  }
}

final searchProvider =
    StateNotifierProvider<SearchNotifier, SearchState>((ref) {
  return SearchNotifier(ref);
});
