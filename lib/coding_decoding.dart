import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color _cdCard = Color(0xFF151C30);
const Color _cdPurple = Color(0xFF8B5CF6);
const Color _cdGreen = Color(0xFF34D399);
const Color _cdGold = Color(0xFFFBBF24);

class CodingQuestion {
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  const CodingQuestion({
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });
}

class CodingResult {
  final int score;
  final int total;

  const CodingResult({
    required this.score,
    required this.total,
  });

  bool get passed => score >= 7;
}

// ==================== CODING HELPERS ====================

const List<String> _cdWords = [
  'CAT',
  'DOG',
  'BOOK',
  'PEN',
  'SUN',
  'MOON',
  'CODE',
  'JAVA',
  'BIRD',
  'STAR',
];

String _shiftWord(String word, int shift) {
  final result = StringBuffer();

  for (final character in word.toUpperCase().split('')) {
    final code = character.codeUnitAt(0);

    if (code >= 65 && code <= 90) {
      final position = code - 65;
      final shifted = (position + shift) % 26;
      result.write(String.fromCharCode(65 + shifted));
    } else {
      result.write(character);
    }
  }

  return result.toString();
}

String _oppositeWord(String word) {
  final result = StringBuffer();

  for (final character in word.toUpperCase().split('')) {
    final code = character.codeUnitAt(0);

    if (code >= 65 && code <= 90) {
      result.write(String.fromCharCode(90 - (code - 65)));
    } else {
      result.write(character);
    }
  }

  return result.toString();
}

int _letterValueSum(String word) {
  var total = 0;

  for (final character in word.toUpperCase().split('')) {
    total += character.codeUnitAt(0) - 64;
  }

  return total;
}

List<String> _stringOptions(List<String> options) {
  final unique = <String>[];

  for (final option in options) {
    if (!unique.contains(option)) {
      unique.add(option);
    }
  }

  var extraShift = 5;

  while (unique.length < 4) {
    final candidate = _shiftWord(options[2], extraShift);
    if (!unique.contains(candidate)) {
      unique.add(candidate);
    }
    extraShift++;
  }

  return unique.take(4).toList();
}

List<String> _numberOptions(int answer) {
  final values = <int>[
    answer - 3,
    answer + 5,
    answer,
    answer + 2,
  ];

  return values.map((value) => value.toString()).toList();
}

// ==================== QUESTION GENERATOR ====================

List<CodingQuestion> buildCodingQuestions(int level) {
  final questions = <CodingQuestion>[];

  for (int i = 0; i < 10; i++) {
    final word = _cdWords[(level * 3 + i) % _cdWords.length];

    final shift = level <= 2
        ? 1 + ((level + i) % 2)
        : level <= 4
            ? 2 + ((level + i) % 3)
            : 1 + ((level + i) % 5);

    late String prompt;
    late List<String> options;
    late String explanation;

    // Levels 1-2: Basic forward coding.
    // Levels 3-4: Forward coding and alphabet values.
    // Levels 5-6: Opposite alphabet and alphabet values.
    // Levels 7-8: Decoding and alphabet values.
    // Levels 9-10: Combined coding rules.

    int mode;

    if (level <= 2) {
      mode = 0;
    } else if (level <= 4) {
      mode = i % 3 == 0 ? 1 : 0;
    } else if (level <= 6) {
      mode = i.isEven ? 2 : 1;
    } else if (level <= 8) {
      mode = i % 3 == 0 ? 1 : 3;
    } else {
      mode = 4;
    }

    switch (mode) {
      case 0:
        final answer = _shiftWord(word, shift);

        prompt = 'If every letter in $word moves '
            '$shift step(s) forward, what is the code?';

        options = _stringOptions([
          _shiftWord(word, shift - 1),
          _shiftWord(word, shift + 1),
          answer,
          _shiftWord(word, shift + 2),
        ]);

        explanation = 'Move each letter $shift step(s) forward '
            'in the alphabet. The answer is $answer.';
        break;

      case 1:
        final answer = _letterValueSum(word);

        prompt = 'Using A = 1, B = 2, ..., Z = 26, '
            'what is the total value of $word?';

        options = _numberOptions(answer);

        explanation = 'Add the alphabet positions of each letter '
            'in $word. The total is $answer.';
        break;

      case 2:
        final answer = _oppositeWord(word);

        prompt = 'Using opposite alphabet letters '
            '(A ↔ Z, B ↔ Y, C ↔ X), what does $word become?';

        options = _stringOptions([
          _shiftWord(answer, 1),
          _shiftWord(answer, 2),
          answer,
          _shiftWord(answer, 3),
        ]);

        explanation = 'Replace each letter with its opposite '
            'in the alphabet. The answer is $answer.';
        break;

      case 3:
        final encoded = _shiftWord(word, shift);

        prompt = 'A word was coded as $encoded by moving '
            'each letter $shift step(s) forward. '
            'What was the original word?';

        options = _stringOptions([
          _shiftWord(encoded, -(shift - 1)),
          _shiftWord(encoded, -(shift + 1)),
          _shiftWord(encoded, -shift),
          _shiftWord(encoded, -(shift + 2)),
        ]);

        explanation = 'Move each coded letter $shift step(s) '
            'backward to recover $word.';
        break;

      default:
        final opposite = _oppositeWord(word);
        final answer = _shiftWord(opposite, shift);

        prompt = 'First replace every letter of $word with '
            'its opposite alphabet letter, then move each '
            'letter $shift step(s) forward. What is the final code?';

        options = _stringOptions([
          _shiftWord(opposite, shift + 1),
          _shiftWord(opposite, shift + 2),
          answer,
          _shiftWord(opposite, shift + 3),
        ]);

        explanation = 'First apply opposite-alphabet coding, '
            'then move each letter $shift step(s) forward. '
            'The final code is $answer.';
        break;
    }

    questions.add(
      CodingQuestion(
        question: prompt,
        options: options,
        answerIndex: 2,
        explanation: explanation,
      ),
    );
  }

  return questions;
}

