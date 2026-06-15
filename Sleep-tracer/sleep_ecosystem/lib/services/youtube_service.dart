/// YouTube service — uses a curated offline catalogue of known-good video IDs
/// per sleep category so the app works without any API key or network quota.
class YoutubeService {
  /// Curated map: track-name keyword → list of [videoId, title, channel]
  static const Map<String, List<List<String>>> _catalogue = {
    'Deep Space Ambient': [
      ['b0OQnh-4Hsk', 'Deep Space Ambient Music – 8 Hours', 'Relaxing Space Music'],
      ['1ZYbU82GVz4', 'Space Ambient Music – Relaxing Deep Space', 'Meditation Relax Music'],
      ['nMfPqeZjc2c', 'Space Ambient – 2 Hours Deep Universe', 'Ambient Music World'],
    ],
    'Pacific Coast Surf': [
      ['V1bFr2SWP1I', 'Ocean Waves Sounds for Sleep – 8 Hours', 'Nature Sounds'],
      ['WHPEKLQID4U', 'Relaxing Ocean Waves – Sleep Sounds', 'Yellow Brick Cinema'],
      ['bn9F19Hi1Lk', 'Pacific Ocean Surf Sound – White Noise', 'White Noise Sleep Sounds'],
    ],
    'Whispering Pines': [
      ['eKFTSSKCzWA', 'Forest Sounds – Birds & Wind in the Trees', 'Nature Soundscapes'],
      ['xNN7iTA57jM', 'Relaxing Forest Rain Sounds for Sleep', 'Meditation Relax Music'],
      ['h9OZ3S4r37I', 'Pine Forest – Rain and Wind Sounds', 'Sleep Sounds'],
    ],
    'Pink Noise': [
      ['ZXtimhT-ff4', 'Pink Noise – 8 Hours for Deep Sleep', 'White Noise Sleep Sounds'],
      ['sHBLSHFuKZM', 'Pink Noise Sleep Sound – 10 Hours', 'Relaxing Sounds'],
      ['FVKK_UEf-pQ', 'Pink Noise for Studying and Sleep', 'Sleep White Noise'],
    ],
    'Tibetan Singing Bowls': [
      ['LlNmKSREaZA', 'Tibetan Singing Bowls – 3 Hours Meditation', 'Meditation & Healing'],
      ['4H7uMzjvBkA', 'Singing Bowl Sound Bath – Deep Healing', 'Yellow Brick Cinema'],
      ['LtHMkgDHurU', 'Tibetan Bowls for Sleep & Meditation', 'Zen Meditation'],
    ],
    'Guided Sleep Meditation': [
      ['1ZYbU82GVz4', 'Guided Sleep Meditation – Let Go of Stress', 'The Honest Guys'],
      ['aEqlQvczMJQ', 'Guided Meditation for Sleep – Body Scan', 'Great Meditation'],
      ['Ez3r83gLvec', '10-Minute Guided Sleep Meditation', 'Goodful'],
    ],
  };

  static const String _defaultKey = 'Deep Space Ambient';

  /// Returns a curated list of [YoutubeTrack] for the given query instantly —
  /// no network call, no API key, no quota issues.
  static Future<List<YoutubeTrack>> search(String query) async {
    // Match the query to the closest catalogue entry
    final key = _catalogue.keys.firstWhere(
      (k) => query.toLowerCase().contains(k.toLowerCase().split(' ').first),
      orElse: () => _defaultKey,
    );

    final entries = _catalogue[key] ?? _catalogue[_defaultKey]!;
    return entries
        .map((e) => YoutubeTrack(
              videoId: e[0],
              title: e[1],
              channelTitle: e[2],
              thumbnailUrl: 'https://img.youtube.com/vi/${e[0]}/mqdefault.jpg',
            ))
        .toList();
  }
}

class YoutubeTrack {
  final String videoId;
  final String title;
  final String channelTitle;
  final String thumbnailUrl;

  const YoutubeTrack({
    required this.videoId,
    required this.title,
    required this.channelTitle,
    required this.thumbnailUrl,
  });
}
