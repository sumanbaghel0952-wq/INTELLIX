import 'logical_reasoning.dart';
import 'coding_decoding.dart';
import 'number_series.dart';
import 'pattern_challenge.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'lesson_quiz.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadSavedProgress();
  runApp(const CodeQuestApp());
}

// ==================== THEME ====================

const Color backgroundColor = Color(0xFF0B1020);
const Color cardColor = Color(0xFF151C30);
const Color purpleColor = Color(0xFF8B5CF6);
const Color blueColor = Color(0xFF38BDF8);
const Color greenColor = Color(0xFF34D399);
const Color goldColor = Color(0xFFFBBF24);

// ==================== SAVED PROGRESS ====================

final ValueNotifier<int> xpNotifier = ValueNotifier<int>(0);

final ValueNotifier<int> completedLessonsNotifier =
    ValueNotifier<int>(0);

final Set<String> completedLessonTitles = <String>{};

Future<void> loadSavedProgress() async {
  final prefs = await SharedPreferences.getInstance();

  xpNotifier.value = prefs.getInt('codequest_xp') ?? 0;

  final lessons =
      prefs.getStringList('codequest_completed_lessons') ??
          <String>[];

  completedLessonTitles
    ..clear()
    ..addAll(lessons);

  completedLessonsNotifier.value = completedLessonTitles.length;
}

Future<void> saveProgress() async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.setInt('codequest_xp', xpNotifier.value);

  await prefs.setStringList(
    'codequest_completed_lessons',
    completedLessonTitles.toList(),
  );
}

// ==================== LEVEL SYSTEM ====================

class LevelInfo {
  final int number;
  final String name;
  final int startXp;
  final int targetXp;

  const LevelInfo({
    required this.number,
    required this.name,
    required this.startXp,
    required this.targetXp,
  });
}

LevelInfo levelInfoForXp(int xp) {
  if (xp < 100) {
    return const LevelInfo(
      number: 1,
      name: 'Beginner',
      startXp: 0,
      targetXp: 100,
    );
  }

  if (xp < 300) {
    return const LevelInfo(
      number: 2,
      name: 'Code Explorer',
      startXp: 100,
      targetXp: 300,
    );
  }

  if (xp < 600) {
    return const LevelInfo(
      number: 3,
      name: 'Python Pro',
      startXp: 300,
      targetXp: 600,
    );
  }

  return const LevelInfo(
    number: 4,
    name: 'Python Master',
    startXp: 600,
    targetXp: 600,
  );
}

// ==================== PYTHON LESSONS ====================

class Lesson {
  final String title;
  final String subtitle;
  final String explanation;
  final String code;

  const Lesson({
    required this.title,
    required this.subtitle,
    required this.explanation,
    required this.code,
  });
}

const List<Lesson> pythonLessons = [
  Lesson(
    title: 'Print Your First Message',
    subtitle: 'Learn the print() function',
    explanation:
        'The print() function displays text or values on the screen. '
        'Text is written inside quotation marks.',
    code: 'print("Hello World")',
  ),
  Lesson(
    title: 'Variables',
    subtitle: 'Store information',
    explanation:
        'A variable stores a value. You can give it a name '
        'and use it later in your program.',
    code: 'name = "Alex"\nage = 18\nprint(name)\nprint(age)',
  ),
  Lesson(
    title: 'Maths Operators',
    subtitle: 'Perform calculations',
    explanation:
        'Python supports addition, subtraction, multiplication '
        'and division.',
    code: 'print(5 + 3)\nprint(10 - 4)\nprint(3 * 2)\nprint(8 / 2)',
  ),
  Lesson(
    title: 'User Input',
    subtitle: 'Get information from the user',
    explanation:
        'The input() function lets a user enter information.',
    code: 'name = input("Enter your name: ")\nprint(name)',
  ),
  Lesson(
    title: 'If and Else',
    subtitle: 'Make decisions',
    explanation:
        'An if-else statement executes different code depending '
        'on whether a condition is true or false.',
    code:
        'age = 18\nif age >= 18:\n    print("Adult")\nelse:\n    print("Minor")',
  ),
  Lesson(
    title: 'If Elif Else',
    subtitle: 'Check multiple conditions',
    explanation: 'Use elif to check additional conditions.',
    code:
        'marks = 75\nif marks >= 90:\n    print("A")\nelif marks >= 60:\n    print("B")\nelse:\n    print("C")',
  ),
  Lesson(
    title: 'For Loop',
    subtitle: 'Repeat instructions',
    explanation:
        'A for loop repeats a block of code for each item in a sequence.',
    code: 'for i in range(1, 6):\n    print(i)',
  ),
  Lesson(
    title: 'While Loop',
    subtitle: 'Repeat while a condition is true',
    explanation:
        'A while loop continues while its condition is true.',
    code:
        'i = 1\nwhile i <= 5:\n    print(i)\n    i += 1',
  ),
  Lesson(
    title: 'Lists',
    subtitle: 'Store multiple values',
    explanation:
        'A list stores multiple items using square brackets.',
    code: 'fruits = ["Apple", "Mango", "Banana"]\nprint(fruits)',
  ),
  Lesson(
    title: 'Access List Items',
    subtitle: 'Read items using indexes',
    explanation:
        'List indexes start at zero. Index 0 refers to the first item.',
    code:
        'colors = ["Red", "Blue", "Green"]\nprint(colors[0])\nprint(colors[1])',
  ),
  Lesson(
    title: 'List Methods',
    subtitle: 'Add and remove items',
    explanation:
        'append() adds an item, while remove() removes a matching item.',
    code:
        'numbers = [10, 20, 30]\nnumbers.append(40)\nnumbers.remove(20)\nprint(numbers)',
  ),
  Lesson(
    title: 'Tuples',
    subtitle: 'Learn ordered collections',
    explanation:
        'A tuple stores ordered items that cannot be reassigned.',
    code: 'point = (10, 20)\nprint(point)\nprint(point[0])',
  ),
  Lesson(
    title: 'Sets',
    subtitle: 'Work with unique values',
    explanation: 'A set stores unique items.',
    code:
        'numbers = {1, 2, 2, 3, 4}\nprint(numbers)\nnumbers.add(5)\nprint(numbers)',
  ),
  Lesson(
    title: 'Dictionaries',
    subtitle: 'Store key-value pairs',
    explanation:
        'A dictionary stores keys and corresponding values.',
    code:
        'student = {"name": "Alex", "age": 18}\nprint(student["name"])\nprint(student["age"])',
  ),
  Lesson(
    title: 'Strings',
    subtitle: 'Work with text',
    explanation:
        'A string is text enclosed in quotation marks.',
    code:
        'word = "Python"\nprint(word[0])\nprint(word[1])\nprint(len(word))',
  ),
  Lesson(
    title: 'String Methods',
    subtitle: 'Modify and inspect text',
    explanation: 'upper(), lower() and replace() process strings.',
    code:
        'word = "python"\nprint(word.upper())\nprint(word.lower())\nprint(word.replace("p", "P"))',
  ),
  Lesson(
    title: 'Functions',
    subtitle: 'Organize reusable code',
    explanation: 'Functions are reusable blocks defined with def.',
    code: 'def greet():\n    print("Hello!")\ngreet()',
  ),
  Lesson(
    title: 'Function Parameters',
    subtitle: 'Pass information to functions',
    explanation: 'Parameters allow functions to receive information.',
    code:
        'def greet(name):\n    print("Hello", name)\ngreet("Alex")',
  ),
  Lesson(
    title: 'Return Values',
    subtitle: 'Send results back',
    explanation: 'return sends a result back to the calling code.',
    code:
        'def add(a, b):\n    return a + b\nresult = add(4, 6)\nprint(result)',
  ),
  Lesson(
    title: 'Break and Continue',
    subtitle: 'Control loops',
    explanation:
        'break exits a loop; continue skips the current iteration.',
    code:
        'for i in range(1, 6):\n    if i == 3:\n        continue\n    print(i)',
  ),
];

