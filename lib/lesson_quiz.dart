
import 'package:flutter/material.dart';

enum QuizQuestionType {
  mcq,
  predictOutput,
  findError,
}

class LessonQuizQuestion {
  final QuizQuestionType type;
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  const LessonQuizQuestion({
    required this.type,
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });
}

class LessonQuizScreen extends StatefulWidget {
  final String lessonTitle;
  final List<LessonQuizQuestion> questions;
  final Future<void> Function(int score, int total)? onFinished;

  const LessonQuizScreen({
    super.key,
    required this.lessonTitle,
    required this.questions,
    this.onFinished,
  });

  @override
  State<LessonQuizScreen> createState() =>
      _LessonQuizScreenState();
}

class _LessonQuizScreenState extends State<LessonQuizScreen> {
  int questionIndex = 0;
  int score = 0;
  int? selectedIndex;
  bool isChecked = false;
  bool isFinished = false;
  bool isSaving = false;

  Future<void> checkOrContinue() async {
    if (widget.questions.isEmpty) return;

    final question = widget.questions[questionIndex];

    if (!isChecked) {
      if (selectedIndex == null) return;

      setState(() {
        isChecked = true;

        if (selectedIndex == question.answerIndex) {
          score++;
        }
      });
      return;
    }

    if (questionIndex < widget.questions.length - 1) {
      setState(() {
        questionIndex++;
        selectedIndex = null;
        isChecked = false;
      });
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await widget.onFinished?.call(
        score,
        widget.questions.length,
      );

      if (!mounted) return;

      setState(() {
        isFinished = true;
        isSaving = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save quiz progress.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Lesson Quiz')),
        body: const Center(
          child: Text('Quiz questions have not been added yet.'),
        ),
      );
    }

    if (isFinished) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Quiz Results'),
          automaticallyImplyLeading: false,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 76,
                  color: Color(0xFFFBBF24),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Quiz Complete!',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '$score / ${widget.questions.length}',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${(score * 100 / widget.questions.length).round()}% correct',
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Back to Lesson'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = widget.questions[questionIndex];

    final typeLabel = switch (question.type) {
      QuizQuestionType.mcq => 'MCQ',
      QuizQuestionType.predictOutput => 'PREDICT THE OUTPUT',
      QuizQuestionType.findError => 'FIND THE ERROR',
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lesson Quiz'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.lessonTitle,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'QUESTION ${questionIndex + 1} OF ${widget.questions.length}',
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                ),
              ),
              Text(
                typeLabel,
                style: const TextStyle(
                  color: Color(0xFFA78BFA),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (questionIndex + 1) /
                widget.questions.length,
            minHeight: 7,
          ),
          const SizedBox(height: 28),
          Text(
            question.question,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 22),
          for (int i = 0; i < question.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton(
                onPressed: isChecked
                    ? null
                    : () => setState(() {
                          selectedIndex = i;
                        }),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.all(16),
                  side: BorderSide(
                    color: isChecked &&
                            i == question.answerIndex
                        ? const Color(0xFF34D399)
                        : isChecked &&
                                i == selectedIndex
                            ? Colors.redAccent
                            : i == selectedIndex
                                ? const Color(0xFF8B5CF6)
                                : Colors.white24,
                  ),
                ),
                child: Text(
                  '${String.fromCharCode(65 + i)}. ${question.options[i]}',
                ),
              ),
            ),
          if (isChecked) ...[
            const SizedBox(height: 10),
            Text(
              selectedIndex == question.answerIndex
                  ? 'Correct! Well done!'
                  : 'Correct answer: ${question.options[question.answerIndex]}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: selectedIndex == question.answerIndex
                    ? const Color(0xFF34D399)
                    : Colors.orangeAccent,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              question.explanation,
              style: const TextStyle(
                color: Colors.white70,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 22),
          FilledButton(
            onPressed: selectedIndex == null || isSaving
                ? null
                : checkOrContinue,
            child: Text(
              isSaving
                  ? 'Saving...'
                  : !isChecked
                      ? 'Check Answer'
                      : questionIndex == widget.questions.length - 1
                          ? 'See Results'
                          : 'Next Question',
            ),
          ),
        ],
      ),
    );
  }
}

