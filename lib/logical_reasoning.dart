import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color _lrCard = Color(0xFF151C30);
const Color _lrPurple = Color(0xFF8B5CF6);
const Color _lrGreen = Color(0xFF34D399);
const Color _lrGold = Color(0xFFFBBF24);

class LogicalQuestion {
  final String question;
  final List<String> options;
  final int answerIndex;
  final String explanation;

  const LogicalQuestion({
    required this.question,
    required this.options,
    required this.answerIndex,
    required this.explanation,
  });
}

class LogicalResult {
  final int score;
  final int total;

  const LogicalResult({
    required this.score,
    required this.total,
  });

  bool get passed => score >= 7;
}

// ==================== QUESTION HELPER ====================

LogicalQuestion _makeQuestion({
  required String question,
  required String answer,
  required List<String> distractors,
  required String explanation,
  required int rotation,
}) {
  final options = <String>[
    answer,
    ...distractors.where((value) => value != answer),
  ];

  while (options.length < 4) {
    options.add('None of these');
  }

  final uniqueOptions = options.take(4).toList();
  final shift = rotation % 4;

  final arranged = <String>[
    ...uniqueOptions.skip(shift),
    ...uniqueOptions.take(shift),
  ];

  return LogicalQuestion(
    question: question,
    options: arranged,
    answerIndex: arranged.indexOf(answer),
    explanation: explanation,
  );
}

// ==================== QUESTION GENERATOR ====================

List<LogicalQuestion> buildLogicalQuestions(int level) {
  final questions = <LogicalQuestion>[];

  const directions = ['North', 'East', 'South', 'West'];
  const days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  const subjects = [
    'robots',
    'machines',
    'devices',
    'animals',
    'mammals',
    'living things',
    'flowers',
    'plants',
    'vehicles',
    'transport',
  ];

  const people = [
    'A',
    'B',
    'C',
    'D',
    'P',
    'Q',
    'R',
    'S',
  ];

  for (int i = 0; i < 10; i++) {
    final mode = (i + level - 1) % 6;
    final rotation = i + level;
    late LogicalQuestion question;

    switch (mode) {
      // 1. NUMBER SERIES
      case 0:
        final start = 2 + i + level;
        final step = 2 + level;

        final sequence = List.generate(
          4,
          (index) => start + index * step,
        );

        final answer = start + 4 * step;

        question = _makeQuestion(
          question: 'Find the next number:\n'
              '${sequence.join(', ')}, ?',
          answer: '$answer',
          distractors: [
            '${answer + 1}',
            '${answer - 1}',
            '${answer + step}',
          ],
          explanation: 'Add $step to each number. '
              'The next number is $answer.',
          rotation: rotation,
        );
        break;

      // 2. DIRECTION SENSE
      case 1:
        final startIndex = (i + level) % 4;
        final turns = level < 4 ? 1 + (i % 2) : 2 + (i % 2);
        final turnRight = (i + level).isEven;

        final finalIndex = (startIndex +
                (turnRight ? turns : -turns) +
                8) %
            4;

        final startDirection = directions[startIndex];
        final answer = directions[finalIndex];
        final turnWord = turnRight ? 'right' : 'left';

        question = _makeQuestion(
          question: 'You are facing $startDirection. '
              'Turn $turnWord $turns time(s). '
              'Which direction are you facing?',
          answer: answer,
          distractors: directions
              .where((direction) => direction != answer)
              .toList(),
          explanation: 'After turning $turnWord $turns time(s) '
              'from $startDirection, you face $answer.',
          rotation: rotation,
        );
        break;

      // 3. LOGICAL STATEMENTS
      case 2:
        final first = subjects[(i + level) % subjects.length];
        final middle =
            subjects[(i + level + 2) % subjects.length];
        var last = subjects[(i + level + 4) % subjects.length];

        if (last == first || last == middle) {
          last = 'living things';
        }

        question = _makeQuestion(
          question: 'All $first are $middle. '
              'All $middle are $last. '
              'Which statement must be true?',
          answer: 'All $first are $last.',
          distractors: [
            'All $last are $first.',
            'No $first are $last.',
            'All $middle are $first.',
          ],
          explanation: 'If every $first belongs to the '
              '$middle group, and every $middle belongs to '
              'the $last group, then all $first are $last.',
          rotation: rotation,
        );
        break;

      // 4. ORDER AND COMPARISON
      case 3:
        final count = level >= 5 ? 4 : 3;
        final start = i % 5;
        final group = List.generate(
          count,
          (index) => people[start + index],
        );

        final statements = <String>[];

        for (int j = 0; j < group.length - 1; j++) {
          statements.add(
            '${group[j]} is taller than ${group[j + 1]}',
          );
        }

        final shortest = group.last;

        question = _makeQuestion(
          question: '${statements.join('. ')}. '
              'Who is the shortest?',
          answer: shortest,
          distractors: [
            group.first,
            group[1],
            'Cannot be determined',
          ],
          explanation: 'The height order is '
              '${group.join(' > ')}. '
              '$shortest is the shortest.',
          rotation: rotation,
        );
        break;

      // 5. DAYS AND CALENDAR REASONING
      case 4:
        final todayIndex = (i + level) % 7;
        final daysLater = 2 + ((i + level) % 5);
        final answerIndex = (todayIndex + daysLater) % 7;

        final answer = days[answerIndex];

        question = _makeQuestion(
          question: 'If today is ${days[todayIndex]}, '
              'what day will it be after $daysLater days?',
          answer: answer,
          distractors: [
            days[(answerIndex + 1) % 7],
            days[(answerIndex + 2) % 7],
            days[(answerIndex + 6) % 7],
          ],
          explanation: 'Count forward $daysLater days '
              'from ${days[todayIndex]}. The answer is $answer.',
          rotation: rotation,
        );
        break;

      // 6. ALPHABET REASONING
      default:
        final position = (i * 2 + level * 3) % 22;
        final shift = level >= 7 ? 3 : level >= 4 ? 2 : 1;

        final letter = letters[position];
        final answer = letters[position + shift];

        question = _makeQuestion(
          question: 'If each letter moves $shift step(s) '
              'forward in the alphabet, what does $letter become?',
          answer: answer,
          distractors: [
            letters[position + shift - 1],
            letters[position + shift + 1],
            letters[position + shift + 2],
          ],
          explanation: 'Move $letter forward $shift step(s). '
              'The answer is $answer.',
          rotation: rotation,
        );
        break;
    }

    questions.add(question);
  }

  return questions;
}

