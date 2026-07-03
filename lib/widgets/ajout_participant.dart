import 'package:flutter/material.dart';

class AjoutParticipant extends StatefulWidget {
  final void Function(String nom, String prenom, String? fonction) onAjouter;

  const AjoutParticipant({super.key, required this.onAjouter});

  @override
  State<AjoutParticipant> createState() => _AjoutParticipantState();
}

class _AjoutParticipantState extends State<AjoutParticipant> {
  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _fonctionCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _fonctionCtrl.dispose();
    super.dispose();
  }

  void _ajouter() {
    if (_formKey.currentState!.validate()) {
      widget.onAjouter(
        _nomCtrl.text.trim(),
        _prenomCtrl.text.trim(),
        _fonctionCtrl.text.trim().isEmpty ? null : _fonctionCtrl.text.trim(),
      );
      _nomCtrl.clear();
      _prenomCtrl.clear();
      _fonctionCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              controller: _nomCtrl,
              decoration: const InputDecoration(
                labelText: "Nom",
                hintText: "Diop",
                border: OutlineInputBorder(),
                isDense: true,
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? "Requis" : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              controller: _prenomCtrl,
              decoration: const InputDecoration(
                labelText: "Prénom",
                hintText: "Fatou",
                border: OutlineInputBorder(),
                isDense: true,
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? "Requis" : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              controller: _fonctionCtrl,
              decoration: const InputDecoration(
                labelText: "Fonction",
                hintText: "Présidente",
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _ajouter,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(48, 48),
            ),
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}
