class Opcao {
  final String id;
  final String texto;

  Opcao({required this.id, required this.texto});

  factory Opcao.fromJson(Map<String, dynamic> json) {
    return Opcao(
      id: json['id'] ?? '',
      texto: json['texto'] ?? '',
    );
  }
}

class Questao {
  final String id;
  final String pergunta;
  final String materia;
  final String nivel;
  final List<Opcao> opcoes;
  final String respostaCorretaId;
  final String explicacao;

  Questao({
    required this.id,
    required this.pergunta,
    required this.materia,
    required this.nivel,
    required this.opcoes,
    required this.respostaCorretaId,
    required this.explicacao,
  });

  factory Questao.fromFakeApi(Map<String, dynamic> json) {
    var listaOpcoesJson = json['opcoes'] as List? ?? [];
    List<Opcao> listaOpcoes =
    listaOpcoesJson.map((item) => Opcao.fromJson(item)).toList();

    return Questao(
      id: json['id'].toString(),
      pergunta: json['enunciado'] ?? '',
      materia: json['materia'] ?? 'Geral',
      nivel: json['nivel'] ?? 'Médio',
      opcoes: listaOpcoes,
      respostaCorretaId: json['resposta_correta'] ?? '',
      explicacao: json['explicacao'] ?? '',
    );
  }

  factory Questao.fromTriviaApi({
    required String id,
    required String pergunta,
    required String correta,
    required List<String> incorretas,
  }) {
    List<String> todas = [correta, ...incorretas]..shuffle();
    List<String> letras = ['a', 'b', 'c', 'd'];

    List<Opcao> listaOpcoes = [];
    String idCorreta = 'a';

    for (int i = 0; i < todas.length; i++) {
      String letra = i < letras.length ? letras[i] : i.toString();
      listaOpcoes.add(Opcao(id: letra, texto: todas[i]));
      if (todas[i] == correta) {
        idCorreta = letra;
      }
    }

    return Questao(
      id: id,
      pergunta: pergunta,
      materia: 'Conhecimentos Gerais',
      nivel: 'Aleatório',
      opcoes: listaOpcoes,
      respostaCorretaId: idCorreta,
      explicacao: 'Resposta correta: $correta',
    );
  }
}