// ==================== LEVEL MAP ====================

class LogicalReasoningLevelMapScreen extends StatefulWidget {
  final Future<void> Function(int points) onXpEarned;

  const LogicalReasoningLevelMapScreen({
    super.key,
    required this.onXpEarned,
  });

  @override
  State<LogicalReasoningLevelMapScreen> createState() =>
      _LogicalReasoningLevelMapScreenState();
}

class _LogicalReasoningLevelMapScreenState
    extends State<LogicalReasoningLevelMapScreen> {
  static const String _unlockKey =
      'intellix_logical_unlocked_level';

  static const String _completedKey =
      'intellix_logical_completed_levels';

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

    final saved =
        prefs.getStringList(_completedKey) ?? <String>[];

    final completed = <int>{};

    for (final value in saved) {
      final number = int.tryParse(value);

      if (number != null && number >= 1 && number <= 10) {
        completed.add(number);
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

    final levels = _completed.map((e) => '$e').toList()..sort();

    await prefs.setStringList(_completedKey, levels);
  }

  Future<void> _openLevel(int level) async {
    final result = await Navigator.push<LogicalResult>(
      context,
      MaterialPageRoute(
        builder: (_) => LogicalReasoningQuizScreen(level: level),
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

      if (level == _highestUnlocked && level < 10) {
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
              : 'Level passed again!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Logical Reasoning')),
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
                        Icons.psychology_rounded,
                        size: 42,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'LOGIC MASTER',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Train your brain with directions, '
                        'patterns, comparisons and logic.',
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
                          color: _lrGold,
                          backgroundColor: Colors.white24,
                          minHeight: 8,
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
                          : _lrCard,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        onTap: unlocked ? () => _openLevel(level) : null,
                        borderRadius: BorderRadius.circular(18),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: completed
                                  ? _lrGreen.withValues(alpha: 0.5)
                                  : unlocked
                                      ? _lrPurple.withValues(alpha: 0.5)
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
                                    ? _lrGreen
                                    : unlocked
                                        ? _lrPurple
                                        : Colors.white30,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'LEVEL $level',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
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
                                      ? _lrGreen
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
                  'answers to pass. The first pass gives 30 XP.',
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

class LogicalReasoningQuizScreen extends StatefulWidget {
  final int level;

  const LogicalReasoningQuizScreen({
    super.key,
    required this.level,
  });

  @override
  State<LogicalReasoningQuizScreen> createState() =>
      _LogicalReasoningQuizScreenState();
}

class _LogicalReasoningQuizScreenState
    extends State<LogicalReasoningQuizScreen> {
  late final List<LogicalQuestion> _questions;

  int _questionIndex = 0;
  int _score = 0;
  int? _selectedIndex;
  bool _answerChecked = false;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _questions = buildLogicalQuestions(widget.level);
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
      LogicalResult(score: _score, total: _questions.length),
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
                  color: passed ? _lrGold : _lrPurple,
                  size: 82,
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
                      ? 'Great work! Return to the map to save progress.'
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
        title: Text('Logical Reasoning · Level ${widget.level}'),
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
                  color: _lrGold,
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
              color: _lrCard,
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
                        ? _lrGreen
                        : _answerChecked && i == _selectedIndex
                            ? Colors.redAccent
                            : i == _selectedIndex
                                ? _lrPurple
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
                  : 'Correct answer: '
                      '${question.options[question.answerIndex]}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _selectedIndex == question.answerIndex
                    ? _lrGreen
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