// ==================== CODING GAME QUESTIONS ====================

class GameQuestion {
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  const GameQuestion({
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });
}

const List<GameQuestion> outputQuestions = [
  GameQuestion(
    question: 'What is the output of print(2 + 3)?',
    options: ['23', '5', '2 + 3', 'Error'],
    answerIndex: 1,
    explanation: '2 + 3 equals 5.',
  ),
  GameQuestion(
    question: 'What does print("Hello") display?',
    options: ['Hello', '"Hello"', 'print', 'Nothing'],
    answerIndex: 0,
    explanation: 'print() displays text without its quotation marks.',
  ),
  GameQuestion(
    question: 'What is the output of print(10 - 4)?',
    options: ['14', '104', '6', '4'],
    answerIndex: 2,
    explanation: '10 - 4 equals 6.',
  ),
  GameQuestion(
    question: 'What is the output of print(3 * 4)?',
    options: ['7', '12', '34', '1'],
    answerIndex: 1,
    explanation: '3 multiplied by 4 equals 12.',
  ),
  GameQuestion(
    question: 'What is the output of print(8 / 2)?',
    options: ['4', '4.0', '82', '2'],
    answerIndex: 1,
    explanation: 'Python 3 division with / gives 4.0.',
  ),
];

const List<GameQuestion> fixCodeQuestions = [
  GameQuestion(
    question: 'Which line correctly prints Hello?',
    options: [
      'print(Hello)',
      'print("Hello")',
      'echo("Hello")',
      'Print("Hello")',
    ],
    answerIndex: 1,
    explanation: 'Text needs quotation marks and Python uses print().',
  ),
  GameQuestion(
    question: 'Which line stores 5 in x?',
    options: ['5 = x', 'x == 5', 'x = 5', 'x:5'],
    answerIndex: 2,
    explanation: 'Use = to assign a value.',
  ),
  GameQuestion(
    question: 'Which if statement has correct syntax?',
    options: [
      'if x > 3',
      'if x > 3:',
      'if (x > 3)',
      'if x > 3 then:',
    ],
    answerIndex: 1,
    explanation: 'A Python if statement ends with a colon.',
  ),
  GameQuestion(
    question: 'Which line correctly adds a and b?',
    options: [
      'a + b = total',
      'total == a + b',
      'total = a + b',
      'total := a plus b',
    ],
    answerIndex: 2,
    explanation: 'Use total = a + b.',
  ),
  GameQuestion(
    question: 'Which line correctly defines a function?',
    options: [
      'function greet():',
      'def greet():',
      'greet def():',
      'def greet()',
    ],
    answerIndex: 1,
    explanation: 'Python functions use def and a colon.',
  ),
];

