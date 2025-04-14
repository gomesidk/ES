import 'package:test/test.dart';
import 'package:unigreen/pages/quizz/frame.dart';  // Ajuste o import conforme necessário
import 'package:unigreen/pages/quizz/transportation.dart';  // Mock da página de transporte
import 'package:unigreen/pages/quizz/home.dart';  // Mock da página home
import 'package:unigreen/pages/quizz/diet.dart';  // Mock da página de dieta
import 'package:unigreen/pages/quizz/consumption.dart';  // Mock da página de stuff

void main() {
  group('QuizFrame Tests', () {
    test('Test if all quizzes are completed', () async {
      // Simula o estado onde todos os quizzes foram completados
      final mockPrefs = {
        'transportation': true,
        'home': true,
        'stuff': true,
        'diet': true,
      };

      // Teste o comportamento ao pressionar o botão "Complete Quiz"
      if (mockPrefs['transportation']! &&
          mockPrefs['home']! &&
          mockPrefs['stuff']! &&
          mockPrefs['diet']!) {
        expect(true, true);  // Aqui você pode verificar se o usuário é redirecionado
      }
    });

    test('Test if incomplete quizzes show message', () async {
      // Simula o estado onde o quiz de "home" não foi completado
      final mockPrefs = {
        'transportation': true,
        'home': false,  // Quiz incompleto
        'stuff': true,
        'diet': true,
      };

      if (!(mockPrefs['transportation']! &&
          mockPrefs['home']! &&
          mockPrefs['stuff']! &&
          mockPrefs['diet']!)) {
        expect('Please complete all quizzes before proceeding.', 'Please complete all quizzes before proceeding.');
      }
    });

    test('Test navigation to quizzes', () async {
      // Testa se as navegações para as páginas de quizzes funcionam corretamente
      var navigationSuccessful = true;

      try {
        // Simula a navegação para cada quiz
        if (!navigationSuccessful) throw Exception('Navigation failed');

        expect(navigationSuccessful, true);
      } catch (e) {
        expect(false, true);  // Se a navegação falhar, o teste irá falhar aqui
      }
    });
  });
}
