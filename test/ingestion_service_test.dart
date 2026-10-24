import 'package:flutter_test/flutter_test.dart';
import 'package:harmonica_coach/services/ingestion_service.dart';

void main() {
  final service = IngestionService();

  group('extractVideoId', () {
    test('parses a standard watch URL', () {
      expect(
        service.extractVideoId('https://www.youtube.com/watch?v=dQw4w9WgXcQ'),
        'dQw4w9WgXcQ',
      );
    });

    test('parses a watch URL with extra query params', () {
      expect(
        service.extractVideoId(
          'https://www.youtube.com/watch?v=dQw4w9WgXcQ&t=30s&list=abc',
        ),
        'dQw4w9WgXcQ',
      );
    });

    test('parses a youtu.be short link', () {
      expect(
        service.extractVideoId('https://youtu.be/dQw4w9WgXcQ'),
        'dQw4w9WgXcQ',
      );
    });

    test('parses a youtu.be short link with a query string', () {
      expect(
        service.extractVideoId('https://youtu.be/dQw4w9WgXcQ?t=5'),
        'dQw4w9WgXcQ',
      );
    });

    test('parses a Shorts link', () {
      expect(
        service.extractVideoId('https://www.youtube.com/shorts/dQw4w9WgXcQ'),
        'dQw4w9WgXcQ',
      );
    });

    test('parses an embed link', () {
      expect(
        service.extractVideoId('https://www.youtube.com/embed/dQw4w9WgXcQ'),
        'dQw4w9WgXcQ',
      );
    });

    test('accepts a bare video id', () {
      expect(service.extractVideoId('dQw4w9WgXcQ'), 'dQw4w9WgXcQ');
    });

    test('trims surrounding whitespace', () {
      expect(service.extractVideoId('  dQw4w9WgXcQ  '), 'dQw4w9WgXcQ');
    });

    test('returns null for an empty string', () {
      expect(service.extractVideoId(''), isNull);
    });

    test('returns null for an unrelated URL', () {
      expect(service.extractVideoId('https://example.com/not-a-video'), isNull);
    });

    test('returns null for gibberish', () {
      expect(service.extractVideoId('not a link at all'), isNull);
    });
  });
}
