import 'dart:math';
import 'package:dio/dio.dart';
import 'package:translator/translator.dart';
import 'questao.dart';

class QuestaoApi {
  final Dio dio = Dio();
  final GoogleTranslator _translator = GoogleTranslator();

  final String fakeApiUrl = 'https://my-json-server.typicode.com/nany-lima/apifake';
  final String triviaApiUrl = 'https://the-trivia-api.com/v2/questions?limit=1';

  // --- MÉTODO 1: Busca na SUA Fake API ---
  Future<Questao> buscarDaFakeApi() async {
    final response = await dio.get('$fakeApiUrl/questoes');

    if (response.statusCode == 200) {
      List data = response.data;
      if (data.isEmpty) throw Exception('Sem questões na Fake API');

      final random = Random();
      var json = data[random.nextInt(data.length)];
      return Questao.fromFakeApi(json);
    } else {
      throw Exception('Erro ao carregar da Fake API');
    }
  }

  // --- MÉTODO 2: Busca na API ANTIGA (com tradução) ---
  Future<Questao> buscarDaTriviaApi() async {
    final response = await dio.get(triviaApiUrl);

    if (response.statusCode == 200) {
      List data = response.data;
      var json = data.first;

      String perguntaEn = json['question']['text'] ?? '';
      var perguntaPt = await _translator.translate(perguntaEn, from: 'en', to: 'pt');

      String corretaEn = json['correctAnswer'] ?? '';
      var corretaPt = await _translator.translate(corretaEn, from: 'en', to: 'pt');

      List<String> incorretasEn = List<String>.from(json['incorrectAnswers'] ?? []);
      List<String> incorretasPt = [];

      for (String item in incorretasEn) {
        var traduzida = await _translator.translate(item, from: 'en', to: 'pt');
        incorretasPt.add(traduzida.text);
      }

      return Questao.fromTriviaApi(
        id: json['id'] ?? '',
        pergunta: perguntaPt.text,
        correta: corretaPt.text,
        incorretas: incorretasPt,
      );
    } else {
      throw Exception('Erro ao carregar da Trivia API');
    }
  }

  // --- MÉTODO 3: Sorteia entre as duas APIs ---
  Future<Questao> buscarQuestaoAleatoria() async {
    final usarFakeApi = Random().nextBool(); // 50% de chance para cada API
    if (usarFakeApi) {
      return await buscarDaFakeApi();
    } else {
      return await buscarDaTriviaApi();
    }
  }
}