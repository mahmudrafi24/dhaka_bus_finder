import 'package:local_bus_finder/models/bus_route.dart';

enum Direction { forward, returning }

class RouteMatch {
  final BusRoute route;
  final Direction direction;
  final int fromIndex;
  final int toIndex;
  final int matchScore;
  final List<String> stopsInBetween;

  RouteMatch({
    required this.route,
    required this.direction,
    required this.fromIndex,
    required this.toIndex,
    required this.matchScore,
    required this.stopsInBetween,
  });
}

class RouteMatcher {
  static List<RouteMatch> findRoutes({
    required List<BusRoute> allRoutes,
    required String from,
    required String to,
  }) {
    final results = <RouteMatch>[];

    for (final route in allRoutes) {
      // Check FORWARD direction: stops list as-is
      final fwdMatch = _checkDirection(
        stops: route.stops,
        from: from,
        to: to,
        direction: Direction.forward,
        route: route,
      );
      if (fwdMatch != null) results.add(fwdMatch);

      // Check RETURN direction: stops reversed
      final retMatch = _checkDirection(
        stops: route.returnStops,
        from: from,
        to: to,
        direction: Direction.returning,
        route: route,
      );
      if (retMatch != null && fwdMatch == null) results.add(retMatch);
    }

    // Sort: higher score first
    results.sort((a, b) => b.matchScore.compareTo(a.matchScore));
    return results;
  }

  static RouteMatch? _checkDirection({
    required List<String> stops,
    required String from,
    required String to,
    required Direction direction,
    required BusRoute route,
  }) {
    final normalizedStops = stops.map(_normalize).toList();
    final normFrom = _normalize(from);
    final normTo = _normalize(to);

    final fromIdx = _fuzzyIndexOf(normalizedStops, normFrom);
    final toIdx = _fuzzyIndexOf(normalizedStops, normTo);

    if (fromIdx == -1 || toIdx == -1) return null;
    if (fromIdx >= toIdx) return null; // wrong direction

    final int score = normalizedStops.indexOf(normFrom) == fromIdx &&
            normalizedStops.indexOf(normTo) == toIdx
        ? 100 // exact match
        : 70; // fuzzy match

    return RouteMatch(
      route: route,
      direction: direction,
      fromIndex: fromIdx,
      toIndex: toIdx,
      matchScore: score,
      stopsInBetween: stops.sublist(fromIdx, toIdx + 1),
    );
  }

  static String _normalize(String s) =>
      s.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');

  static int _fuzzyIndexOf(List<String> stops, String query) {
    // 1. Exact
    final exact = stops.indexOf(query);
    if (exact != -1) return exact;
    // 2. Contains
    for (int i = 0; i < stops.length; i++) {
      if (stops[i].contains(query) || query.contains(stops[i])) return i;
    }
    return -1;
  }
}