const List<GameQuestion> logicQuestions = [
  GameQuestion(
    question: 'If x = 4, is x > 2 true or false?',
    options: ['True', 'False', '4', 'Error'],
    answerIndex: 0,
    explanation: '4 is greater than 2.',
  ),
  GameQuestion(
    question: 'What is the final value of x?\nx = 2\nx = x + 3',
    options: ['2', '3', '5', '6'],
    answerIndex: 2,
    explanation: 'The new value is 2 + 3 = 5.',
  ),
  GameQuestion(
    question: 'What does len([2, 4, 6]) return?',
    options: ['2', '3', '6', '4'],
    answerIndex: 1,
    explanation: 'The list contains three items.',
  ),
  GameQuestion(
    question: 'Which condition checks whether x equals 5?',
    options: ['x = 5', 'x == 5', 'x != 5', 'x > 5'],
    answerIndex: 1,
    explanation: '== compares values for equality.',
  ),
  GameQuestion(
    question: 'What numbers does range(3) produce?',
    options: ['1, 2, 3', '0, 1, 2', '0, 1, 2, 3', '3 only'],
    answerIndex: 1,
    explanation: 'range(3) produces 0, 1 and 2.',
  ),
];
// ==================== REASONING GAME QUESTIONS ====================

// PATTERN CHALLENGE

const patternEasyQuestions = <GameQuestion>[
  GameQuestion(
    question: 'Find the next number: 2, 4, 6, 8, ?',
    options: ['9', '10', '12', '14'],
    answerIndex: 1,
    explanation: 'Add 2 each time.',
  ),
  GameQuestion(
    question: 'Complete the pattern: A, B, A, B, ?',
    options: ['C', 'B', 'A', 'D'],
    answerIndex: 2,
    explanation: 'A and B alternate, so A comes next.',
  ),
  GameQuestion(
    question: 'Circle, Square, Circle, Square, ?',
    options: ['Circle', 'Triangle', 'Square', 'Star'],
    answerIndex: 0,
    explanation: 'The two shapes alternate.',
  ),
];

const patternMediumQuestions = <GameQuestion>[
  GameQuestion(
    question: 'Find the next number: 3, 6, 12, 24, ?',
    options: ['36', '42', '48', '50'],
    answerIndex: 2,
    explanation: 'Multiply by 2 each time.',
  ),
  GameQuestion(
    question: 'Find the missing number: 1, 4, 9, 16, ?',
    options: ['20', '24', '25', '36'],
    answerIndex: 2,
    explanation: 'These are squares: 1, 4, 9, 16, 25.',
  ),
  GameQuestion(
    question: 'Find the next number: 2, 5, 10, 17, ?',
    options: ['24', '26', '27', '28'],
    answerIndex: 1,
    explanation: 'Add 3, 5, 7 and then 9.',
  ),
];

const patternHardQuestions = <GameQuestion>[
  GameQuestion(
    question: 'Find the next number: 1, 2, 6, 24, ?',
    options: ['48', '96', '100', '120'],
    answerIndex: 3,
    explanation: 'Multiply by 2, 3, 4 and then 5.',
  ),
  GameQuestion(
    question: 'Find the next number: 2, 6, 12, 20, 30, ?',
    options: ['36', '40', '42', '44'],
    answerIndex: 2,
    explanation: 'The additions are 4, 6, 8, 10 and then 12.',
  ),
  GameQuestion(
    question: 'Find the next number: 5, 11, 23, 47, ?',
    options: ['91', '93', '95', '97'],
    answerIndex: 2,
    explanation: 'Multiply by 2 and add 1.',
  ),
];

// NUMBER SERIES

const numberEasyQuestions = <GameQuestion>[
  GameQuestion(
    question: 'What comes next? 5, 10, 15, 20, ?',
    options: ['22', '24', '25', '30'],
    answerIndex: 2,
    explanation: 'Add 5.',
  ),
  GameQuestion(
    question: 'What comes next? 3, 6, 9, 12, ?',
    options: ['13', '14', '15', '18'],
    answerIndex: 2,
    explanation: 'Add 3.',
  ),
  GameQuestion(
    question: 'What comes next? 10, 20, 30, 40, ?',
    options: ['45', '50', '55', '60'],
    answerIndex: 1,
    explanation: 'Add 10.',
  ),
];

const numberMediumQuestions = <GameQuestion>[
  GameQuestion(
    question: 'What comes next? 81, 27, 9, 3, ?',
    options: ['0', '1', '2', '6'],
    answerIndex: 1,
    explanation: 'Divide by 3 each time.',
  ),
  GameQuestion(
    question: 'What comes next? 7, 10, 16, 25, ?',
    options: ['34', '35', '36', '37'],
    answerIndex: 3,
    explanation: 'Add 3, 6, 9 and then 12.',
  ),
  GameQuestion(
    question: 'What comes next? 4, 9, 16, 25, ?',
    options: ['30', '32', '36', '49'],
    answerIndex: 2,
    explanation: 'These are 2², 3², 4², 5² and then 6².',
  ),
];

const numberHardQuestions = <GameQuestion>[
  GameQuestion(
    question: 'What comes next? 1, 1, 2, 3, 5, 8, ?',
    options: ['11', '12', '13', '15'],
    answerIndex: 2,
    explanation: 'Add the previous two numbers: 5 + 8 = 13.',
  ),
  GameQuestion(
    question: 'What comes next? 2, 6, 18, 54, ?',
    options: ['108', '162', '180', '216'],
    answerIndex: 1,
    explanation: 'Multiply by 3.',
  ),
  GameQuestion(
    question: 'What comes next? 1, 4, 10, 19, 31, ?',
    options: ['40', '43', '46', '49'],
    answerIndex: 2,
    explanation: 'Add 3, 6, 9, 12 and then 15.',
  ),
];

