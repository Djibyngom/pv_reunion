abstract class DbService {
  Future<int> ajouterReunion(Map<String, Object?> reunion);
  Future<List<Map<String, dynamic>>> listerReunions();
  Future<Map<String, dynamic>?> getReunion(int id);
  Future<int> terminerReunion(int id);
  Future<int> ajouterParticipant(int reunionId, String nom, String prenom, String? fonction);
  Future<List<Map<String, dynamic>>> listerParticipants(int reunionId);
  Future<int> ajouterIntervention(int reunionId, int participantId, String contenu);
  Future<List<Map<String, dynamic>>> listerInterventionsAvecParticipant(int reunionId);
}
