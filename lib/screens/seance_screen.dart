import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/db_helper.dart';
import '../widgets/ajout_participant.dart';
import '../widgets/widget_audio.dart';

class SeanceScreen extends StatefulWidget {
  final int reunionId;

  const SeanceScreen({super.key, required this.reunionId});

  @override
  State<SeanceScreen> createState() => _SeanceScreenState();
}

class _SeanceScreenState extends State<SeanceScreen> {
  final DbHelper _db = DbHelper();
  final TextEditingController _contenuCtrl = TextEditingController();

  Map<String, dynamic>? _reunion;
  List<Map<String, dynamic>> _participants = [];
  List<Map<String, dynamic>> _interventions = [];
  int? _participantSelectionneId;
  bool _chargement = true;

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  @override
  void dispose() {
    _contenuCtrl.dispose();
    super.dispose();
  }

  Future<void> _chargerDonnees() async {
    final reunion = await _db.getReunion(widget.reunionId);
    final participants = await _db.listerParticipants(widget.reunionId);
    final interventions =
        await _db.listerInterventionsAvecParticipant(widget.reunionId);
    setState(() {
      _reunion = reunion;
      _participants = participants;
      _interventions = interventions;
      _chargement = false;
    });
  }

  bool get _estTerminee => _reunion?["statut"] == "terminée";

  Future<void> _ajouterParticipant(
      String nom, String prenom, String? fonction) async {
    await _db.ajouterParticipant(widget.reunionId, nom, prenom, fonction);
    await _chargerDonnees();
  }

  Future<void> _enregistrerIntervention() async {
    if (_participantSelectionneId == null) return;
    if (_contenuCtrl.text.trim().isEmpty) return;

    await _db.ajouterIntervention(
      widget.reunionId,
      _participantSelectionneId!,
      _contenuCtrl.text.trim(),
    );

    setState(() {
      _contenuCtrl.clear();
      _participantSelectionneId = null;
    });
    await _chargerDonnees();
  }