const List<LessonQuizQuestion> printLessonQuestions = [
  // MCQ
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'Which function displays output in Python?',
    options: ['show()', 'print()', 'display()', 'write()'],
    answerIndex: 1,
    explanation: 'The print() function displays output on the screen.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'Which line correctly prints Hello?',
    options: [
      'print(Hello)',
      'print("Hello")',
      'echo("Hello")',
      'show("Hello")',
    ],
    answerIndex: 1,
    explanation: 'Text should be enclosed in quotation marks.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'Which brackets are used in print("Hi")?',
    options: ['Square brackets', 'Curly brackets', 'Parentheses', 'Angle brackets'],
    answerIndex: 2,
    explanation: 'Python function calls use parentheses ().',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'What does print(5) display?',
    options: ['"5"', '5', 'print', 'Nothing'],
    answerIndex: 1,
    explanation: 'The number 5 is displayed without quotation marks.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'Which statement is correct in Python?',
    options: [
      'Print("Hi")',
      'PRINT("Hi")',
      'print("Hi")',
      'display("Hi")',
    ],
    answerIndex: 2,
    explanation: 'Python uses the lowercase function name print().',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'What is printed by print("Python")?',
    options: ['Python', '"Python"', 'print', 'An error'],
    answerIndex: 0,
    explanation: 'The quotation marks are not included in the displayed text.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'Can print() display numbers?',
    options: ['Yes', 'No', 'Only negative numbers', 'Only decimals'],
    answerIndex: 0,
    explanation: 'print() can display text, numbers and other values.',
  ),

  // Predict the Output
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\nprint("Hello")',
    options: ['Hello', '"Hello"', 'print("Hello")', 'Error'],
    answerIndex: 0,
    explanation: 'print() displays Hello without the quotation marks.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\nprint(10)',
    options: ['"10"', '10', 'One', 'Error'],
    answerIndex: 1,
    explanation: 'The integer 10 is displayed.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\nprint("CodeQuest")',
    options: ['Code', 'Quest', 'CodeQuest', 'Error'],
    answerIndex: 2,
    explanation: 'The complete string CodeQuest is displayed.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\nprint(2 + 3)',
    options: ['23', '5', '2 + 3', 'Error'],
    answerIndex: 1,
    explanation: 'Python evaluates 2 + 3 and displays 5.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\nprint("Hi", "Sam")',
    options: ['HiSam', 'Hi Sam', '"Hi" "Sam"', 'Error'],
    answerIndex: 1,
    explanation: 'print() separates multiple values with a space by default.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\nprint("A")\nprint("B")',
    options: ['AB on one line', 'A then B on separate lines', 'B only', 'Error'],
    answerIndex: 1,
    explanation: 'Each print() call normally ends with a newline.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\nprint(4 * 2)',
    options: ['42', '6', '8', 'Error'],
    answerIndex: 2,
    explanation: 'The multiplication result is 8.',
  ),

  // Find the Error
  LessonQuizQuestion(
    type: QuizQuestionType.findError,
    question: 'Which line has a syntax error?',
    options: [
      'print("Hello")',
      'print(10)',
      'print("Hello)',
      'print(2 + 3)',
    ],
    answerIndex: 2,
    explanation: 'The closing quotation mark is missing.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.findError,
    question: 'Which line uses the wrong function name?',
    options: [
      'print("Hi")',
      'print(7)',
      'Print("Hi")',
      'print(3 + 2)',
    ],
    answerIndex: 2,
    explanation: 'Python is case-sensitive. Use lowercase print().',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.findError,
    question: 'Which line is missing a closing parenthesis?',
    options: [
      'print("Hi")',
      'print(5',
      'print(7)',
      'print("OK")',
    ],
    answerIndex: 1,
    explanation: 'The opening parenthesis must have a closing parenthesis.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.findError,
    question: 'Which line has unmatched quotation marks?',
    options: [
      'print("Cat")',
      'print("Dog")',
      'print("Bird)',
      'print("Fish")',
    ],
    answerIndex: 2,
    explanation: 'The string needs a closing quotation mark.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.findError,
    question: 'Which line calls an undefined function for printing?',
    options: [
      'print("Hi")',
      'print(3)',
      'prnt("Hi")',
      'print(4 + 1)',
    ],
    answerIndex: 2,
    explanation: 'prnt is misspelled. The correct name is print.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.findError,
    question: 'Which line has an extra closing parenthesis?',
    options: [
      'print("Hi")',
      'print(3)',
      'print("Hi"))',
      'print(2 + 2)',
    ],
    answerIndex: 2,
    explanation: 'There is one extra closing parenthesis at the end.',
  ),
];