// CODING-DECODING

const codingEasyQuestions = <GameQuestion>[
  GameQuestion(
    question: 'If CAT becomes DBU, how does DOG become coded?',
    options: ['EPH', 'CNG', 'FQI', 'DPI'],
    answerIndex: 0,
    explanation: 'Move every letter one step forward.',
  ),
  GameQuestion(
    question: 'If A = 1, B = 2 and C = 3, what is D?',
    options: ['2', '3', '4', '5'],
    answerIndex: 2,
    explanation: 'D is the fourth letter.',
  ),
  GameQuestion(
    question: 'If SUN becomes TVO, how does MOON become coded?',
    options: ['NPPO', 'NPPN', 'MPPO', 'OPPQ'],
    answerIndex: 0,
    explanation: 'Move every letter one step forward.',
  ),
];

const codingMediumQuestions = <GameQuestion>[
  GameQuestion(
    question: 'If BOOK becomes CPPL, how does PEN become coded?',
    options: ['QFO', 'ODM', 'QEN', 'RFO'],
    answerIndex: 0,
    explanation: 'P becomes Q, E becomes F and N becomes O.',
  ),
  GameQuestion(
    question: 'If A = 1, B = 2 and so on, what is the value of CODE?',
    options: ['25', '26', '27', '28'],
    answerIndex: 2,
    explanation: 'C + O + D + E = 3 + 15 + 4 + 5 = 27.',
  ),
  GameQuestion(
    question: 'If each letter moves one step forward, how does CHAIR change?',
    options: ['DIBJS', 'DIBJR', 'CIBJS', 'EJCJS'],
    answerIndex: 0,
    explanation: 'Move C, H, A, I and R forward by one letter.',
  ),
];

const codingHardQuestions = <GameQuestion>[
  GameQuestion(
    question: 'Move every letter in CODE two steps forward.',
    options: ['EQFG', 'DPEF', 'EQFE', 'FQHG'],
    answerIndex: 0,
    explanation: 'C→E, O→Q, D→F and E→G.',
  ),
  GameQuestion(
    question: 'If Z = 1, Y = 2 and X = 3, what is W?',
    options: ['3', '4', '5', '23'],
    answerIndex: 1,
    explanation: 'Counting backwards from Z makes W the fourth letter.',
  ),
  GameQuestion(
    question: 'Replace each letter with its opposite alphabet letter. CAT becomes?',
    options: ['XZG', 'XZT', 'WZG', 'YZG'],
    answerIndex: 0,
    explanation: 'C↔X, A↔Z and T↔G. Therefore CAT becomes XZG.',
  ),
];

// LOGICAL REASONING

const reasoningEasyQuestions = <GameQuestion>[
  GameQuestion(
    question: 'A is taller than B. B is taller than C. Who is shortest?',
    options: ['A', 'B', 'C', 'Cannot say'],
    answerIndex: 2,
    explanation: 'A is taller than B, and B is taller than C.',
  ),
  GameQuestion(
    question: 'You face North and turn right. Which direction are you facing?',
    options: ['West', 'East', 'South', 'North'],
    answerIndex: 1,
    explanation: 'Right from North points East.',
  ),
  GameQuestion(
    question: 'All roses are flowers. All flowers are plants. Are roses plants?',
    options: ['Yes', 'No', 'Cannot say', 'Only some'],
    answerIndex: 0,
    explanation: 'Roses are flowers, and the flowers are plants.',
  ),
];

const reasoningMediumQuestions = <GameQuestion>[
  GameQuestion(
    question: 'Riya is Amit’s sister. Amit is Neha’s brother. How is Riya related to Neha?',
    options: ['Sister', 'Mother', 'Aunt', 'Cousin'],
    answerIndex: 0,
    explanation: 'Riya and Neha are both siblings of Amit.',
  ),
  GameQuestion(
    question: 'Walk 5 m North, then 5 m East. Where are you from the start?',
    options: ['North-West', 'South-East', 'North-East', 'South-West'],
    answerIndex: 2,
    explanation: 'You are both north and east of your starting point.',
  ),
  GameQuestion(
    question: 'All cats are animals. Some animals are pets. Must all cats be pets?',
    options: ['Yes', 'No', 'All cats are pets', 'Cannot be animals'],
    answerIndex: 1,
    explanation: 'The statements do not establish that all cats are pets.',
  ),
];

const reasoningHardQuestions = <GameQuestion>[
  GameQuestion(
    question: 'If yesterday was Monday, what day is the day after tomorrow?',
    options: ['Tuesday', 'Wednesday', 'Thursday', 'Friday'],
    answerIndex: 2,
    explanation: 'Today is Tuesday, so the day after tomorrow is Thursday.',
  ),
  GameQuestion(
    question: 'All engineers are graduates. Some graduates are artists. Are some engineers definitely artists?',
    options: ['Definitely yes', 'Definitely no', 'Not necessarily', 'All artists are engineers'],
    answerIndex: 2,
    explanation: 'The statements do not establish whether engineers are artists.',
  ),
  GameQuestion(
    question: 'You face South, turn left, then left again. Which direction now?',
    options: ['North', 'East', 'West', 'South'],
    answerIndex: 0,
    explanation: 'From South, left is East; left once more is North.',
  ),
];

