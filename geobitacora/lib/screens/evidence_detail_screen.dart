import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/field_evidence.dart';
import '../providers/evidence_provider.dart';
import '../widgets/evidence_details_card.dart';

class EvidenceDetailScreen extends StatelessWidget {
  const EvidenceDetailScreen({super.key});

  Future<void> _confirmDelete(
    BuildContext context,
    FieldEvidence evidence,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar reporte'),
        content: Text(
          '¿Seguro que deseas eliminar "${evidence.title}"? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<EvidenceProvider>().deleteEvidence(evidence.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reporte eliminado de la bitácora.')),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final evidence = ModalRoute.of(context)!.settings.arguments as FieldEvidence;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Evidencia'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => _confirmDelete(context, evidence),
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Eliminar reporte',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Hero(
              tag: 'evidence_${evidence.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.memory(
                  evidence.imageBytes,
                  width: double.infinity,
                  height: 260,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 12),
            EvidenceDetailsCard(evidence: evidence),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Volver al Inicio'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}