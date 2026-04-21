class Question {
  final String id;
  final String type; // 'text' or 'image'
  final String question;
  final String? imageUrl;
  final List<String> choices;
  final int correctIndex;
  final String difficulty; // 'easy', 'medium', 'hard'

  Question({
    required this.id,
    required this.type,
    required this.question,
    this.imageUrl,
    required this.choices,
    required this.correctIndex,
    required this.difficulty,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'],
      type: json['type'],
      question: json['question'],
      imageUrl: json['image_url'],
      choices: List<String>.from(json['choices']),
      correctIndex: json['correct_index'],
      difficulty: json['difficulty'],
    );
  }
}