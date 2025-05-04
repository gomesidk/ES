import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:unigreen/pages/Activities/Flights.dart';

void main() {
  group('Flight Activities Tests', () {
    late FlightsState flightsState;

    setUp(() {

      // Criar instância do estado
      flightsState = FlightsState();

      // Adicionar dados de exemplo para os testes
      flightsState.answers = [
        3, 5,
      ];
    });

    test('Calculate total score correctly', () {
      // Teste se o total está sendo calculado corretamente
      final total = flightsState.calculateTotal();
      expect(total, 8);  // O valor esperado (ajuste conforme sua lógica)
    });

    test('Next page should add answer and update progress', () {
      const answer = 10;

      flightsState.nextPage(answer);

      // Verificar se a resposta foi adicionada à lista
      expect(flightsState.answers.length, 1);  // A resposta deve ser adicionada à lista

      // Teste se o progresso foi atualizado
      expect(flightsState.currentPage, 1);  // A página atual deve ser incrementada
      expect(flightsState.progress, 0.5); // O progresso para 8 perguntas deve ser 0.125 (1/8)
    });


  });
}