// ==================== APP ====================

class CodeQuestApp extends StatelessWidget {
  const CodeQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Intellix',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purpleColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}
// ==================== MAIN NAVIGATION ====================

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {
  int selectedIndex = 0;

  final List<Widget> pages = const [
    HomeScreen(),
    LessonsScreen(),
    GamesHubScreen(),
    ProgressScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        height: 76,
        backgroundColor: const Color(0xFF101224),
        indicatorColor: const Color(0xFF49406D),
        labelBehavior:
            NavigationDestinationLabelBehavior.alwaysShow,
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Learn',
          ),
          NavigationDestination(
            icon: Icon(Icons.sports_esports_outlined),
            selectedIcon: Icon(Icons.sports_esports_rounded),
            label: 'Games',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}

// ==================== GAME HELPERS ====================
void openGame(
  BuildContext context,
  String title,
  List<GameQuestion> questions,
) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => GameScreen(
        title: title,
        questions: questions,
      ),
    ),
  );
}

Future<void> chooseDifficulty(
  BuildContext context, {
  required String title,
  required List<GameQuestion> easy,
  required List<GameQuestion> medium,
  required List<GameQuestion> hard,
}) async {
  final level = await showModalBottomSheet<int>(
    context: context,
    backgroundColor: cardColor,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Choose your difficulty',
                style: TextStyle(color: Colors.white60),
              ),
              const SizedBox(height: 18),
              ListTile(
                leading: const Icon(
                  Icons.sentiment_satisfied_alt,
                  color: greenColor,
                ),
                title: const Text('Easy'),
                subtitle: const Text('Beginner questions'),
                onTap: () => Navigator.pop(sheetContext, 0),
              ),
              ListTile(
                leading: const Icon(
                  Icons.psychology,
                  color: blueColor,
                ),
                title: const Text('Medium'),
                subtitle: const Text('Intermediate questions'),
                onTap: () => Navigator.pop(sheetContext, 1),
              ),
              ListTile(
                leading: const Icon(
                  Icons.local_fire_department,
                  color: Colors.orangeAccent,
                ),
                title: const Text('Hard'),
                subtitle: const Text('Challenging questions'),
                onTap: () => Navigator.pop(sheetContext, 2),
              ),
            ],
          ),
        ),
      );
    },
  );

  if (level == null || !context.mounted) return;

  final questions = level == 0
      ? easy
      : level == 1
          ? medium
          : hard;

  openGame(
    context,
    '$title - ${level == 0 ? 'Easy' : level == 1 ? 'Medium' : 'Hard'}',
    questions,
  );
}

// ==================== GAMES HUB ====================

class GamesHubScreen extends StatelessWidget {
  const GamesHubScreen({super.key});

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Coding & Reasoning Games')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          sectionTitle('CODING GAMES'),
          ChallengeTile(
            icon: Icons.quiz_rounded,
            title: 'Predict the Output',
            subtitle: 'Guess what the code prints',
            color: purpleColor,
            onTap: () => openGame(
              context,
              'Predict the Output',
              outputQuestions,
            ),
          ),
          ChallengeTile(
            icon: Icons.bug_report_rounded,
            title: 'Fix the Code',
            subtitle: 'Choose the correct code',
            color: greenColor,
            onTap: () => openGame(
              context,
              'Fix the Code',
              fixCodeQuestions,
            ),
          ),
          ChallengeTile(
            icon: Icons.extension_rounded,
            title: 'Logic Builder',
            subtitle: 'Practise programming logic',
            color: goldColor,
            onTap: () => openGame(
              context,
              'Logic Builder',
              logicQuestions,
            ),
          ),

          sectionTitle('REASONING ARENA'),

