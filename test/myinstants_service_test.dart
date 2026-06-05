import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:echoboard/features/soundboard/data/repositories/myinstants_service.dart';

void main() {
  group('MyInstantsService Tests', () {
    test('Search returns empty list on empty query', () async {
      final service = MyInstantsService();
      final results = await service.search('');
      expect(results, isEmpty);
    });

    test('Search parses standard results correctly', () async {
      const mockHtml = '''
        <html>
          <body>
            <div class="instant">
              <a class="instant-link" href="/instant/test-sound-1/">Test Sound 1</a>
              <button class="instant" onmousedown="play('/media/sounds/test-1.mp3')"></button>
            </div>
            <div class="instant">
              <a class="instant-link" href="https://www.myinstants.com/instant/test-sound-2/">Test Sound 2</a>
              <button class="instant" onclick="play('/media/sounds/test-2.mp3')"></button>
            </div>
          </body>
        </html>
      ''';

      final mockClient = MockClient((request) async {
        expect(request.url.queryParameters['name'], 'goku');
        return http.Response(mockHtml, 200);
      });

      final service = MyInstantsService(client: mockClient);
      final results = await service.search('goku');

      expect(results.length, 2);
      expect(results[0].title, 'Test Sound 1');
      expect(results[0].mp3Url, 'https://www.myinstants.com/media/sounds/test-1.mp3');
      expect(results[0].pageUrl, 'https://www.myinstants.com/instant/test-sound-1/');

      expect(results[1].title, 'Test Sound 2');
      expect(results[1].mp3Url, 'https://www.myinstants.com/media/sounds/test-2.mp3');
      expect(results[1].pageUrl, 'https://www.myinstants.com/instant/test-sound-2/');
    });

    test('Search parses fallback results when instant divs are absent but links exist', () async {
      const mockHtml = '''
        <html>
          <body>
            <div>
              <a class="instant-link" href="/instant/test-sound-fallback/">Test Fallback</a>
              <button onmousedown="play('/media/sounds/fallback.mp3')"></button>
            </div>
          </body>
        </html>
      ''';

      final mockClient = MockClient((request) async {
        return http.Response(mockHtml, 200);
      });

      final service = MyInstantsService(client: mockClient);
      final results = await service.search('fallback');

      expect(results.length, 1);
      expect(results[0].title, 'Test Fallback');
      expect(results[0].mp3Url, 'https://www.myinstants.com/media/sounds/fallback.mp3');
      expect(results[0].pageUrl, 'https://www.myinstants.com/instant/test-sound-fallback/');
    });

    test('Search handles HTTP error by returning empty list', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Not Found', 404);
      });

      final service = MyInstantsService(client: mockClient);
      final results = await service.search('badrequest');
      expect(results, isEmpty);
    });

    test('parseSoundPage parses standard download link correctly', () async {
      const mockHtml = '''
        <html>
          <body>
            <h1 id="instant-page-title">Standard Title</h1>
            <a href="/media/sounds/detail-download.mp3" download>Download</a>
          </body>
        </html>
      ''';

      final mockClient = MockClient((request) async {
        return http.Response(mockHtml, 200);
      });

      final service = MyInstantsService(client: mockClient);
      final sound = await service.parseSoundPage('https://www.myinstants.com/instant/standard/');

      expect(sound, isNotNull);
      expect(sound!.title, 'Standard Title');
      expect(sound.mp3Url, 'https://www.myinstants.com/media/sounds/detail-download.mp3');
    });

    test('parseSoundPage parses play button trigger when download link is absent', () async {
      const mockHtml = '''
        <html>
          <body>
            <h1>Play Button Title</h1>
            <button id="instant-play-button" onmousedown="play('/media/sounds/play-button.mp3')"></button>
          </body>
        </html>
      ''';

      final mockClient = MockClient((request) async {
        return http.Response(mockHtml, 200);
      });

      final service = MyInstantsService(client: mockClient);
      final sound = await service.parseSoundPage('https://www.myinstants.com/instant/play-btn/');

      expect(sound, isNotNull);
      expect(sound!.title, 'Play Button Title');
      expect(sound.mp3Url, 'https://www.myinstants.com/media/sounds/play-button.mp3');
    });

    test('parseSoundPage parses regex fallback when structures are absent', () async {
      const mockHtml = '''
        <html>
          <head>
            <title>Regex Title - Sound Button - MyInstants</title>
          </head>
          <body>
            <div>Random text references /media/sounds/regex-fallback.mp3 here</div>
          </body>
        </html>
      ''';

      final mockClient = MockClient((request) async {
        return http.Response(mockHtml, 200);
      });

      final service = MyInstantsService(client: mockClient);
      final sound = await service.parseSoundPage('https://www.myinstants.com/instant/regex-fallback/');

      expect(sound, isNotNull);
      expect(sound!.title, 'Regex Title');
      expect(sound.mp3Url, 'https://www.myinstants.com/media/sounds/regex-fallback.mp3');
    });
  });
}
