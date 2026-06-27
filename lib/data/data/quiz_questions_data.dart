import '../models/question_model.dart';

class QuizQuestionsData {
  QuizQuestionsData._();

  static const List<Map<String, dynamic>> questionsJson = [
    {
      'id': 'q1',
      'text': 'What is the capital of France?',
      'options': ['London', 'Berlin', 'Paris', 'Madrid'],
      'correctOptionIndex': 2,
    },
    {
      'id': 'q2',
      'text': 'Which planet is known as the Red Planet?',
      'options': ['Venus', 'Mars', 'Jupiter', 'Saturn'],
      'correctOptionIndex': 1,
    },
    {
      'id': 'q3',
      'text': 'What does CPU stand for?',
      'options': [
        'Central Processing Unit',
        'Computer Personal Unit',
        'Central Program Utility',
        'Core Processing Utility',
      ],
      'correctOptionIndex': 0,
    },
    {
      'id': 'q4',
      'text': 'Which language is used to build Flutter apps?',
      'options': ['Java', 'Kotlin', 'Dart', 'Swift'],
      'correctOptionIndex': 2,
    },
    {
      'id': 'q5',
      'text': 'What is the largest ocean on Earth?',
      'options': [
        'Atlantic Ocean',
        'Indian Ocean',
        'Arctic Ocean',
        'Pacific Ocean',
      ],
      'correctOptionIndex': 3,
    },
    {
      'id': 'q6',
      'text': 'How many continents are there?',
      'options': ['5', '6', '7', '8'],
      'correctOptionIndex': 2,
    },
    {
      'id': 'q7',
      'text': 'Which element has the chemical symbol "O"?',
      'options': ['Gold', 'Oxygen', 'Osmium', 'Oganesson'],
      'correctOptionIndex': 1,
    },
    {
      'id': 'q8',
      'text': 'What year was the first iPhone released?',
      'options': ['2005', '2006', '2007', '2008'],
      'correctOptionIndex': 2,
    },
    {
      'id': 'q9',
      'text': 'Which data structure uses FIFO order?',
      'options': ['Stack', 'Queue', 'Tree', 'Graph'],
      'correctOptionIndex': 1,
    },
    {
      'id': 'q10',
      'text': 'What is the speed of light approximately?',
      'options': [
        '300,000 km/s',
        '150,000 km/s',
        '30,000 km/s',
        '3,000 km/s',
      ],
      'correctOptionIndex': 0,
    },
  ];

  static List<QuestionModel> get questions =>
      questionsJson.map(QuestionModel.fromJson).toList();
}
