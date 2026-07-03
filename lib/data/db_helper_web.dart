class DbHelper {
  static final DbHelper _instance = DbHelper._();
  factory DbHelper() => _instance;
  DbHelper._() {
    _initialiser();
  }

  int _nextReunionId = 3;
  int _nextParticipantId = 5;
  int _nextInterventionId = 3;

  final List<Map<String, dynamic>> _reunions = [];
  final List<Map<String, dynamic>> _participants = [];
  final List<Map<String, dynamic>> _interventions = [];

  void _initialiser() {
    _reunions.add({
      "id": 1,
      "titre": "Réunion du bureau — Mai 2026",
      "date_reunion": "2026-05-15",
      "heure_debut": "18:30",
      "lieu": "Maison des associations, Yoff",
      "type_reunion": "Ordinaire",
      "ordre_du_jour":
          "1. Bilan des activités\n2. Préparation de la fête de quartier\n3. Questions diverses",
      "president": "Fatou Diop",
      "secretaire": "Moussa Sow",
      "statut": "en_cours",
      "date_creation": "2026-05-10 14:00:00",
    });
    _reunions.add({
      "id": 2,
      "titre": "Assemblée Générale — Juin 2026",
      "date_reunion": "2026-06-20",
      "heure_debut": "10:00",
      "lieu": "Salle polyvalente, Ngor",
      "type_reunion": "Extraordinaire",
      "ordre_du_jour":
          "1. Élection du nouveau bureau\n2. Budget annuel\n3. Projets à venir",
      "president": "Ibrahima Ba",
      "secretaire": "Aminata Diallo",
      "statut": "terminée",
      "date_creation": "2026-06-01 09:00:00",
    });

    for (final p in [
      {"id": 1, "reunion_id": 1, "nom": "DIOP", "prenom": "Fatou", "fonction": "Présidente"},
      {"id": 2, "reunion_id": 1, "nom": "SOW", "prenom": "Moussa", "fonction": "Secrétaire général"},
      {"id": 3, "reunion_id": 1, "nom": "BA", "prenom": "Ibrahima", "fonction": "Trésorier"},
      {"id": 4, "reunion_id": 1, "nom": "DIALLO", "prenom": "Aminata", "fonction": "Membre"},
    ]) {
      _participants.add(p);
    }

    _interventions.add({
      "id": 1,
      "reunion_id": 1,
      "participant_id": 1,
      "contenu": "Je déclare la séance ouverte et je vous remercie de votre présence.",
      "date_intervention": "2026-05-15 18:31:00",
      "nom": "DIOP",
      "prenom": "Fatou",
      "fonction": "Présidente",
    });
    _interventions.add({
      "id": 2,
      "reunion_id": 1,
      "participant_id": 3,
      "contenu": "Le solde du compte est positif, nous avons un excédent de 420 000 FCFA ce trimestre.",
      "date_intervention": "2026-05-15 18:35:00",
      "nom": "BA",
      "prenom": "Ibrahima",
      "fonction": "Trésorier",
    });
  }

  Future<int> ajouterReunion(Map<String, Object?> reunion) async {
    final id = _nextReunionId++;
    final r = Map<String, dynamic>.from(reunion);
    r["id"] = id;
    _reunions.insert(0, r);
    return id;
  }

  Future<List<Map<String, dynamic>>> listerReunions() async {
    return List.from(_reunions);
  }

  Future<Map<String, dynamic>?> getReunion(int id) async {
    for (final r in _reunions) {
      if (r["id"] == id) return Map<String, dynamic>.from(r);
    }
    return null;
  }

  Future<int> terminerReunion(int id) async {
    for (final r in _reunions) {
      if (r["id"] == id) {
        r["statut"] = "terminée";
        return 1;
      }
    }
    return 0;
  }

  Future<int> ajouterParticipant(
      int reunionId, String nom, String prenom, String? fonction) async {
    final id = _nextParticipantId++;
    _participants.add({
      "id": id,
      "reunion_id": reunionId,
      "nom": nom,
      "prenom": prenom,
      "fonction": fonction ?? "",
    });
    return id;
  }

  Future<List<Map<String, dynamic>>> listerParticipants(int reunionId) async {
    return _participants
        .where((p) => p["reunion_id"] == reunionId)
        .map((p) => Map<String, dynamic>.from(p))
        .toList();
  }

  Future<int> ajouterIntervention(
      int reunionId, int participantId, String contenu) async {
    final id = _nextInterventionId++;
    final participant = _participants.firstWhere(
      (p) => p["id"] == participantId,
    );
    _interventions.add({
      "id": id,
      "reunion_id": reunionId,
      "participant_id": participantId,
      "contenu": contenu,
      "date_intervention": DateTime.now().toIso8601String(),
      "nom": participant["nom"],
      "prenom": participant["prenom"],
      "fonction": participant["fonction"] ?? "",
    });
    return id;
  }

  Future<List<Map<String, dynamic>>> listerInterventionsAvecParticipant(
      int reunionId) async {
    return _interventions
        .where((i) => i["reunion_id"] == reunionId)
        .map((i) => Map<String, dynamic>.from(i))
        .toList();
  }
}
