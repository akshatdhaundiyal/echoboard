# Local Storage & Audio Caching

To operate serverless with zero latency, EchoBoard caches all sound files locally on the user's device. 

---

## Storage Architecture

The persistence model consists of two components:
1. **Metadata Store**: A JSON list containing sound settings (volume, looping status, categories, names, paths) saved using `SharedPreferences`.
2. **Binary Media Store**: Audio files (.mp3) cached within the application documents folder.

```mermaid
graph LR
    User[Add Sound Action] --> File[Disk / URL]
    File -->|Copy / Download| AppDocs[Application Documents Directory]
    User -->|Metadata| Prefs[SharedPreferences JSON List]
```

---

## File Caching Operations

### 1. Storage Folder Retrieval & User Accessibility

To keep directories clean and allow users to manually transfer sound files:
- **Android**: Stores audio files in the public app-specific external files directory (`/storage/emulated/0/Android/data/com.echoboard.echoboard/files/EchoBoard/`) using `getExternalStorageDirectory()`. This allows users to copy audio files in/out of the folder via USB or file explorers.
- **iOS**: Stores files in the sandbox documents container and exposes it to the built-in iOS Files App by setting the `UIFileSharingEnabled` and `LSSupportsOpeningDocumentsInPlace` keys in `Info.plist`. The folder appears under **On My iPhone/iPad** -> **EchoBoard**.
- **Windows**: Stores files in the user's documents directory (`C:\Users\<user>\Documents\EchoBoard\`).

```dart
Future<Directory> _getStorageDirectory() async {
  Directory baseDir;
  if (Platform.isAndroid) {
    final extDir = await getExternalStorageDirectory();
    baseDir = extDir ?? await getApplicationDocumentsDirectory();
  } else {
    baseDir = await getApplicationDocumentsDirectory();
  }

  final Directory appDir = Directory('${baseDir.path}${Platform.pathSeparator}EchoBoard');
  if (!await appDir.exists()) {
    await appDir.create(recursive: true);
  }
  return appDir;
}
```

### 2. Copying Local Files
When adding a local file (e.g. from downloads), copying it to the EchoBoard storage folder ensures it remains available even if the original source file is renamed, moved, or deleted:

```dart
// Generate unique filename to avoid naming conflicts
final storageDir = await _getStorageDirectory();
final String extension = sourceFilePath.split('.').last;
final String uniqueId = _uuid.v4();
final String destFileName = '$uniqueId.$extension';
final String destPath = '${storageDir.path}${Platform.pathSeparator}$destFileName';

// Copy source file to destination path
await sourceFile.copy(destPath);
```

### 3. Downloading Remote MP3s
Remote downloads write the byte response of HTTP requests directly to disk:

```dart
final File destFile = File(destPath);
await destFile.writeAsBytes(response.bodyBytes);
```

### 4. Cleanup & File Deletion
Deleting a soundboard item cleans up both the metadata and the physical file to release disk space:

```dart
final file = File(item.filePath);
if (await file.exists()) {
  await file.delete();
}
```

---

## Metadata Serialization & Path Safety

`SoundItem` has helper routines to serialize to/from JSON:
- `toMap()` translates fields into primitives, converting booleans to `0` or `1` for simpler parsing.
- `toJson()` parses the map into a string.
- `SharedPreferences` saves the serialized string list under the key `soundboard_items`.

### Relative Path Storage

Storing absolute paths (e.g., `/var/mobile/Containers/Data/Application/<UUID>/Documents/file.mp3`) directly in the database causes files to break when the app sandbox UUID rotates (common on iOS/Android emulators during debug runs, or after directory renames).

To ensure persistence safety:
1. **Save relative paths**: `saveSounds()` extracts the final filename using a regular expression split `split(RegExp(r'[/\\]')).last` and updates the stored `filePath` parameter in the serialized JSON to be relative (e.g., `unique_id.mp3`).
2. **Resolve absolute paths at runtime**: `loadSounds()` retrieves the current documents directory via `getApplicationDocumentsDirectory()`, extracts the filename from the JSON, and reconstructs the valid absolute path dynamically:
   ```dart
   final filename = sound.filePath.split(RegExp(r'[/\\]')).last;
   final absolutePath = '${docDir.path}${Platform.pathSeparator}$filename';
   loaded.add(sound.copyWith(filePath: absolutePath));
   ```
3. **Defensive Parsing**: Individual deserialization attempts are wrapped in a `try-catch` block inside the loop, ensuring that a single malformed or outdated entry skips gracefully instead of preventing the entire sound list from loading.

