import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/db_helper.dart';
import '../data/prefs_service.dart';

class NouvelleReunionScreen extends StatefulWidget {
  const NouvelleReunionScreen({super.key});

  @override
  State<NouvelleReunionScreen> createState() => _NouvelleReunionScreenState();
}

class _NouvelleReunionScreenState extends State<NouvelleReunionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titreCtrl = TextEditingController();
  final _lieuCtrl = TextEditingController();
  final _ordreCtrl = TextEditingController();
  final _presidentCtrl = TextEditingController();
  final _secretaireCtrl = TextEditingController();

  DateTime _date = DateTime.now();
  TimeOfDay? _heure;
  String _type = "Ordinaire";

  @override
  void initState() {
    super.initState();
    _preRemplir();
  }

  Future<void> _preRemplir() async {
    final secretaire = await PrefService.getSecretaireDefaut();
    final typePref = await PrefService.getTypeDefaut();
    if (secretaire != null) {
      _secretaireCtrl.text = secretaire;
    }
    if (typePref != null) {
      _type = typePref;
    }
  }

  @override
  void dispose() {
    _titreCtrl.dispose();
    _lieuCtrl.dispose();
    _ordreCtrl.dispose();
    _presidentCtrl.dispose();
    _secretaireCtrl.dispose();
    super.dispose();
  }

  Future<void> _choisirDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale("fr", "FR"),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _choisirHeure() async {
    final h = await showTimePicker(
      context: context,
      initialTime: _heure ?? TimeOfDay.now(),
    );
    if (h != null) setState(() => _heure = h);
  }

  Future<void> _soumettre() async {
    if (!_formKey.currentState!.validate()) return;

    final db = DbHelper();
    final id = await db.ajouterReunion({
      "titre": _titreCtrl.text.trim(),
      "date_reunion": DateFormat("yyyy-MM-dd").format(_date),
      "heure_debut":
          _heure?.format(context),
      "lieu": _lieuCtrl.text.trim().isEmpty ? null : _lieuCtrl.text.trim(),
      "type_reunion": _type,
      "ordre_du_jour":
          _ordreCtrl.text.trim().isEmpty ? null : _ordreCtrl.text.trim(),
      "president":
          _presidentCtrl.text.trim().isEmpty ? null : _presidentCtrl.text.trim(),
      "secretaire": _secretaireCtrl.text.trim(),
      "statut": "en_cours",
    });

    await PrefService.setSecretaireDefaut(_secretaireCtrl.text.trim());

    if (mounted) {
      Navigator.pushReplacementNamed(context, '/seance', arguments: id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat("dd/MM/yyyy", "fr_FR");
    return Scaffold(
      appBar: AppBar(title: const Text("Nouvelle réunion")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titreCtrl,
                decoration: const InputDecoration(
                  labelText: "Titre / Objet de la réunion *",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _choisirDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: "Date *",
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(dateFormat.format(_date)),
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _choisirHeure,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: "Heure de début",
                    border: OutlineInputBorder(),
                    suffixIcon: Icon(Icons.access_time),
                  ),
                  child: Text(
                    _heure != null ? _heure!.format(context) : "Non définie",
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lieuCtrl,
                decoration: const InputDecoration(
                  labelText: "Lieu",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(
                  labelText: "Type de réunion *",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: "Ordinaire", child: Text("Ordinaire")),
                  DropdownMenuItem(
                      value: "Extraordinaire", child: Text("Extraordinaire")),
                ],
                onChanged: (v) => setState(() => _type = v!),
                validator: (v) => v == null ? "Champ requis" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ordreCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: "Ordre du jour",
                  border: OutlineInputBorder(),
                  hintText: "1. Bilan financier\n2. Élections\n3. Divers",
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _presidentCtrl,
                decoration: const InputDecoration(
                  labelText: "Président de séance",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _secretaireCtrl,
                decoration: const InputDecoration(
                  labelText: "Secrétaire *",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "Champ requis" : null,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _soumettre,
                icon: const Icon(Icons.save),
                label: const Text("Créer la réunion"),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
