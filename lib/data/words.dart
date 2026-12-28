import 'dart:math' show Random;

import '../models/word.dart';

/// Seed vocabulary — v1.
///
/// The first 6 words are the ones already used in Gerardo's BigBean
/// TikTok quiz videos (acorn, pinecone, mushroom, fern, owl, fox).
/// The other 24 are common beginner words, grouped into 3 free packs.
const List<Word> kAllWords = [
  // ---- Nature pack (free) ----
  Word(
    id: 'acorn',
    word: 'Acorn',
    definition: 'The small brown nut of an oak tree.',
    urdu: 'بلوط کا پھل',
    example: 'A squirrel hid an acorn under the tree.',
    pack: 'nature',
    emoji: '🌰',
  ),
  Word(
    id: 'pinecone',
    word: 'Pinecone',
    definition: 'The hard, brown fruit of a pine tree.',
    urdu: 'صنوبر کا پھل',
    example: 'We found a big pinecone in the forest.',
    pack: 'nature',
    emoji: '🌲',
  ),
  Word(
    id: 'mushroom',
    word: 'Mushroom',
    definition: 'A small plant with a round top that grows in damp places.',
    urdu: 'کھمبی',
    example: 'A red mushroom grew near the old tree.',
    pack: 'nature',
    emoji: '🍄',
  ),
  Word(
    id: 'fern',
    word: 'Fern',
    definition: 'A green plant with many small leaves, no flowers.',
    urdu: 'فرن',
    example: 'Ferns grow in the cool shade of the forest.',
    pack: 'nature',
    emoji: '🌿',
  ),
  Word(
    id: 'tree',
    word: 'Tree',
    definition: 'A tall plant with a trunk, branches and leaves.',
    urdu: 'درخت',
    example: 'Birds sing in the tall tree every morning.',
    pack: 'nature',
    emoji: '🌳',
  ),
  Word(
    id: 'flower',
    word: 'Flower',
    definition: 'The colourful part of a plant that makes seeds.',
    urdu: 'پھول',
    example: 'She picked a pink flower for her mother.',
    pack: 'nature',
    emoji: '🌸',
  ),
  Word(
    id: 'sun',
    word: 'Sun',
    definition: 'The star that gives us light and heat in the day.',
    urdu: 'سورج',
    example: 'The sun rises in the morning.',
    pack: 'nature',
    emoji: '☀️',
  ),
  Word(
    id: 'moon',
    word: 'Moon',
    definition: 'The round object that shines in the night sky.',
    urdu: 'چاند',
    example: 'We can see the moon tonight.',
    pack: 'nature',
    emoji: '🌙',
  ),
  Word(
    id: 'star',
    word: 'Star',
    definition: 'A small bright light in the night sky.',
    urdu: 'ستارہ',
    example: 'I saw a bright star above the hills.',
    pack: 'nature',
    emoji: '⭐',
  ),
  Word(
    id: 'river',
    word: 'River',
    definition: 'A long body of water that flows to the sea.',
    urdu: 'دریا',
    example: 'Fish swim in the wide river.',
    pack: 'nature',
    emoji: '🌊',
  ),
  // ---- Animals pack (free) ----
  Word(
    id: 'owl',
    word: 'Owl',
    definition: 'A bird that hunts at night and has big eyes.',
    urdu: 'اُلّو',
    example: 'The owl sat on the branch all night.',
    pack: 'animals',
    emoji: '🦉',
  ),
  Word(
    id: 'fox',
    word: 'Fox',
    definition: 'A clever wild animal with a red coat and a bushy tail.',
    urdu: 'لومڑی',
    example: 'A quick fox ran across the field.',
    pack: 'animals',
    emoji: '🦊',
  ),
  Word(
    id: 'cat',
    word: 'Cat',
    definition: 'A small pet animal that says "meow".',
    urdu: 'بلی',
    example: 'My cat sleeps on the sofa.',
    pack: 'animals',
    emoji: '🐱',
  ),
  Word(
    id: 'dog',
    word: 'Dog',
    definition: 'A loyal pet animal that barks.',
    urdu: 'کتا',
    example: 'The dog plays in the garden.',
    pack: 'animals',
    emoji: '🐶',
  ),
  Word(
    id: 'bird',
    word: 'Bird',
    definition: 'An animal with wings that can fly.',
    urdu: 'پرندہ',
    example: 'A small bird sang in the tree.',
    pack: 'animals',
    emoji: '🐦',
  ),
  Word(
    id: 'fish',
    word: 'Fish',
    definition: 'An animal that lives and swims in water.',
    urdu: 'مچھلی',
    example: 'The fish swims in the blue sea.',
    pack: 'animals',
    emoji: '🐟',
  ),
  Word(
    id: 'horse',
    word: 'Horse',
    definition: 'A strong animal that people ride.',
    urdu: 'گھوڑا',
    example: 'The horse runs fast on the farm.',
    pack: 'animals',
    emoji: '🐴',
  ),
  Word(
    id: 'lion',
    word: 'Lion',
    definition: 'A big wild cat known as the king of animals.',
    urdu: 'شیر',
    example: 'The lion sleeps under the hot sun.',
    pack: 'animals',
    emoji: '🦁',
  ),
  Word(
    id: 'elephant',
    word: 'Elephant',
    definition: 'The biggest land animal, with a long trunk.',
    urdu: 'ہاتھی',
    example: 'The elephant drinks water with its trunk.',
    pack: 'animals',
    emoji: '🐘',
  ),
  Word(
    id: 'butterfly',
    word: 'Butterfly',
    definition: 'A beautiful insect with colourful wings.',
    urdu: 'تتلی',
    example: 'A butterfly sat on the yellow flower.',
    pack: 'animals',
    emoji: '🦋',
  ),
  // ---- Home pack (free) ----
  Word(
    id: 'table',
    word: 'Table',
    definition: 'A piece of furniture with a flat top and legs.',
    urdu: 'میز',
    example: 'We eat dinner at the big table.',
    pack: 'home',
    emoji: '🍽️',
  ),
  Word(
    id: 'chair',
    word: 'Chair',
    definition: 'A seat with a back, for one person.',
    urdu: 'کرسی',
    example: 'Please sit on the chair.',
    pack: 'home',
    emoji: '🪑',
  ),
  Word(
    id: 'bed',
    word: 'Bed',
    definition: 'A piece of furniture you sleep on.',
    urdu: 'بستر',
    example: 'I sleep in my soft bed at night.',
    pack: 'home',
    emoji: '🛏️',
  ),
  Word(
    id: 'door',
    word: 'Door',
    definition: 'You open it to go into or out of a room.',
    urdu: 'دروازہ',
    example: 'Please close the door quietly.',
    pack: 'home',
    emoji: '🚪',
  ),
  Word(
    id: 'window',
    word: 'Window',
    definition: 'An opening in a wall with glass, to see outside.',
    urdu: 'کھڑکی',
    example: 'I look at the garden from my window.',
    pack: 'home',
    emoji: '🪟',
  ),
  Word(
    id: 'book',
    word: 'Book',
    definition: 'Pages with words that you read.',
    urdu: 'کتاب',
    example: 'I read a book every night.',
    pack: 'home',
    emoji: '📖',
  ),
  Word(
    id: 'cup',
    word: 'Cup',
    definition: 'A small container you drink tea or coffee from.',
    urdu: 'کپ',
    example: 'She drinks tea from a blue cup.',
    pack: 'home',
    emoji: '☕',
  ),
  Word(
    id: 'spoon',
    word: 'Spoon',
    definition: 'A small tool you use to eat soup or sugar.',
    urdu: 'چمچ',
    example: 'Take a spoon and eat your soup.',
    pack: 'home',
    emoji: '🥄',
  ),
  Word(
    id: 'clock',
    word: 'Clock',
    definition: 'It shows you the time.',
    urdu: 'گھڑی',
    example: 'The clock on the wall says ten o’clock.',
    pack: 'home',
    emoji: '🕐',
  ),
  Word(
    id: 'lamp',
    word: 'Lamp',
    definition: 'A light you put on a table or desk.',
    urdu: 'لیمپ',
    example: 'Turn on the lamp, it is dark.',
    pack: 'home',
    emoji: '💡',
  ),
];

