class DbHelper {
  DbHelper._();
  factory DbHelper() => throw UnsupportedError("No platform implementation found");

  Future<int> ajouterReunion(Map<String, Object?> reunion) =>
      throw UnimplementedError();
  Future<List<Map<String, dynamic>>> listerReunions() =>
      throw UnimplementedError();
  Future<Map<String, dynamic>?> getReunion(int id) =>
      throw UnimplementedError();
  Future<int> terminerReunion(int id) =>
      throw UnimplementedError();
  Future<int> ajouterParticipant(int reunionId, String nom, String prenom, String? fonction) =>
      throw UnimplementedError();
  Future<List<Map<String, dynamic>>> listerParticipants(int reunionId) =>
      throw UnimplementedError();
  Future<int> ajouterIntervention(int reunionId, int participantId, String contenu) =>
      throw UnimplementedError();
  Future<List<Map<String, dynamic>>> listerInterventionsAvecParticipant(int reunionId) =>
      throw UnimplementedError();
}
