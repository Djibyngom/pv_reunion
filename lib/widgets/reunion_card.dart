import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReunionCard extends StatelessWidget {
  final Map<String, dynamic> reunion;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const ReunionCard({
    super.key,
    required this.reunion,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final statut = reunion["statut"] as String;
    final isEnCours = statut == "en_cours";

    final dateStr = reunion["date_reunion"] as String? ?? "";
    DateTime? date;
    try {
      date = DateTime.parse(dateStr);
    } catch (_) {}

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reunion["titre"] as String? ?? "",
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.calendar_today,
                            size: 14, color: Colors.grey.shade600),
                        const SizedBox(width: 4),
                        Text(
                          date != null
                              ? DateFormat("dd/MM/yyyy", "fr_FR").format(date)
                              : dateStr,
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.category,
                            size: 14, color: Colors.grey.shade600),
                        const SizedBox(width: 4),
                        Text(
                          reunion["type_reunion"] as String? ?? "",
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                    if ((reunion["lieu"] as String?)?.isNotEmpty == true)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Icon(Icons.location_on,
                                size: 14, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text(
                              reunion["lieu"] as String? ?? "",
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isEnCours
                      ? Theme.of(context).colorScheme.secondary.withAlpha(40)
                      : Theme.of(context).colorScheme.tertiary.withAlpha(40),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isEnCours ? "en cours" : "terminée",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isEnCours
                        ? Theme.of(context).colorScheme.secondary
                        : Theme.of(context).colorScheme.tertiary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isEnCours ? Icons.arrow_forward_ios : Icons.description,
                size: 18,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