// ==================== LEVEL MAP ====================

class CodingDecodingLevelMapScreen extends StatefulWidget {
  final Future<void> Function(int points) onXpEarned;

  const CodingDecodingLevelMapScreen({
    super.key,
    required this.onXpEarned,
  });

  @override
  State<CodingDecodingLevelMapScreen> createState() =>
      _CodingDecodingLevelMapScreenState();
}

class _CodingDecodingLevelMapScreenState
    extends State<CodingDecodingLevelMapScreen> {
  static const String _unlockKey =
      'intellix_coding_unlocked_level';

  static const String _completedKey =
      'intellix_coding_completed_levels';

  int _highestUnlocked = 1;
  final Set<int> _completed = <int>{};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();

    final unlocked =
        (prefs.getInt(_unlockKey) ?? 1).clamp(1, 10).toInt();

    final saved = prefs.getStringList(_completedKey) ?? <String>[];

    final completed = <int>{};

    for (final value in saved) {
      final level = int.tryParse(value);
      if (level != null && level >= 1 && level <= 10) {
        completed.add(level);
      }
    }

    if (!mounted) return;

    setState(() {
      _highestUnlocked = unlocked;
      _completed
        ..clear()
        ..addAll(completed);
      _loading = false;
    });
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(_unlockKey, _highestUnlocked);

    final levels = _completed.map((e) => e.toString()).toList()
      ..sort();

    await prefs.setStringList(_completedKey, levels);
  }

  Future<void> _openLevel(int level) async {
    final result = await Navigator.push<CodingResult>(
      context,
      MaterialPageRoute(
        builder: (_) => CodingDecodingQuizScreen(level: level),
      ),
    );

    if (!mounted || result == null) return;

    if (!result.passed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Score: ${result.score}/10. '
            'Pass karne ke liye 7 correct chahiye.',
          ),
        ),
      );
      return;
    }

    final firstCompletion = !_completed.contains(level);

    setState(() {
      _completed.add(level);

      if (_highestUnlocked == level && level < 10) {
        _highestUnlocked = level + 1;
      }
    });

    await _saveProgress();

    if (firstCompletion) {
      await widget.onXpEarned(30);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          firstCompletion
              ? 'Level passed! +30 XP earned.'
              : 'Level passed again! Good work.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Coding-Decoding')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF6539CF),
                        Color(0xFF2463EB),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.code_rounded,
                        size: 42,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'CODE BREAKER',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Decode hidden rules, crack letter patterns '
                        'and sharpen your reasoning.',
                        style: TextStyle(
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        '${_completed.length}/10 levels completed',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: _completed.length / 10,
                          minHeight: 8,
                          color: _cdGold,
                          backgroundColor: Colors.white24,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'LEVEL MAP',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 10,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.15,
                  ),
                  itemBuilder: (context, index) {
                    final level = index + 1;
                    final unlocked = level <= _highestUnlocked;
                    final completed = _completed.contains(level);

                    return Material(
                      color: completed
                          ? const Color(0xFF123B32)
                          : _cdCard,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: unlocked ? () => _openLevel(level) : null,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: completed
                                  ? _cdGreen.withValues(alpha: 0.5)
                                  : unlocked
                                      ? _cdPurple.withValues(alpha: 0.5)
                                      : Colors.white10,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                completed
                                    ? Icons.check_circle_rounded
                                    : unlocked
                                        ? Icons.play_circle_fill_rounded
                                        : Icons.lock_rounded,
                                size: 34,
                                color: completed
                                    ? _cdGreen
                                    : unlocked
                                        ? _cdPurple
                                        : Colors.white30,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'LEVEL $level',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                completed
                                    ? 'COMPLETED'
                                    : unlocked
                                        ? 'TAP TO PLAY'
                                        : 'LOCKED',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: completed
                                      ? _cdGreen
                                      : unlocked
                                          ? Colors.white70
                                          : Colors.white30,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                const Text(
                  'Each level has 10 questions. Get at least 7 correct '
                  'answers to pass. First-time completion awards 30 XP.',
                  style: TextStyle(
                    color: Colors.white60,
                    height: 1.5,
                  ),
                ),
              ],
            ),
    );
  }
}