          ChallengeTile(
            icon: Icons.grid_view_rounded,
            title: 'Pattern Challenge',
            subtitle: 'Find the missing item or number',
            color: purpleColor,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PatternLevelMapScreen(
                    onXpEarned: (points) async {
                      xpNotifier.value += points;
                      await saveProgress();
                    },
                  ),
                ),
              );
            },
          ),
          ChallengeTile(
            icon: Icons.format_list_numbered,
            title: 'Number Series',
            subtitle: 'Discover number sequence rules',
            color: blueColor,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NumberSeriesLevelMapScreen(
                    onXpEarned: (points) async {
                      xpNotifier.value += points;
                      await saveProgress();
                    },
                  ),
                ),
              );
            },
          ),
          ChallengeTile(
            icon: Icons.code_rounded,
            title: 'Coding-Decoding',
            subtitle: 'Unlock levels and crack hidden codes',
            color: greenColor,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CodingDecodingLevelMapScreen(
                    onXpEarned: (points) async {
                      xpNotifier.value += points;
                      await saveProgress();
                    },
                  ),
                ),
              );
            },
          ),
          ChallengeTile(
            icon: Icons.psychology_rounded,
            title: 'Logical Reasoning',
            subtitle: 'Unlock levels and sharpen your logic',
            color: goldColor,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LogicalReasoningLevelMapScreen(
                    onXpEarned: (points) async {
                      xpNotifier.value += points;
                      await saveProgress();
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ==================== PROGRESS SCREEN ====================

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  Widget badgeCard({
    required String title,
    required String requirement,
    required bool unlocked,
    required IconData icon,
  }) {
    return Card(
      color: cardColor,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 36,
              color: unlocked ? goldColor : Colors.white30,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              unlocked ? 'UNLOCKED' : requirement,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: unlocked ? greenColor : Colors.white54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Progress')),
      body: ValueListenableBuilder<int>(
        valueListenable: xpNotifier,
        builder: (context, xp, child) {
          final info = levelInfoForXp(xp);
          final maxLevel = info.number == 4;
          final progress = maxLevel
              ? 1.0
              : ((xp - info.startXp) /
                      (info.targetXp - info.startXp))
                  .clamp(0.0, 1.0)
                  .toDouble();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                size: 64,
                color: goldColor,
              ),
              const SizedBox(height: 12),
              const Text(
                'YOUR CODING JOURNEY',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 22),
              Card(
                color: cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$xp XP',
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text('Level ${info.number} • ${info.name}'),
                      const SizedBox(height: 18),
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        color: purpleColor,
                        backgroundColor: Colors.white12,
                      ),
                      const SizedBox(height: 9),
                      Text(
                        maxLevel
                            ? 'Maximum level reached!'
                            : '${info.targetXp - xp} XP to next level',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'LESSON PROGRESS',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ValueListenableBuilder<int>(
                valueListenable: completedLessonsNotifier,
                builder: (context, completed, child) {
                  final p = (completed / pythonLessons.length)
                      .clamp(0.0, 1.0)
                      .toDouble();

                  return Card(
                    color: cardColor,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$completed of ${pythonLessons.length} lessons completed',
                          ),
                          const SizedBox(height: 12),
                          LinearProgressIndicator(
                            value: p,
                            minHeight: 8,
                            color: greenColor,
                            backgroundColor: Colors.white12,
                          ),
                          const SizedBox(height: 8),
                          Text('${(p * 100).round()}% complete'),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 22),
              const Text(
                'ACHIEVEMENTS',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              ValueListenableBuilder<int>(
                valueListenable: completedLessonsNotifier,
                builder: (context, completed, child) {
                  return GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.05,
                    children: [
                      badgeCard(
                        title: 'First Steps',
                        requirement: 'Complete 1 lesson',
                        unlocked: completed >= 1,
                        icon: Icons.flag_rounded,
                      ),
                      badgeCard(
                        title: 'Lesson Explorer',
                        requirement: 'Complete 5 lessons',
                        unlocked: completed >= 5,
                        icon: Icons.explore_rounded,
                      ),
                      badgeCard(
                        title: 'Python Starter',
                        requirement: 'Complete 20 lessons',
                        unlocked: completed >= 20,
                        icon: Icons.school_rounded,
                      ),
                      badgeCard(
                        title: 'XP Collector',
                        requirement: 'Earn 100 XP',
                        unlocked: xp >= 100,
                        icon: Icons.stars_rounded,
                      ),
                      badgeCard(
                        title: 'Code Champion',
                        requirement: 'Earn 300 XP',
                        unlocked: xp >= 300,
                        icon: Icons.emoji_events_rounded,
                      ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void openLesson(BuildContext context, Lesson lesson) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LessonDetailScreen(lesson: lesson),
      ),
    );
  }

  void openLessons(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const LessonsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFF181A2D);
    const muted = Color(0xFFAAAAC5);
    const lavender = Color(0xFFB9A2FF);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            // Header and live XP counter.
            Row(
              children: [
                Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF9B78FF), Color(0xFF5358E8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(17),
                boxShadow: [
  BoxShadow(
    color: purpleColor.withValues(alpha: 0.30),
    blurRadius: 18,
    offset: const Offset(0, 6),
  ),
],
                  ),
                  child: const Icon(
                    Icons.code_rounded,
                    color: Colors.white,
                    size: 31,
                  ),
                ),
                const SizedBox(width: 13),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Intellix',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Learn. Play. Level Up.',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ],
                  ),
                ),
                ValueListenableBuilder<int>(
                  valueListenable: xpNotifier,
                  builder: (context, xp, child) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF25213B),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF554581),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            color: Color(0xFFFFD166),
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$xp XP',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: Color(0xFFFFD166),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Hero banner.
            Container(
              padding: const EdgeInsets.all(23),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF30215F),
                    Color(0xFF242B63),
                    Color(0xFF172344),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: const Color(0xFF6556A5).withOpacity(0.55),
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -12,
                    top: 8,
                    child: Container(
                      height: 105,
                      width: 105,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: lavender.withOpacity(0.08),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 7,
                    top: 27,
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      size: 61,
                      color: lavender.withOpacity(0.65),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.09),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.rocket_launch_rounded,
                              color: Color(0xFFFFD166),
                              size: 15,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'YOUR CODING JOURNEY',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 21),
                      const Text(
                        'Ready to\nlevel up?',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          height: 1.12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Learn Python, sharpen your logic\n'
                        'and conquer new challenges.',
                        style: TextStyle(
                          color: Color(0xFFD0CDEB),
                          fontSize: 13,
                          height: 1.65,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF79E3B2),
                            size: 17,
                          ),
                          SizedBox(width: 7),
                          Text(
                            'Learn something new today',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Current level card.
            ValueListenableBuilder<int>(
              valueListenable: xpNotifier,
              builder: (context, xp, child) {
                final info = levelInfoForXp(xp);
                final maxLevel = info.number == 4;
                final progress = maxLevel
                    ? 1.0
                    : ((xp - info.startXp) /
                            (info.targetXp - info.startXp))
                        .clamp(0.0, 1.0)
                        .toDouble();

                return Container(
                  padding: const EdgeInsets.all(21),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF34344F)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 42,
                            width: 42,
                            decoration: BoxDecoration(
                              color: purpleColor.withOpacity(0.17),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.military_tech_rounded,
                              color: lavender,
                              size: 25,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'YOUR CURRENT LEVEL',
                                  style: TextStyle(
                                    color: muted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Keep progressing',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: purpleColor.withOpacity(0.17),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'LVL ${info.number}',
                              style: const TextStyle(
                                color: lavender,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Text(
                        info.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 15),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          color: lavender,
                          backgroundColor: const Color(0xFF303047),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            color: Color(0xFFFFD166),
                            size: 17,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              maxLevel
                                  ? 'Highest level reached!'
                                  : '${info.targetXp - xp} XP to the next level',
                              style: const TextStyle(
                                color: muted,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Text(
                            '${(progress * 100).round()}%',
                            style: const TextStyle(
                              color: lavender,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 27),

            // Continue learning.
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Pick up where you left off',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Icon(
                  Icons.menu_book_rounded,
                  color: lavender.withOpacity(0.8),
                  size: 23,
                ),
              ],
            ),
            const SizedBox(height: 14),
            ValueListenableBuilder<int>(
              valueListenable: completedLessonsNotifier,
              builder: (context, completed, child) {
                final allCompleted = pythonLessons.every(
                  (lesson) => completedLessonTitles.contains(lesson.title),
                );
                final next = pythonLessons.firstWhere(
                  (lesson) => !completedLessonTitles.contains(lesson.title),
                  orElse: () => pythonLessons.first,
                );

                return Container(
                  padding: const EdgeInsets.all(19),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(23),
                    border: Border.all(color: const Color(0xFF34344F)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 49,
                            width: 49,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFF3678E8),
                                  Color(0xFF684BE7),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Icon(
                              Icons.code_rounded,
                              color: Colors.white,
                              size: 27,
                            ),
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  allCompleted
                                      ? 'GREAT ACHIEVEMENT'
                                      : 'PYTHON LESSONS',
                                  style: const TextStyle(
                                    color: lavender,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  allCompleted
                                      ? 'All lessons completed!'
                                      : next.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 19),
                      SizedBox(
                        width: double.infinity,
                        height: 49,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF7860E8),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          onPressed: () {
                            if (allCompleted) {
                              openLessons(context);
                            } else {
                              openLesson(context, next);
                            }
                          },
                          icon: Icon(
                            allCompleted
                                ? Icons.replay_rounded
                                : Icons.play_arrow_rounded,
                          ),
                          label: Text(
                            allCompleted
                                ? 'Review a Lesson'
                                : 'Continue Learning',
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 18),

            // Lesson progress.
            ValueListenableBuilder<int>(
              valueListenable: completedLessonsNotifier,
              builder: (context, completed, child) {
                final progress = (completed / pythonLessons.length)
                    .clamp(0.0, 1.0)
                    .toDouble();

                return Container(
                  padding: const EdgeInsets.all(19),
                  decoration: BoxDecoration(
                    color: const Color(0xFF172C2B),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: const Color(0xFF28504B)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.track_changes_rounded,
                            color: Color(0xFF79E3B2),
                            size: 23,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Your learning progress',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            '${(progress * 100).round()}%',
                            style: const TextStyle(
                              color: Color(0xFF79E3B2),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 9,
                          color: const Color(0xFF79E3B2),
                          backgroundColor: const Color(0xFF294340),
                        ),
                      ),
                      const SizedBox(height: 11),
                      Text(
                        '$completed of ${pythonLessons.length} lessons completed',
                        style: const TextStyle(
                          color: Color(0xFFB7DCD2),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            // Quick play section.
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Quick Play',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: purpleColor.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'CHALLENGES',
                    style: TextStyle(
                      color: lavender,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            const Text(
              'Practice your skills through fun coding games.',
              style: TextStyle(color: muted, fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 16),
            ChallengeTile(
              icon: Icons.quiz_rounded,
              title: 'Predict the Output',
              subtitle: 'Guess what the code prints',
              color: purpleColor,
              onTap: () => openGame(
                context,
                'Predict the Output',
                outputQuestions,
              ),
            ),
            const SizedBox(height: 12),
            ChallengeTile(
              icon: Icons.grid_view_rounded,
              title: 'Pattern Challenge',
              subtitle: 'Find the next item in a pattern',
              color: blueColor,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PatternLevelMapScreen(
                      onXpEarned: (points) async {
                        xpNotifier.value += points;
                        await saveProgress();
                      },
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 22),
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: lavender.withOpacity(0.7),
                    size: 21,
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Small steps. Smarter coding.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== CHALLENGE TILE ====================

class ChallengeTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const ChallengeTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: color, size: 27),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.white54,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// ==================== LESSONS SCREEN ====================

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Learn Python')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'YOUR FIRST STEPS',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Choose a lesson and start learning.',
            style: TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 22),
          ValueListenableBuilder<int>(
            valueListenable: completedLessonsNotifier,
            builder: (context, completed, child) {
              return Column(
                children: [
                  for (int i = 0; i < pythonLessons.length; i++)
                    Card(
                      color: cardColor,
                      margin: const EdgeInsets.only(bottom: 14),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(14),
                        leading: CircleAvatar(
                          backgroundColor:
                              purpleColor.withValues(alpha: 0.2),
                          child: completedLessonTitles
                                  .contains(pythonLessons[i].title)
                              ? const Icon(Icons.check, color: greenColor)
                              : Text('${i + 1}'),
                        ),
                        title: Text(
                          pythonLessons[i].title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(pythonLessons[i].subtitle),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => LessonDetailScreen(
                                lesson: pythonLessons[i],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

// ==================== LESSON DETAIL ====================

class LessonDetailScreen extends StatelessWidget {
  final Lesson lesson;

  const LessonDetailScreen({
    super.key,
    required this.lesson,
  });

  Future<void> completeLesson(BuildContext context) async {
    if (completedLessonTitles.contains(lesson.title)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have already completed this lesson.'),
        ),
      );
      return;
    }

    completedLessonTitles.add(lesson.title);
    completedLessonsNotifier.value = completedLessonTitles.length;
    xpNotifier.value += 10;

    await saveProgress();

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Lesson completed! +10 XP'),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isCompleted =
        completedLessonTitles.contains(lesson.title);

    // These question lists are defined in lesson_quiz.dart.
    List<LessonQuizQuestion>? quizQuestions;

    if (lesson.title == 'Print Your First Message') {
      quizQuestions = printLessonQuestions;
    } else if (lesson.title == 'Variables') {
      quizQuestions = variablesLessonQuestions;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Python Lesson')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Icon(
            Icons.school_rounded,
            size: 48,
            color: blueColor,
          ),
          const SizedBox(height: 18),
          Text(
            lesson.title,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            lesson.explanation,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 26),
          const Text(
            'CODE EXAMPLE',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white10),
            ),
            child: SelectableText(
              lesson.code,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 16,
                color: Color(0xFF86EFAC),
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Read the example and practise it in a Python editor.',
            style: TextStyle(
              color: Colors.white60,
              height: 1.5,
            ),
          ),
          if (quizQuestions != null) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LessonQuizScreen(
                        lessonTitle: lesson.title,
                        questions: quizQuestions!,
                        onFinished: (score, total) async {
                          xpNotifier.value += score * 2;
                          await saveProgress();
                        },
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.quiz_rounded),
                label: const Text('Start Lesson Quiz'),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: isCompleted
                ? null
                : () => completeLesson(context),
            icon: Icon(
              isCompleted
                  ? Icons.check_circle
                  : Icons.task_alt,
            ),
            label: Text(
              isCompleted
                  ? 'Lesson Already Completed'
                  : 'Mark as Completed (+10 XP)',
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back to Lessons'),
          ),
        ],
      ),
    );
  }
}

// ==================== GAME SCREEN ====================

class GameScreen extends StatefulWidget {
  final String title;
  final List<GameQuestion> questions;

  const GameScreen({
    super.key,
    required this.title,
    required this.questions,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int questionIndex = 0;
  int score = 0;
  int? selectedIndex;
  bool isChecked = false;

  Future<void> checkOrContinue() async {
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

    xpNotifier.value += score * 10;
    await saveProgress();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GameResultScreen(
          title: widget.title,
          score: score,
          total: widget.questions.length,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(
          child: Text('No questions available.'),
        ),
      );
    }

    final question = widget.questions[questionIndex];

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Text(
            'QUESTION ${questionIndex + 1} OF ${widget.questions.length}',
            style: const TextStyle(color: Colors.white60),
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: (questionIndex + 1) / widget.questions.length,
          ),
          const SizedBox(height: 28),
          Text(
            question.question,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),
          for (int i = 0; i < question.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton(
                onPressed: isChecked
                    ? null
                    : () => setState(() => selectedIndex = i),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  alignment: Alignment.centerLeft,
                  side: BorderSide(
                    color: isChecked && i == question.answerIndex
                        ? greenColor
                        : isChecked && i == selectedIndex
                            ? Colors.redAccent
                            : i == selectedIndex
                                ? purpleColor
                                : Colors.white24,
                  ),
                ),
                child: Text(
                  '${String.fromCharCode(65 + i)}. ${question.options[i]}',
                ),
              ),
            ),
          if (isChecked) ...[
            const SizedBox(height: 8),
            Text(
              selectedIndex == question.answerIndex
                  ? 'Correct! Well done!'
                  : 'Correct answer: ${question.options[question.answerIndex]}',
              style: TextStyle(
                fontSize: 16,
                color: selectedIndex == question.answerIndex
                    ? greenColor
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
            onPressed:
                selectedIndex == null ? null : checkOrContinue,
            child: Text(
              !isChecked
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

// ==================== GAME RESULTS ====================

class GameResultScreen extends StatelessWidget {
  final String title;
  final int score;
  final int total;

  const GameResultScreen({
    super.key,
    required this.title,
    required this.score,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$title Results')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                size: 76,
                color: goldColor,
              ),
              const SizedBox(height: 20),
              const Text(
                'Challenge Complete!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Your score: $score / $total',
                style: const TextStyle(fontSize: 22),
              ),
              const SizedBox(height: 8),
              Text(
                'You earned ${score * 10} XP!',
                style: const TextStyle(
                  color: greenColor,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  Navigator.popUntil(
                    context,
                    (route) => route.isFirst,
                  );
                },
                child: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
