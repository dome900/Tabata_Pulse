import 'package:flutter/material.dart';

/// Pagina iniziale di esempio.
///
/// Usiamo uno `StatefulWidget` per mostrarti come aggiornare la UI
/// quando cambia uno stato interno (qui: un contatore).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Variabile di stato: cambia nel tempo e influenza ciò che vedi a schermo.
  int _completedRounds = 0;

  // Metodo chiamato quando premi il pulsante.
  // `setState` notifica a Flutter che deve ridisegnare questo widget.
  void _incrementRounds() {
    setState(() {
      _completedRounds++;
    });
  }

  // Esempio di reset dello stato.
  void _resetRounds() {
    setState(() {
      _completedRounds = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tabata Pulse Starter'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Round completati',
                style: TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 8),
              Text(
                '$_completedRounds',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _incrementRounds,
                    icon: const Icon(Icons.add),
                    label: const Text('Aggiungi round'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _resetRounds,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Reset'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
