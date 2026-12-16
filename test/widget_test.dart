import 'package:campus_places/models/place.dart';
import 'package:campus_places/screens/place_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const Place _basePlace = Place(
  id: 1,
  name: 'KICT Student Lounge',
  category: 'Study Areas',
  building: 'KICT',
  location: 'Level 1',
  rating: 4.5,
  notes: 'Power sockets near the windows.',
);

Widget _detail(Place place) {
  return MaterialApp(
    home: PlaceDetailScreen(
      place: place,
      onToggleFavourite: () {},
      onEdit: () {},
      onDeleteConfirmed: () {},
      onImagesChanged: (_) async {},
    ),
  );
}

void main() {
  group('Place imagePaths', () {
    test('old saved entries without imagePaths decode to an empty list', () {
      const String legacyJson =
          '[{"id":1,"name":"Library","category":"Study Areas","building":"Library",'
          '"location":"Core","rating":4.7,"notes":"","isFavourite":true}]';

      final List<Place> places = Place.decodeList(legacyJson);

      expect(places.single.imagePaths, isEmpty);
      expect(places.single.isFavourite, isTrue);
    });

    test('imagePaths survive an encode/decode round trip', () {
      final Place withPhotos = _basePlace.copyWith(
        imagePaths: <String>['place_images/a.jpg', 'place_images/b.png'],
      );

      final Place decoded =
          Place.decodeList(Place.encodeList(<Place>[withPhotos])).single;

      expect(decoded.imagePaths, <String>['place_images/a.jpg', 'place_images/b.png']);
    });

    test('copyWith without imagePaths keeps existing photos', () {
      final Place withPhotos =
          _basePlace.copyWith(imagePaths: <String>['place_images/a.jpg']);

      expect(withPhotos.copyWith(isFavourite: true).imagePaths,
          <String>['place_images/a.jpg']);
    });
  });

  group('PlaceDetailScreen photos', () {
    testWidgets('shows the empty state and Add Photo button', (WidgetTester tester) async {
      await tester.pumpWidget(_detail(_basePlace));

      expect(find.text('Add Photo'), findsOneWidget);
      expect(find.text('No photos yet'), findsOneWidget);
    });

    testWidgets('Add Photo offers gallery and camera', (WidgetTester tester) async {
      await tester.pumpWidget(_detail(_basePlace));

      await tester.tap(find.text('Add Photo'));
      await tester.pumpAndSettle();

      expect(find.text('Choose from Gallery'), findsOneWidget);
      expect(find.text('Take a Photo'), findsOneWidget);
    });
  });
}
