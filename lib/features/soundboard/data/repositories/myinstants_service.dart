import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as hp;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'myinstants_service.g.dart';

@riverpod
MyInstantsService myInstantsService(Ref ref) {
  return MyInstantsService();
}

class MyInstantsSound {
  final String title;
  final String mp3Url; // Full download URL, e.g., https://www.myinstants.com/media/sounds/xyz.mp3
  final String pageUrl; // Detail page URL

  MyInstantsSound({
    required this.title,
    required this.mp3Url,
    required this.pageUrl,
  });

  @override
  String toString() => 'MyInstantsSound(title: $title, mp3Url: $mp3Url)';
}

class MyInstantsService {
  final http.Client _client;
  static const String _baseUrl = 'https://www.myinstants.com';
  
  MyInstantsService({http.Client? client}) : _client = client ?? http.Client();

  // Custom headers to bypass simple user-agent blocks
  final Map<String, String> _headers = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    'Accept-Language': 'en-US,en;q=0.9',
    'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
  };

  // Search MyInstants.com and parse results
  Future<List<MyInstantsSound>> search(String query) async {
    if (query.trim().isEmpty) return [];

    final searchUrl = '$_baseUrl/en/search/?name=${Uri.encodeComponent(query)}';
    
    try {
      final response = await _client.get(Uri.parse(searchUrl), headers: _headers);
      if (response.statusCode != 200) {
        throw Exception('Failed to fetch search results (Status: ${response.statusCode})');
      }

      final document = hp.parse(response.body);
      final List<MyInstantsSound> results = [];

      // Typically each sound item is inside a div with class 'instant'
      final instantElements = document.getElementsByClassName('instant');

      for (final element in instantElements) {
        // Find the title and detail page URL
        final linkElement = element.querySelector('a.instant-link');
        if (linkElement == null) continue;

        final title = linkElement.text.trim();
        final href = linkElement.attributes['href'] ?? '';
        final pageUrl = href.startsWith('http') ? href : '$_baseUrl$href';

        // Extract MP3 URL from the button trigger
        // Buttons usually look like: <div class="small-button instant" onmousedown="play('/media/sounds/xyz.mp3')">
        String mp3Url = '';
        
        // Check for play button
        final buttonElement = element.querySelector('button.instant');
        final onMouseDown = buttonElement?.attributes['onmousedown'] ?? '';
        final onClick = buttonElement?.attributes['onclick'] ?? '';
        final triggerString = onMouseDown.isNotEmpty ? onMouseDown : onClick;

        if (triggerString.isNotEmpty) {
          // Extract MP3 path from play('/media/sounds/xyz.mp3')
          final regex = RegExp(r"play\('([^']+)'\)");
          final match = regex.firstMatch(triggerString);
          if (match != null && match.groupCount >= 1) {
            final path = match.group(1) ?? '';
            mp3Url = path.startsWith('http') ? path : '$_baseUrl$path';
          }
        }

        // Fallback: search for any mp3 reference in elements inside the container
        if (mp3Url.isEmpty) {
          final allHtml = element.outerHtml;
          final regex = RegExp(r"/media/sounds/[\w%.\-\/]+\.mp3");
          final match = regex.firstMatch(allHtml);
          if (match != null) {
            mp3Url = '$_baseUrl${match.group(0)}';
          }
        }

        if (title.isNotEmpty && mp3Url.isNotEmpty) {
          results.add(MyInstantsSound(
            title: title,
            mp3Url: mp3Url,
            pageUrl: pageUrl,
          ));
        }
      }

      // Fallback parser if layout has changed or query selector failed
      if (results.isEmpty) {
        final links = document.querySelectorAll('a.instant-link');
        final regex = RegExp(r"play\('([^']+)'\)");
        
        for (var i = 0; i < links.length; i++) {
          final link = links[i];
          final title = link.text.trim();
          final href = link.attributes['href'] ?? '';
          final pageUrl = href.startsWith('http') ? href : '$_baseUrl$href';
          
          // Look for adjacent buttons or tags that might have the play attribute
          // In some versions, it is standard to match by matching order
          // But to keep it simple, we can search the parent element of the link
          final parent = link.parent;
          if (parent != null) {
            final playString = parent.outerHtml;
            final match = regex.firstMatch(playString);
            if (match != null && match.groupCount >= 1) {
              final path = match.group(1) ?? '';
              final mp3Url = path.startsWith('http') ? path : '$_baseUrl$path';
              
              if (title.isNotEmpty && mp3Url.isNotEmpty) {
                results.add(MyInstantsSound(
                  title: title,
                  mp3Url: mp3Url,
                  pageUrl: pageUrl,
                ));
              }
            }
          }
        }
      }

      return results;
    } catch (e) {
      debugPrint('Error searching MyInstants: $e');
      return [];
    }
  }

  // Parse a specific sound page URL to retrieve the MP3 URL and Title
  Future<MyInstantsSound?> parseSoundPage(String url) async {
    try {
      final response = await _client.get(Uri.parse(url), headers: _headers);
      if (response.statusCode != 200) {
        throw Exception('Failed to load page: status ${response.statusCode}');
      }

      final document = hp.parse(response.body);
      
      // 1. Get sound title
      // Usually h1 contains the title or there's a meta header or title tag
      String title = '';
      final h1Element = document.querySelector('h1#instant-page-title') ?? 
                        document.querySelector('h1');
      if (h1Element != null) {
        title = h1Element.text.trim();
      } else {
        // Fallback to page title
        final pageTitle = document.querySelector('title')?.text ?? '';
        title = pageTitle.replaceAll('Sound Button - MyInstants', '').trim();
        if (title.endsWith('-')) {
          title = title.substring(0, title.length - 1).trim();
        }
      }

      // 2. Get direct MP3 URL
      String mp3Url = '';
      
      // Check for <a href="..." download> tag
      final downloadBtn = document.querySelector('a[download]');
      if (downloadBtn != null) {
        final href = downloadBtn.attributes['href'] ?? '';
        if (href.isNotEmpty) {
          mp3Url = href.startsWith('http') ? href : '$_baseUrl$href';
        }
      }

      // Check for buttons with play('...')
      if (mp3Url.isEmpty) {
        final buttonElement = document.querySelector('button#instant-play-button') ?? 
                              document.querySelector('button.instant');
        final playAttr = buttonElement?.attributes['onmousedown'] ?? 
                         buttonElement?.attributes['onclick'] ?? '';
        
        final regex = RegExp(r"play\('([^']+)'\)");
        final match = regex.firstMatch(playAttr);
        if (match != null && match.groupCount >= 1) {
          final path = match.group(1) ?? '';
          mp3Url = path.startsWith('http') ? path : '$_baseUrl$path';
        }
      }

      // Final regex search fallback on the entire HTML
      if (mp3Url.isEmpty) {
        final regex = RegExp(r"/media/sounds/[\w%.\-\/]+\.mp3");
        final match = regex.firstMatch(response.body);
        if (match != null) {
          mp3Url = '$_baseUrl${match.group(0)}';
        }
      }

      if (title.isEmpty) {
        title = 'MyInstants Sound';
      }

      if (mp3Url.isNotEmpty) {
        return MyInstantsSound(
          title: title,
          mp3Url: mp3Url,
          pageUrl: url,
        );
      }
    } catch (e) {
      debugPrint('Error parsing MyInstants page: $e');
    }
    return null;
  }
}