const List<LessonQuizQuestion> variablesLessonQuestions = [
  // MCQ
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'What is a variable used for?',
    options: [
      'To store a value',
      'To close a program',
      'To print only text',
      'To create a comment',
    ],
    answerIndex: 0,
    explanation: 'A variable stores data that can be used in a program.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'Which symbol assigns a value to a variable?',
    options: ['==', '=', '!=', '>'],
    answerIndex: 1,
    explanation: 'The single equals sign = assigns a value.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'Which is a valid variable name?',
    options: ['2name', 'my-name', 'my_name', 'my name'],
    answerIndex: 2,
    explanation: 'An underscore is allowed in a Python variable name.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'Are name and Name the same variable in Python?',
    options: [
      'Yes, always',
      'No, Python is case-sensitive',
      'Only in loops',
      'Only for numbers',
    ],
    answerIndex: 1,
    explanation: 'Python treats uppercase and lowercase letters differently.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'Which statement stores the text Suman in name?',
    options: [
      'name == "Suman"',
      '"Suman" = name',
      'name = "Suman"',
      'name : "Suman"',
    ],
    answerIndex: 2,
    explanation: 'Use name = "Suman" to assign this string to name.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'Which value can a Python variable store?',
    options: ['Only integers', 'Only text', 'Different data types', 'Only True or False'],
    answerIndex: 2,
    explanation: 'Variables can refer to strings, numbers, lists and other values.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.mcq,
    question: 'What happens in x = 10 followed by x = 20?',
    options: [
      'x remains 10',
      'x becomes 20',
      'x becomes 30',
      'Python always shows an error',
    ],
    answerIndex: 1,
    explanation: 'The second assignment replaces the value stored in x.',
  ),

  // PREDICT THE OUTPUT
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\nx = 10\nprint(x)',
    options: ['x', '10', '"x"', 'Error'],
    answerIndex: 1,
    explanation: 'print(x) displays the value stored in x.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\nname = "Alex"\nprint(name)',
    options: ['name', 'Alex', '"name"', 'Error'],
    answerIndex: 1,
    explanation: 'The variable contains the string Alex.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\nx = 2\nx = x + 3\nprint(x)',
    options: ['2', '3', '5', '6'],
    answerIndex: 2,
    explanation: 'The new value is 2 + 3, which equals 5.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\na = 4\nb = 6\nprint(a + b)',
    options: ['46', '10', '2', '24'],
    answerIndex: 1,
    explanation: 'Both variables contain numbers, so 4 + 6 equals 10.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\nvalue = 7\nprint(value * 2)',
    options: ['72', '9', '14', '7'],
    answerIndex: 2,
    explanation: 'The value 7 is multiplied by 2 to produce 14.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\nx = 5\ny = 2\nprint(x - y)',
    options: ['7', '3', '52', '10'],
    answerIndex: 1,
    explanation: '5 minus 2 equals 3.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.predictOutput,
    question: 'What is the output?\nx = 1\nx = 9\nprint(x)',
    options: ['1', '9', '10', 'Error'],
    answerIndex: 1,
    explanation: 'The second assignment changes x to 9.',
  ),

  // FIND THE ERROR
  LessonQuizQuestion(
    type: QuizQuestionType.findError,
    question: 'Which line has invalid assignment syntax?',
    options: [
      'x = 5',
      'name = "Sam"',
      '5 = x',
      'age = 18',
    ],
    answerIndex: 2,
    explanation: 'A literal number cannot be used as the assignment target.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.findError,
    question: 'Which variable name is invalid?',
    options: ['student1', '_score', 'student_name', 'student-name'],
    answerIndex: 3,
    explanation: 'A hyphen is not allowed in a Python variable name.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.findError,
    question: 'Which line is missing a closing quotation mark?',
    options: [
      'name = "Aman"',
      'city = "Agra',
      'colour = "Blue"',
      'word = "Python"',
    ],
    answerIndex: 1,
    explanation: 'The string Agra needs a closing quotation mark.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.findError,
    question: 'Which line tries to use an undefined variable?',
    options: [
      'x = 5\nprint(x)',
      'age = 18\nprint(age)',
      'print(score)',
      'name = "Sam"\nprint(name)',
    ],
    answerIndex: 2,
    explanation: 'score has not been assigned a value in this example.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.findError,
    question: 'Which line starts a variable name with a digit?',
    options: [
      'marks1 = 90',
      '_marks = 90',
      '1marks = 90',
      'marks = 90',
    ],
    answerIndex: 2,
    explanation: 'Python variable names cannot begin with a digit.',
  ),
  LessonQuizQuestion(
    type: QuizQuestionType.findError,
    question: 'Which line uses == instead of assignment =?',
    options: [
      'age = 18',
      'name = "Riya"',
      'score == 50',
      'total = 100',
    ],
    answerIndex: 2,
    explanation: '== compares values. Use = when assigning a value.',
  ),
];

