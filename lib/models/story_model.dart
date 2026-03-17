import 'package:hive/hive.dart';

part 'story_model.g.dart';

@HiveType(typeId: 0)
class StoryModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String subtitle; // The "tagline" shown on cards

  @HiveField(3)
  final String teaser; // Short preview text for the home card

  @HiveField(4)
  final String bodyText; // Full story body

  @HiveField(5)
  final String audioUrl; // Remote URL — local path stored separately

  @HiveField(6)
  final bool isMorningStory; // true = Morning, false = Night

  @HiveField(7)
  final String date; // ISO-8601 date string: "2025-06-14"

  @HiveField(8)
  final int readTimeMinutes;

  @HiveField(9)
  String? localAudioPath; // Populated after download in Step 3

  @HiveField(10)
  bool isAudioDownloaded;

  @HiveField(11)
  final String author;

  StoryModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.teaser,
    required this.bodyText,
    required this.audioUrl,
    required this.isMorningStory,
    required this.date,
    required this.readTimeMinutes,
    this.localAudioPath,
    this.isAudioDownloaded = false,
    this.author= 'Anonymous'
  });

  // ── Dummy data seeds ─────────────────────────────────────────────────
  // These are injected into Hive on first launch and replaced by
  // real Firebase documents in Step 4.

  static String get _todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  static StoryModel get morningDummy => StoryModel(
        id: 'dummy_morning_${_todayKey}',
        title: "The Cartographer's Last Map",
        subtitle: 'Some doors are drawn, not found.',
        teaser: 'He had mapped every continent, every coastline known to man. '
            'What he found beneath the ice was never meant to be charted.',
        author: 'Anonymous',
        bodyText: '''He had mapped every continent, every coastline known to man. What he found beneath the ice was never meant to be charted.

The coordinates arrived in a wax-sealed envelope, no return address, no postage. Just his name in handwriting he almost recognized as his own — but older, more afraid.

He told no one. That was his first mistake.

The second was opening it at night.

The map inside was drawn on something that was not paper. It breathed. Not metaphorically — he watched it expand and contract under the yellow kitchen light, slow as a sleeping chest. The lines were not ink. They were channels, like veins pressed flat, and they led to a place in the Arctic his GPS refused to acknowledge.

He went. Of course he went. Men like him always go.

What he found was a door in the ice. Just a door. Wooden, ordinary, the kind you'd find on a Victorian townhouse. The kind that has a brass knocker shaped like a lion.

He knocked.

Something knocked back. From the outside.

He hasn't slept since he returned. Not because of what he saw when the door opened — he refuses to describe that, even to himself. But because of the second map he found in his coat pocket when he landed back in Oslo.

It was a map of his home. His bedroom. His bed.

The X was marked on his pillow.''',
        audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
        isMorningStory: true,
        date: _todayKey,
        readTimeMinutes: 6,
        isAudioDownloaded: false,
      );

  static StoryModel get nightDummy => StoryModel(
        id: 'dummy_night_${_todayKey}',
        title: 'She Answered on the First Ring',
        subtitle: 'You only call that number once.',
        teaser: 'The number was written inside every payphone in the city. '
            'Just eleven digits and three words beneath: She Always Answers.',
        bodyText: '''The number was written inside every payphone in the city. Just eleven digits and three words beneath: She Always Answers.

Marcus found the first one on a Tuesday, which he would later identify as the last ordinary day of his life.

He didn't call it. He photographed it, posted it online with a laugh emoji, and forgot about it by Wednesday. But by Friday he'd found it again — inside a library book, on the last page, under the final sentence. Same digits. Same three words.

He called. He didn't decide to. His fingers just dialed.

It rang once.

She answered.

She didn't speak. She breathed. And in that breathing he heard something that the human vocal apparatus is not supposed to produce: the sound of a vast and patient darkness that has been waiting, specifically for him, across a distance that is not measured in miles.

He hung up.

His phone rang immediately. Unknown number.

He answered.

She breathed.

He hung up again.

Every phone he has touched since then rings within seconds. Strangers' phones. Museum exhibit phones. Phones in display cases in sealed boxes.

Last Thursday, his dentist's receptionist looked up mid-sentence, frowned at the phone on her desk, and said: "That's strange. It's not even plugged in."

It was ringing.

He ran.

She's patient. She always answers because she already knows you'll call again.

They always do.''',
        audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
        isMorningStory: false,
        date: _todayKey,
        readTimeMinutes: 5,
        isAudioDownloaded: false,
      );
}