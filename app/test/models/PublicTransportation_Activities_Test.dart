import 'package:flutter_test/flutter_test.dart';
import 'package:unigreen/pages/Activities/PublicTransportation.dart';

void main() {
  group('Flight Activities Tests', () {
    late PublictransportationState publictransportationState;

    setUp(() {

      // Criar instância do estado
      publictransportationState = PublictransportationState();

      // Adicionar dados de exemplo para os testes
      publictransportationState.answers = [
        3, 5,
      ];
    });

    test('Calculate total score correctly', () {
      // Teste se o total está sendo calculado corretamente
      final total = publictransportationState.calculateTotal();
      expect(total, 8);  // O valor esperado (ajuste conforme sua lógica)
    });

    test('Next page should add answer and update progress', () {
      const answer = 10;

      publictransportationState.nextPage(answer);

      // Verificar se a resposta foi adicionada à lista
      expect(publictransportationState.answers.length, 1);  // A resposta deve ser adicionada à lista

      // Teste se o progresso foi atualizado
      expect(publictransportationState.currentPage, 1);  // A página atual deve ser incrementada
      expect(publictransportationState.progress, 0.5); // O progresso para 8 perguntas deve ser 0.125 (1/8)
    });


  });
}
