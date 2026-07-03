import 'package:flutter/material.dart';
import '../data/db_helper.dart';
import '../widgets/reunion_card.dart';

class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  final DbHelper _db = DbHelper();
  List<Map<String, dynamic>> _reunions = [];
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final liste = await _db.listerReunions();
    setState(() {
      _reunions = liste;
      _chargement = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes PV de Réunion"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/parametres'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/nouvelle');
          _charger();
        },
        child: const Icon(Icons.add),
      ),
      body: _chargement
          ? const Center(child: CircularProgressIndicator())
          : _reunions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.event_note,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        "Aucune réunion.",
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Appuyez sur + pour créer la première.",
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _charger,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 80),
                    itemCount: _reunions.length,
                    itemBuilder: (context, index) {
                      final r = _reunions[index];
                      final statut = r["statut"] as String;
                      final id = r["id"] as int;
                      return ReunionCard(
                        reunion: r,
                        onTap: () async {
                          if (statut == "en_cours") {
                            await Navigator.pushNamed(context, '/seance',
                                arguments: id);
                          } else {
                            await Navigator.pushNamed(context, '/pv',
                                arguments: id);
                          }
                          _charger();
                        },
                        onLongPress: () async {
                          if (statut == "terminée") {
                            await Navigator.pushNamed(context, '/seance',
                                arguments: id);
                            _charger();
                          }
                        },
                      );
                    },
                  ),
                ),
    );
  }
}
