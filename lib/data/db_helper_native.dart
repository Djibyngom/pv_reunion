import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static final DbHelper _instance = DbHelper._();
  factory DbHelper() => _instance;
  DbHelper._();

  Database? _db;

  Future<Database> get db async => _db ??= await _ouvrirBase();

  Future<Database> _ouvrirBase() async {
    final chemin = join(await getDatabasesPath(), "pv_reunion.db");
    return await openDatabase(
      chemin,
      version: 1,
      onConfigure: (db) async {
        await db.execute("PRAGMA foreign_keys = ON");
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE reunions (
            id              INTEGER PRIMARY KEY AUTOINCREMENT,
            titre           TEXT NOT NULL,
            date_reunion    TEXT NOT NULL,
            heure_debut     TEXT,
            lieu            TEXT,
            type_reunion    TEXT NOT NULL DEFAULT 'Ordinaire',
            ordre_du_jour   TEXT,
            president       TEXT,
            secretaire      TEXT NOT NULL,
            statut          TEXT NOT NULL DEFAULT 'en_cours',
            date_creation   TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
          )
        ''');

        await db.execute('''
          CREATE TABLE participants (
            id          INTEGER PRIMARY KEY AUTOINCREMENT,
            reunion_id  INTEGER NOT NULL,
            nom         TEXT NOT NULL,
            prenom      TEXT NOT NULL,
            fonction    TEXT,
            FOREIGN KEY (reunion_id) REFERENCES reunions(id)
              ON DELETE CASCADE
          )
        ''');

        await db.execute('''
          CREATE TABLE interventions (
            id                INTEGER PRIMARY KEY AUTOINCREMENT,
            reunion_id        INTEGER NOT NULL,
            participant_id    INTEGER NOT NULL,
            contenu           TEXT NOT NULL,
            date_intervention TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (reunion_id) REFERENCES reunions(id)
              ON DELETE CASCADE,
            FOREIGN KEY (participant_id) REFERENCES participants(id)
              ON DELETE CASCADE
          )
        ''');

        await db.insert("reunions", {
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
        });

        for (final p in [
          {"nom": "DIOP", "prenom": "Fatou", "fonction": "Présidente"},
          {"nom": "SOW", "prenom": "Moussa", "fonction": "Secrétaire général"},
          {"nom": "BA", "prenom": "Ibrahima", "fonction": "Trésorier"},
          {"nom": "DIALLO", "prenom": "Aminata", "fonction": "Membre"},
        ]) {
          await db.insert("participants", {"reunion_id": 1, ...p});
        }

        await db.insert("interventions", {
          "reunion_id": 1,
          "participant_id": 1,
          "contenu":
              "Je déclare la séance ouverte et je vous remercie de votre présence.",
        });
        await db.insert("interventions", {
          "reunion_id": 1,
          "participant_id": 3,
          "contenu":
              "Le solde du compte est positif, nous avons un excédent de 420 000 FCFA ce trimestre.",
        });
      },
    );
  }

  Future<int> ajouterReunion(Map<String, Object?> reunion) async {
    final base = await db;
    return await base.insert("reunions", reunion);
  }

  Future<List<Map<String, dynamic>>> listerReunions() async {
    final base = await db;
    return await base.query("reunions", orderBy: "date_reunion DESC");
  }

  Future<Map<String, dynamic>?> getReunion(int id) async {
    final base = await db;
    final result = await base.query(
      "reunions",
      where: "id = ?",
      whereArgs: [id],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<int> terminerReunion(int id) async {
    final base = await db;
    return await base.update(
      "reunions",
      {"statut": "terminée"},
      where: "id = ?",
      whereArgs: [id],
    );
  }

  Future<int> ajouterParticipant(
      int reunionId, String nom, String prenom, String? fonction) async {
    final base = await db;
    return await base.insert("participants", {
      "reunion_id": reunionId,
      "nom": nom,
      "prenom": prenom,
      "fonction": fonction ?? "",
    });
  }

  Future<List<Map<String, dynamic>>> listerParticipants(int reunionId) async {
    final base = await db;
    return await base.query(
      "participants",
      where: "reunion_id = ?",
      whereArgs: [reunionId],
    );
  }

  Future<int> ajouterIntervention(
      int reunionId, int participantId, String contenu) async {
    final base = await db;
    return await base.insert("interventions", {
      "reunion_id": reunionId,
      "participant_id": participantId,
      "contenu": contenu,
    });
  }

  Future<List<Map<String, dynamic>>> listerInterventionsAvecParticipant(
      int reunionId) async {
    final base = await db;
    return await base.rawQuery('''
      SELECT  interventions.id,
              interventions.contenu,
              interventions.date_intervention,
              participants.nom,
              participants.prenom,
              participants.fonction
      FROM    interventions
      JOIN    participants ON interventions.participant_id = participants.id
      WHERE   interventions.reunion_id = ?
      ORDER BY interventions.date_intervention ASC
    ''', [reunionId]);
  }
}
