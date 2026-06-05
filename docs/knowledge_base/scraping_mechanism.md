# MyInstants Scraping Mechanism

EchoBoard features on-device web scraping, allowing users to query, preview, and download audio files directly from MyInstants.com. This approach eliminates the need for a server backend, saving costs and operating completely client-side.

---

## Scraper Strategy

Because MyInstants doesn't expose a public REST API, the client scrapes the HTML layout structure.

```mermaid
graph TD
    Query[User Search Query] --> Url[Generate Search URL]
    Url --> HTTP[HTTP GET with Custom User-Agent]
    HTTP --> HTML[HTML Document]
    HTML --> QuerySelect[Query Selector - instant classes]
    QuerySelect --> Parse[Regex Extract play('/media/sounds/*.mp3')]
    Parse --> Results[Return MyInstantsSound List]
```

---

## Implementation Details

### 1. User-Agent Header Spoofing
To prevent the scraping requests from being blocked by web application firewalls or basic security checks, the service injects standard browser headers:

```dart
final Map<String, String> _headers = {
  'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
  'Accept-Language': 'en-US,en;q=0.9',
  'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
};
```

### 2. Search Index Scraping
When performing a search, the client fetches the HTML content of the search index page:
`https://www.myinstants.com/en/search/?name=<search_query>`

It parses the HTML using the `html` package:
1. Locates all elements with the class `instant` (representing each sound item container).
2. Extracts the text content of the link element `a.instant-link` to use as the sound's title.
3. Retrieves the detail page link `href` attribute.
4. Identifies the MP3 audio file URL.

### 3. MP3 Link Extraction via Trigger Attributes
Instead of placing direct URLs inside plain audio links, MyInstants uses JavaScript event triggers to play sounds:
```html
<button class="instant" onmousedown="play('/media/sounds/fart.mp3')"></button>
```

The scraper reads these event attributes and parses them using a Regular Expression:
```dart
final String onMouseDown = buttonElement?.attributes['onmousedown'] ?? '';
final String onClick = buttonElement?.attributes['onclick'] ?? '';
final String triggerString = onMouseDown.isNotEmpty ? onMouseDown : onClick;

if (triggerString.isNotEmpty) {
  // Extract path inside play('...')
  final regex = RegExp(r"play\('([^']+)'\)");
  final match = regex.firstMatch(triggerString);
  if (match != null && match.groupCount >= 1) {
    final path = match.group(1) ?? '';
    mp3Url = path.startsWith('http') ? path : '$_baseUrl$path';
  }
}
```

### 4. Detail Page Fallback Parser
If the search index structure changes or doesn't expose button triggers, the client visits the individual detail page URL. It searches for:
1. An anchor element with a `download` attribute:
   ```html
   <a href="/media/sounds/fart.mp3" download>Download</a>
   ```
2. The button with id `instant-play-button`.
3. A raw fallback regex match searching for any `/media/sounds/*.mp3` string pattern in the body.
