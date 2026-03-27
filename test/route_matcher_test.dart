import 'package:flutter_test/flutter_test.dart';
import 'package:local_bus_finder/core/utils/route_matcher.dart';
import 'package:local_bus_finder/models/bus_route.dart';

void main() {
  final testRoute = BusRoute(
    id: 'test1',
    busName: 'Test Bus',
    stops: ['Gabtoli', 'Mirpur 1', 'Mirpur 10', 'Farmgate', 'Gulistan'],
    startPoint: 'Gabtoli',
    endPoint: 'Gulistan',
    createdAt: DateTime.now(),
  );

  group('RouteMatcher', () {
    test('finds forward route', () {
      final results = RouteMatcher.findRoutes(
        allRoutes: [testRoute],
        from: 'Gabtoli',
        to: 'Gulistan',
      );
      expect(results.length, 1);
      expect(results.first.direction, Direction.forward);
      expect(results.first.matchScore, 100);
    });

    test('finds return route', () {
      final results = RouteMatcher.findRoutes(
        allRoutes: [testRoute],
        from: 'Gulistan',
        to: 'Gabtoli',
      );
      expect(results.length, 1);
      expect(results.first.direction, Direction.returning);
    });

    test('finds partial forward route', () {
      final results = RouteMatcher.findRoutes(
        allRoutes: [testRoute],
        from: 'Mirpur 1',
        to: 'Farmgate',
      );
      expect(results.length, 1);
      expect(results.first.stopsInBetween,
          ['Mirpur 1', 'Mirpur 10', 'Farmgate']);
    });

    test('returns empty for non-existent stops', () {
      final results = RouteMatcher.findRoutes(
        allRoutes: [testRoute],
        from: 'NonExistent',
        to: 'AlsoNot',
      );
      expect(results, isEmpty);
    });

    test('case insensitive matching', () {
      final results = RouteMatcher.findRoutes(
        allRoutes: [testRoute],
        from: 'gabtoli',
        to: 'gulistan',
      );
      expect(results.length, 1);
    });
  });
}
