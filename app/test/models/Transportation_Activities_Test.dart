import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/pages/Activities/TransportationActivities.dart';

void main() {
  group('Flight Activities Tests', () {
    late TransportationactivitiesState transportationactivitiesState;

    setUp(() {

      // Criar instância do estado
      transportationactivitiesState = TransportationactivitiesState();

      // Adicionar dados de exemplo para os testes
      transportationactivitiesState.answers = [
        3, -1,
      ];
    });

    test('Calculate total score correctly', () {
      // Teste se o total está sendo calculado corretamente
      final total = transportationactivitiesState.calculateTotal();
      expect(total, 2);  // O valor esperado (ajuste conforme sua lógica)
    });

    test('Next page should add answer and update progress', () {
      const answer = 10;

      transportationactivitiesState.nextPage(answer);

      // Verificar se a resposta foi adicionada à lista
      expect(transportationactivitiesState.answers.length, 1);  // A resposta deve ser adicionada à lista

      // Teste se o progresso foi atualizado
      expect(transportationactivitiesState.currentPage, 1);  // A página atual deve ser incrementada
      expect(transportationactivitiesState.progress, 0.5); // O progresso para 8 perguntas deve ser 0.125 (1/8)
    });


  });
}