// ==================== QUIZ SCREEN ====================

class CodingDecodingQuizScreen extends StatefulWidget {
  final int level;

  const CodingDecodingQuizScreen({
    super.key,
    required this.level,
  });

  @override
  State<CodingDecodingQuizScreen> createState() =>
      _CodingDecodingQuizScreenState();
}

class _CodingDecodingQuizScreenState
    extends State<CodingDecodingQuizScreen> {
  late final List<CodingQuestion> _questions;

  int _questionIndex = 0;
  int _score = 0;
  int? _selectedIndex;
  bool _answerChecked = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _questions = buildCodingQuestions(widget.level);
  }

  void _checkOrNext() {
    final question = _questions[_questionIndex];

    if (!_answerChecked) {
      if (_selectedIndex == null) return;

      setState(() {
        _answerChecked = true;

        if (_selectedIndex == question.answerIndex) {
          _score++;
        }
      });

      return;
    }

    if (_questionIndex < _questions.length - 1) {
      setState(() {
        _questionIndex++;
        _selectedIndex = null;
        _answerChecked = false;
      });
    } else {
      setState(() => _finished = true);
    }
  }

  void _returnToMap() {
    Navigator.pop(
      context,
      CodingResult(
        score: _score,
        total: _questions.length,
      ),
    );
  }

  void _retry() {
    setState(() {
      _questionIndex = 0;
      _score = 0;
      _selectedIndex = null;
      _answerChecked = false;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      final passed = _score >= 7;

      return Scaffold(
        appBar: AppBar(
          title: Text('Level ${widget.level} Results'),
          automaticallyImplyLeading: false,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  passed
                      ? Icons.emoji_events_rounded
                      : Icons.psychology_rounded,
                  size: 82,
                  color: passed ? _cdGold : _cdPurple,
                ),
                const SizedBox(height: 22),
                Text(
                  passed ? 'LEVEL PASSED!' : 'KEEP PRACTISING!',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Your score: $_score/10',
                  style: const TextStyle(fontSize: 23),
                ),
                const SizedBox(height: 10),
                Text(
                  passed
                      ? 'Great work! Return to the map to save your progress.'
                      : 'You need at least 7 correct answers. '
                          'Review the explanations and try again.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _returnToMap,
                    icon: const Icon(Icons.map_rounded),
                    label: const Text('Back to Level Map'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _retry,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Try Again'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = _questions[_questionIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Coding-Decoding · Level ${widget.level}'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'QUESTION ${_questionIndex + 1} OF 10',
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Score: $_score',
                style: const TextStyle(
                  color: _cdGold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (_questionIndex + 1) / 10,
            minHeight: 7,
          ),
          const SizedBox(height: 26),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _cdCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white10),
            ),
            child: Text(
              question.question,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 22),
          for (int i = 0; i < question.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OutlinedButton(
                onPressed: _answerChecked
                    ? null
                    : () => setState(() => _selectedIndex = i),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.all(16),
                  side: BorderSide(
                    color: _answerChecked && i == question.answerIndex
                        ? _cdGreen
                        : _answerChecked && i == _selectedIndex
                            ? Colors.redAccent
                            : i == _selectedIndex
                                ? _cdPurple
                                : Colors.white24,
                  ),
                ),
                child: Text(
                  '${String.fromCharCode(65 + i)}. ${question.options[i]}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          if (_answerChecked) ...[
            const SizedBox(height: 8),
            Text(
              _selectedIndex == question.answerIndex
                  ? 'Correct! Well done!'
                  : 'Correct answer: ${question.options[question.answerIndex]}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _selectedIndex == question.answerIndex
                    ? _cdGreen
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
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _selectedIndex == null ? null : _checkOrNext,
              child: Text(
                !_answerChecked
                    ? 'Check Answer'
                    : _questionIndex == 9
                        ? 'See Results'
                        : 'Next Question',
              ),
            ),
          ),
        ],
      ),
    );
  }
}