import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/widgets/question.dart';

void main() {
  group('QuestionPage Widget Tests', () {
    testWidgets('button text shows "Next Question" if isLastQuestion is false',
            (WidgetTester tester) async {
          const question = 'What is your favorite color?';
          final choices = {'Red': 1, 'Blue': 2};

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: QuestionPage(
                  question: question,
                  choices: choices,
                  isLastQuestion: false,
                  onNext: (_) {},
                ),
              ),
            ),
          );

          // Tap a choice to enable the button
          await tester.tap(find.text('Red'));
          await tester.pump();

          // Expect button to show 'Next Question'
          expect(find.text('Next Question'), findsOneWidget);
          expect(find.text('Finish Quiz'), findsNothing);
        });

    testWidgets('button text shows "Finish Quiz" if isLastQuestion is true',
            (WidgetTester tester) async {
          final question = 'What is your favorite color?';
          final choices = {'Red': 1, 'Blue': 2};

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: QuestionPage(
                  question: question,
                  choices: choices,
                  isLastQuestion: true,
                  onNext: (_) {},
                ),
              ),
            ),
          );

          // Tap a choice to enable the button
          await tester.tap(find.text('Blue'));
          await tester.pump();

          // Expect button to show 'Finish Quiz'
          expect(find.text('Finish Quiz'), findsOneWidget);
          expect(find.text('Next Question'), findsNothing);
        });

    testWidgets('button is disabled when no choice is selected',
            (WidgetTester tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: QuestionPage(
                  question: 'Test Q',
                  choices: {'A': 1, 'B': 2},
                  isLastQuestion: false,
                  onNext: (_) {},
                ),
              ),
            ),
          );

          final ElevatedButton button = tester.widget(find.byType(ElevatedButton));
          expect(button.onPressed, isNull);
        });

    testWidgets('onNext is called with correct choice on button press',
            (WidgetTester tester) async {
          Map<String, int>? selectedAnswer;

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: QuestionPage(
                  question: 'Choose one:',
                  choices: {'Option 1': 42, 'Option 2': 17},
                  isLastQuestion: false,
                  onNext: (choice) {
                    selectedAnswer = choice;
                  },
                ),
              ),
            ),
          );

          await tester.tap(find.text('Option 2'));
          await tester.pump();

          await tester.tap(find.text('Next Question'));
          await tester.pump();

          expect(selectedAnswer, {'Option 2': 17});
        });
  });
}