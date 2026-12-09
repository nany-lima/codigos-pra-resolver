import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'questao.dart';
import 'package:provider/provider.dart';
import 'pontuacao_provider.dart';
import 'questao_api.dart';
import 'tela_mapa.dart';
import 'tela_pontuacao.dart';

class Questoes extends StatefulWidget {
  const Questoes({super.key});

  @override
  State<Questoes> createState() => _QuestoesState();
}

class _QuestoesState extends State<Questoes> {
  late Future<Questao> futureQuestao;
  String fonteAtual = "Todas (Misto)";
  bool respondida = false; // evita contar a mesma questão duas vezes

  @override
  void initState() {
    super.initState();
    carregarNovaQuestao();
  }

  void carregarNovaQuestao({String? fonte}) {
    setState(() {
      respondida = false;
      if (fonte != null) fonteAtual = fonte;

      if (fonteAtual == "Fake API") {
        futureQuestao = QuestaoApi().buscarDaFakeApi();
      } else if (fonteAtual == "Trivia API") {
        futureQuestao = QuestaoApi().buscarDaTriviaApi();
      } else {
        futureQuestao = QuestaoApi().buscarQuestaoAleatoria();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFE9DE1),
        title: Text(
          "Desafio de Questões",
          style: GoogleFonts.chewy(),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Minha pontuação',
            icon: const Icon(Icons.emoji_events),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TelaPontuacao()),
            ),
          ),
          IconButton(
            tooltip: 'Distância até o IFAL',
            icon: const Icon(Icons.map),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TelaMapa()),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Botões para alternar entre a Fake API, Antiga ou Ambas
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ChoiceChip(
                    label: const Text("Misto"),
                    selected: fonteAtual == "Todas (Misto)",
                    onSelected: (_) => carregarNovaQuestao(fonte: "Todas (Misto)"),
                  ),
                  ChoiceChip(
                    label: const Text("Minha API"),
                    selected: fonteAtual == "Fake API",
                    onSelected: (_) => carregarNovaQuestao(fonte: "Fake API"),
                  ),
                  ChoiceChip(
                    label: const Text("API Antiga"),
                    selected: fonteAtual == "Trivia API",
                    onSelected: (_) => carregarNovaQuestao(fonte: "Trivia API"),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              FutureBuilder<Questao>(
                future: futureQuestao,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Card(
                      color: Colors.red.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          "Não foi possível carregar a questão da API.\n${snapshot.error}",
                          style: TextStyle(color: Colors.red.shade900),
                        ),
                      ),
                    );
                  }

                  if (snapshot.hasData) {
                    final questao = snapshot.data!;

                    return Card(
                      color: const Color(0xFFFDB4E8),
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.quiz, color: Color(0xFFFD79D5)),
                                    const SizedBox(width: 8),
                                    Text(
                                      questao.materia,
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                                Chip(
                                  label: Text(
                                    questao.nivel,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  backgroundColor: Colors.white70,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              questao.pergunta,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ...questao.opcoes.map(
                                  (opcao) => Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: Colors.black87,
                                      disabledBackgroundColor: Colors.white70,
                                      disabledForegroundColor: Colors.black54,
                                      alignment: Alignment.centerLeft,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                    ),
                                    onPressed: respondida
                                        ? null
                                        : () {
                                      final acertou =
                                          opcao.id == questao.respostaCorretaId;

                                      setState(() => respondida = true);

                                      // REGISTRA no Provider
                                      context
                                          .read<PontuacaoProvider>()
                                          .registrarResposta(
                                        materia: questao.materia,
                                        pergunta: questao.pergunta,
                                        acertou: acertou,
                                      );

                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          duration: const Duration(seconds: 4),
                                          content: Text(
                                            acertou
                                                ? "Resposta Correta! ${questao.explicacao}"
                                                : "Incorreto! A certa é (${questao.respostaCorretaId.toUpperCase()}). ${questao.explicacao}",
                                          ),
                                          backgroundColor:
                                          acertou ? Colors.green : Colors.red,
                                        ),
                                      );
                                    },
                                    child: Text(
                                      "${opcao.id.toUpperCase()}) ${opcao.texto}",
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => carregarNovaQuestao(),
        backgroundColor: const Color(0xFFFD79D5),
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }
}