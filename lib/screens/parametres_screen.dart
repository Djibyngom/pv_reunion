import 'package:flutter/material.dart';
import '../data/prefs_service.dart';

class ParametresScreen extends StatefulWidget {
  final void Function(bool sombre)? onThemeChanged;

  const ParametresScreen({super.key, this.onThemeChanged});

  @override
  State<ParametresScreen> createState() => _ParametresScreenState();
}

class _ParametresScreenState extends State<ParametresScreen> {
  final _secretaireCtrl = TextEditingController();
  final _associationCtrl = TextEditingController();
  String _typeDefaut = "Ordinaire";
  bool _themeSombre = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    final s = await PrefService.getSecretaireDefaut() ?? "";
    final a = await PrefService.getAssociationNom() ?? "";
    final t = await PrefService.getTypeDefaut() ?? "Ordinaire";
    final th = await PrefService.getThemeSombre();
    setState(() {
      _secretaireCtrl.text = s;
      _associationCtrl.text = a;
      _typeDefaut = t;
      _themeSombre = th;
    });
  }

  @override
  void dispose() {
    _secretaireCtrl.dispose();
    _associationCtrl.dispose();
    super.dispose();
  }

  Future<void> _sauvegarder() async {
    await PrefService.setSecretaireDefaut(_secretaireCtrl.text.trim());
    await PrefService.setAssociationNom(_associationCtrl.text.trim());
    await PrefService.setTypeDefaut(_typeDefaut);
    await PrefService.setThemeSombre(_themeSombre);
    widget.onThemeChanged?.call(_themeSombre);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Paramètres sauvegardés")),
      );
    }
  }

  Future<void> _reinitialiser() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Réinitialiser"),
        content:
            const Text("Supprimer toutes les préférences ?"),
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
      await PrefService.clearAll();
      _charger();
      widget.onThemeChanged?.call(false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Préférences réinitialisées")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Paramètres")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _secretaireCtrl,
            decoration: const InputDecoration(
              labelText: "Nom du secrétaire par défaut",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _associationCtrl,
            decoration: const InputDecoration(
              labelText: "Nom de l'association",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _typeDefaut,
            decoration: const InputDecoration(
              labelText: "Type de réunion par défaut",
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: "Ordinaire", child: Text("Ordinaire")),
              DropdownMenuItem(
                  value: "Extraordinaire", child: Text("Extraordinaire")),
            ],
            onChanged: (v) => setState(() => _typeDefaut = v!),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text("Thème sombre"),
            value: _themeSombre,
            onChanged: (v) => setState(() => _themeSombre = v),
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: _sauvegarder,
            icon: const Icon(Icons.save),
            label: const Text("Sauvegarder"),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _reinitialiser,
            icon: const Icon(Icons.delete_forever),
            label: const Text("Réinitialiser les préférences"),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}