  Future<void> _terminerReunion() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmer"),
        content: const Text("Êtes-vous sûr de vouloir terminer cette réunion ?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text("Annuler")),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text("Oui")),
        ],
      ),
    );
    if (ok == true) {
      await _db.terminerReunion(widget.reunionId);
      await _chargerDonnees();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_chargement) {
      return Scaffold(
        appBar: AppBar(title: const Text("Séance")),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_reunion == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Séance")),
        body: const Center(child: Text("Réunion introuvable")),
      );
    }

    final statut = _reunion!["statut"] as String;
    final dateStr = _reunion!["date_reunion"] as String? ?? "";
    DateTime? date;
    try {
      date = DateTime.parse(dateStr);
    } catch (_) {}

    return Scaffold(
      appBar: AppBar(
        title: Text(_reunion!["titre"] as String? ?? ""),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _estTerminee
                  ? Theme.of(context).colorScheme.tertiary.withAlpha(40)
                  : Theme.of(context).colorScheme.secondary.withAlpha(40),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statut,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _estTerminee
                    ? Theme.of(context).colorScheme.tertiary
                    : Theme.of(context).colorScheme.secondary,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _HeaderReunion(reunion: _reunion!, date: date),
            const SizedBox(height: 16),
            const Divider(),
            _SectionTitle(
                title: "PRÉSENTS (${_participants.length})", icon: Icons.people),
            const SizedBox(height: 8),
            _ListePresents(participants: _participants),
            if (!_estTerminee) ...[
              const SizedBox(height: 12),
              AjoutParticipant(onAjouter: _ajouterParticipant),
            ],
            const SizedBox(height: 16),
            const Divider(),
            _SectionTitle(
                title: "NOUVELLE INTERVENTION",
                icon: Icons.record_voice_over),
            if (!_estTerminee) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: _participantSelectionneId,
                decoration: const InputDecoration(
                  labelText: "Qui parle ?",
                  border: OutlineInputBorder(),
                ),
                items: _participants.map((p) {
                  return DropdownMenuItem<int>(
                    value: p["id"] as int,
                    child: Text(
                        "${p["prenom"]} ${p["nom"]}${(p["fonction"] as String?)?.isNotEmpty == true ? " (${p["fonction"]})" : ""}"),
                  );
                }).toList(),
                onChanged: (v) =>
                    setState(() => _participantSelectionneId = v),
              ),
              const SizedBox(height: 12),
              WidgetAudio(controller: _contenuCtrl),
              const SizedBox(height: 12),
              TextField(
                controller: _contenuCtrl,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: "Transcription",
                  hintText: "Le texte dicté apparaîtra ici",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _enregistrerIntervention,
                  icon: const Icon(Icons.send),
                  label: const Text("Enregistrer l'intervention"),
                ),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  "Réunion terminée — plus d'interventions possibles.",
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            const Divider(),
            _SectionTitle(
                title: "DÉROULÉ (${_interventions.length} interventions)",
                icon: Icons.list),
            const SizedBox(height: 8),
            _DerouleInterventions(interventions: _interventions),
            const SizedBox(height: 24),
            if (!_estTerminee)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _terminerReunion,
                  icon: const Icon(Icons.flag),
                  label: const Text("Réunion terminée"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/pv',
                      arguments: widget.reunionId);
                },
                icon: const Icon(Icons.description),
                label: const Text("Voir le PV"),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _HeaderReunion extends StatelessWidget {
  final Map<String, dynamic> reunion;
  final DateTime? date;

  const _HeaderReunion({required this.reunion, this.date});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (date != null) ...[
              const Icon(Icons.calendar_today, size: 16),
              const SizedBox(width: 4),
              Text(DateFormat("dd/MM/yyyy", "fr_FR").format(date!)),
            ],
            if ((reunion["heure_debut"] as String?)?.isNotEmpty == true) ...[
              const SizedBox(width: 16),
              const Icon(Icons.access_time, size: 16),
              const SizedBox(width: 4),
              Text(reunion["heure_debut"] as String),
            ],
          ],
        ),
        if ((reunion["lieu"] as String?)?.isNotEmpty == true)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                const Icon(Icons.location_on, size: 16),
                const SizedBox(width: 4),
                Text(reunion["lieu"] as String),
              ],
            ),
          ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
        ),
      ],
    );
  }
}

class _ListePresents extends StatelessWidget {
  final List<Map<String, dynamic>> participants;

  const _ListePresents({required this.participants});

  @override
  Widget build(BuildContext context) {
    if (participants.isEmpty) {
      return Text(
        "Aucun participant ajouté.",
        style: TextStyle(
          color: Colors.grey.shade600,
          fontStyle: FontStyle.italic,
        ),
      );
    }
    return Column(
      children: participants.map((p) {
        final fonction = p["fonction"] as String? ?? "";
        return ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            radius: 16,
            child: Text(
              "${(p["prenom"] as String? ?? "").substring(0, 1).toUpperCase()}${(p["nom"] as String? ?? "").substring(0, 1).toUpperCase()}",
              style: const TextStyle(fontSize: 11),
            ),
          ),
          title: Text(
            "${p["prenom"]} ${p["nom"]}",
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          subtitle: fonction.isNotEmpty ? Text(fonction) : null,
        );
      }).toList(),
    );
  }
}

class _DerouleInterventions extends StatelessWidget {
  final List<Map<String, dynamic>> interventions;

  const _DerouleInterventions({required this.interventions});

  @override
  Widget build(BuildContext context) {
    if (interventions.isEmpty) {
      return Text(
        "Aucune intervention pour l'instant.",
        style: TextStyle(
          color: Colors.grey.shade600,
          fontStyle: FontStyle.italic,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: interventions.asMap().entries.map((entry) {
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
                        text: nom,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (fonction.isNotEmpty)
                        TextSpan(
                          text: " ($fonction)",
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      TextSpan(
                        text: " : « ${inter["contenu"]} »",
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
