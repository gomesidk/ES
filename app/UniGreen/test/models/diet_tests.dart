import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/pages/quizz/diet.dart'; // Ajuste o caminho conforme necessário
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() {
  group('DietQuiz Tests', () {
    late DietState dietState;
    late SharedPreferences mockSharedPreferences;
    late FirebaseFirestore mockFirestore;

    setUp(() {
      // Inicializar mocks
      mockSharedPreferences = SharedPreferences.getInstance() as SharedPreferences;
      mockFirestore = FirebaseFirestore.instance;

      // Criar instância do estado
      dietState = DietState();

      // Adicionar dados de exemplo para os testes
      dietState.answers = [
        {'Every day': 5},
        {'Every day': -5},
        {'Every day': -5},
        {'Vegetarian/Vegan': -10},
        {'I always try to reuse or compost': -5},
        {'Every day': 5},
        {'Everyday': -5},
        {'Everyday': 5}
      ];
    });

    test('Calculate total score correctly', () {
      // Teste se o total está sendo calculado corretamente
      final total = dietState.CalculateTotal();
      expect(total, -10);  // O valor esperado (ajuste conforme sua lógica)
    });

    test('Next page should add answer and update progress', () {
      final answer = {'Every day': 5};

      // Teste o comportamento do método _nextPage()
      dietState.NextPage(answer);

      // Verificar se a resposta foi adicionada à lista
      expect(dietState.answers.length, 1);  // A resposta deve ser adicionada à lista

      // Teste se o progresso foi atualizado
      expect(dietState.CurrentPage, 1);  // A página atual deve ser incrementada
      expect(dietState.Progress, 0.125); // O progresso para 8 perguntas deve ser 0.125 (1/8)
    });


  });
}