/// Word packs shown on the Packs screen.
class WordPack {
  const WordPack({
    required this.id,
    required this.title,
    required this.description,
    required this.emoji,
    required this.premium,
  });

  final String id;
  final String title;
  final String description;
  final String emoji;
  final bool premium;
}

const List<WordPack> kPacks = [
  WordPack(
    id: 'animals',
    title: 'Animals',
    description: '10 words — owl, fox, cat, dog and more.',
    emoji: '🦁',
    premium: false,
  ),
  WordPack(
    id: 'nature',
    title: 'Nature',
    description: '10 words — acorn, mushroom, sun, river and more.',
    emoji: '🌳',
    premium: false,
  ),
  WordPack(
    id: 'home',
    title: 'Home',
    description: '10 words — table, book, clock, lamp and more.',
    emoji: '🏠',
    premium: false,
  ),
  WordPack(
    id: 'travel',
    title: 'Travel',
    description: 'Airport, hotel, ticket and more. Coming soon with Premium.',
    emoji: '✈️',
    premium: true,
  ),
  WordPack(
    id: 'food',
    title: 'Food',
    description: 'Fruits, vegetables, dishes and more. Coming soon with Premium.',
    emoji: '🍎',
    premium: true,
  ),
  WordPack(
    id: 'business',
    title: 'Business',
    description: 'Meeting, office, money and more. Coming soon with Premium.',
    emoji: '💼',
    premium: true,
  ),
  WordPack(
    id: 'sports',
    title: 'Sports',
    description: 'Football, cricket, running and more. Coming soon with Premium.',
    emoji: '⚽',
    premium: true,
  ),
];

List<Word> wordsForPack(String packId) =>
    kAllWords.where((w) => w.pack == packId).toList();

/// Word of the day — deterministic by date, so every user sees the same word.
Word wordOfTheDay(DateTime date) {
  final dayNumber =
      DateTime(date.year, date.month, date.day).millisecondsSinceEpoch ~/
          Duration.millisecondsPerDay;
  return kAllWords[dayNumber % kAllWords.length];
}

/// Today's 3 quiz words — deterministic by date, no repeats.
List<Word> dailyQuizWords(DateTime date) {
  final dayNumber =
      DateTime(date.year, date.month, date.day).millisecondsSinceEpoch ~/
          Duration.millisecondsPerDay;
  final pool = List<Word>.from(kAllWords);
  pool.shuffle(Random(dayNumber));
  return pool.take(3).toList();
}
