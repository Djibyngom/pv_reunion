import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/db_helper.dart';
import '../data/prefs_service.dart';

class PvScreen extends StatefulWidget {
  final int reunionId;

  const PvScreen({super.key, required this.reunionId});

  @override
  State<PvScreen> createState() => _PvScreenState();
}

class _PvScreenState extends State<PvScreen> {
  final DbHelper _db = DbHelper();
  Map<String, dynamic>? _reunion;
  List<Map<String, dynamic>> _participants = [];
  List<Map<String, dynamic>> _interventions = [];
  String _associationNom = "";
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final reunion = await _db.getReunion(widget.reunionId);
    final participants = await _db.listerParticipants(widget.reunionId);
    final interventions =
        await _db.listerInterventionsAvecParticipant(widget.reunionId);
    final assoc = await PrefService.getAssociationNom() ?? "";
    setState(() {
      _reunion = reunion;
      _participants = participants;
      _interventions = interventions;
      _associationNom = assoc;
      _chargement = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_chargement) {
      return Scaffold(
        appBar: AppBar(title: const Text("Procès-Verbal")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_reunion == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Procès-Verbal")),
        body: const Center(child: Text("Réunion introuvable")),
      );
    }

    final r = _reunion!;
    final statut = r["statut"] as String;
    final dateStr = r["date_reunion"] as String? ?? "";
    DateTime? date;
    try {
      date = DateTime.parse(dateStr);
    } catch (_) {}

    return Scaffold(
      appBar: AppBar(
        title: const Text("Procès-Verbal"),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: "Partager",
            onPressed: _partagerTexte,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_associationNom.isNotEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    _associationNom,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            Center(
              child: Text(
                "PROCÈS-VERBAL DE RÉUNION",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 24),
            _Section(label: "Titre", value: r["titre"] as String? ?? ""),
            _Section(
              label: "Date",
              value: date != null
                  ? DateFormat("dd MMMM yyyy", "fr_FR").format(date)
                  : dateStr,
            ),
            if ((r["heure_debut"] as String?)?.isNotEmpty == true)
              _Section(label: "Heure", value: r["heure_debut"] as String),
            if ((r["lieu"] as String?)?.isNotEmpty == true)
              _Section(label: "Lieu", value: r["lieu"] as String),
            _Section(label: "Type", value: r["type_reunion"] as String? ?? ""),
            _Section(label: "Président", value: r["president"] as String? ?? "—"),
            _Section(label: "Secrétaire", value: r["secretaire"] as String? ?? ""),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text("Statut : ",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statut == "en_cours"
                        ? Theme.of(context).colorScheme.secondary.withAlpha(40)
                        : Theme.of(context).colorScheme.tertiary.withAlpha(40),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statut,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: statut == "en_cours"
                          ? Theme.of(context).colorScheme.secondary
                          : Theme.of(context).colorScheme.tertiary,
                    ),
                  ),
                ),
              ],
            ),
            if ((r["ordre_du_jour"] as String?)?.isNotEmpty == true) ...[
              const SizedBox(height: 20),
              const Divider(),
              const Text("ORDRE DU JOUR",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.underline)),
              const SizedBox(height: 8),
              Text(r["ordre_du_jour"] as String),
            ],
            const SizedBox(height: 20),
            const Divider(),
            Text(
              "PRÉSENTS (${_participants.length})",
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline),
            ),
            const SizedBox(height: 8),
            if (_participants.isEmpty)
              const Text("Aucun participant enregistré.")
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _participants.map((p) {
                  final fonction = p["fonction"] as String? ?? "";
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        const Text("• "),
                        Expanded(
                          child: Text(
                            "${p["prenom"]} ${p["nom"]}${fonction.isNotEmpty ? " ($fonction)" : ""}",
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 20),
            const Divider(),
            const Text(
              "DÉROULÉ DES DÉBATS",
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  decoration: TextDecoration.underline),
            ),
            const SizedBox(height: 12),
            if (_interventions.isEmpty)
              const Text("Aucune intervention enregistrée.")
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _interventions.asMap().entries.map((entry) {
                  final i = entry.key + 1;
                  final inter = entry.value;
                  final nom = "${inter["prenom"]} ${inter["nom"]}";
                  final fonction = inter["fonction"] as String? ?? "";
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 28,
                          child: Text(
                            "$i.",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: DefaultTextStyle.of(context).style,
                              children: [
                                TextSpan(
                                  text: "$nom ",
                                  style:
                                      const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                if (fonction.isNotEmpty)
                                  TextSpan(
                                    text: "($fonction) ",
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                TextSpan(
                                  text: ": « ${inter["contenu"]} »",
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 8),
            Center(
              child: Text(
                "Fait à Dakar, le ${DateFormat("dd MMMM yyyy", "fr_FR").format(DateTime.now())}.",
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
            Center(
              child: Text(
                "Le secrétaire : ${r["secretaire"] ?? ""}",
                style: TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  void _partagerTexte() {
    final r = _reunion!;
    final buffer = StringBuffer();
    if (_associationNom.isNotEmpty) {
      buffer.writeln(_associationNom);
    }
    buffer.writeln("PROCÈS-VERBAL DE RÉUNION");
    buffer.writeln();
    buffer.writeln("Titre : ${r["titre"]}");
    buffer.writeln("Date : ${r["date_reunion"]}");
    if ((r["heure_debut"] as String?)?.isNotEmpty == true) {
      buffer.writeln("Heure : ${r["heure_debut"]}");
    }
    if ((r["lieu"] as String?)?.isNotEmpty == true) {
      buffer.writeln("Lieu : ${r["lieu"]}");
    }
    buffer.writeln("Type : ${r["type_reunion"]}");
    buffer.writeln("Président : ${r["president"] ?? "—"}");
    buffer.writeln("Secrétaire : ${r["secretaire"]}");
    buffer.writeln("Statut : ${r["statut"]}");
    if ((r["ordre_du_jour"] as String?)?.isNotEmpty == true) {
      buffer.writeln();
      buffer.writeln("ORDRE DU JOUR :");
      buffer.writeln(r["ordre_du_jour"]);
    }
    buffer.writeln();
    buffer.writeln("PRÉSENTS :");
    for (final p in _participants) {
      final fonction = p["fonction"] as String? ?? "";
      buffer.writeln(
          "  • ${p["prenom"]} ${p["nom"]}${fonction.isNotEmpty ? " ($fonction)" : ""}");
    }
    buffer.writeln();
    buffer.writeln("DÉROULÉ DES DÉBATS :");
    for (int i = 0; i < _interventions.length; i++) {
      final inter = _interventions[i];
      final nom = "${inter["prenom"]} ${inter["nom"]}";
      buffer.writeln("  ${i + 1}. $nom : « ${inter["contenu"]} »");
    }
    buffer.writeln();
    buffer.writeln(
        "Fait à Dakar, le ${DateFormat("dd MMMM yyyy", "fr_FR").format(DateTime.now())}.");
    buffer.writeln("Le secrétaire : ${r["secretaire"] ?? ""}");

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Texte copié dans le presse-papier (simulé)")),
    );
  }
}

class _Section extends StatelessWidget {
  final String label;
  final String value;

  const _Section({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              "$label :",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
