/// A single vocabulary word.
class Word {
  const Word({
    required this.id,
    required this.word,
    required this.definition,
    required this.urdu,
    required this.example,
    required this.pack,
    required this.emoji,
  });

  final String id;
  final String word;
  final String definition; // Simple English definition.
  final String urdu; // Urdu meaning.
  final String example; // Example sentence.
  final String pack; // animals | nature | home | travel | food | business | sports
  final String emoji; // Picture substitute (offline, no assets needed in v1).
}
