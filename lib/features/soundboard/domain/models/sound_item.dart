import 'dart:convert';

class SoundItem {
  final String id;
  final String title;
  final String filePath; // Local absolute path to the stored mp3 file
  final String? sourceUrl; // URL if it was downloaded (direct link or myinstants link)
  final String category; // e.g. "Meme", "Gaming", "Local", etc.
  final int colorValue; // ARGB integer color for the tile
  final String emoji; // An emoji character (e.g. '🔊', '🔥', '😂')
  final bool isLooping;
  final double volume; // 0.0 to 1.0
  final double playbackRate; // 0.5 to 2.0 (speed control)

  SoundItem({
    required this.id,
    required this.title,
    required this.filePath,
    this.sourceUrl,
    required this.category,
    required this.colorValue,
    required this.emoji,
    this.isLooping = false,
    this.volume = 1.0,
    this.playbackRate = 1.0,
  });

  SoundItem copyWith({
    String? id,
    String? title,
    String? filePath,
    String? sourceUrl,
    String? category,
    int? colorValue,
    String? emoji,
    bool? isLooping,
    double? volume,
    double? playbackRate,
  }) {
    return SoundItem(
      id: id ?? this.id,
      title: title ?? this.title,
      filePath: filePath ?? this.filePath,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      category: category ?? this.category,
      colorValue: colorValue ?? this.colorValue,
      emoji: emoji ?? this.emoji,
      isLooping: isLooping ?? this.isLooping,
      volume: volume ?? this.volume,
      playbackRate: playbackRate ?? this.playbackRate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'filePath': filePath,
      'sourceUrl': sourceUrl,
      'category': category,
      'colorValue': colorValue,
      'emoji': emoji,
      'isLooping': isLooping ? 1 : 0, // Using int for simpler database compatibility if needed
      'volume': volume,
      'playbackRate': playbackRate,
    };
  }

  factory SoundItem.fromMap(Map<String, dynamic> map) {
    return SoundItem(
      id: map['id'] as String,
      title: map['title'] as String,
      filePath: map['filePath'] as String,
      sourceUrl: map['sourceUrl'] as String?,
      category: map['category'] as String,
      colorValue: map['colorValue'] as int,
      emoji: map['emoji'] as String? ?? '🔊',
      isLooping: (map['isLooping'] is int) 
          ? (map['isLooping'] as int) == 1 
          : (map['isLooping'] as bool? ?? false),
      volume: (map['volume'] as num?)?.toDouble() ?? 1.0,
      playbackRate: (map['playbackRate'] as num?)?.toDouble() ?? 1.0,
    );
  }

  String toJson() => json.encode(toMap());

  factory SoundItem.fromJson(String source) => 
      SoundItem.fromMap(json.decode(source) as Map<String, dynamic>);
}
