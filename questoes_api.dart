import 'package:dio/dio.dart';
import 'questao.dart';

class QuestoesApi {
  final Dio dio = Dio();

  final String baseUrl = 'https://my-json-server.typicode.com/nany-lima/apifake';

  Future<List<Questao>> listaQuestoes() async {
    try {
      // Uso correto de interpolação de String ('$baseUrl/...') e chamada ao endpoint JSON
      final response = await dio.get('$baseUrl/questoes');

      if (response.statusCode == 200) {
        List<Questao> lista = [];

        for (var json in response.data) {
          Questao questao = Questao.fromFakeApi(json);
          lista.add(questao);
        }

        return lista;
      } else {
        throw Exception('Erro ao carregar questões da API.');
      }
    } catch (e) {
      throw Exception('Erro na requisição: $e');
    }
  }
}