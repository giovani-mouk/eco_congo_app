import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../providers/signalement_provider.dart';
import '../providers/auth_provider.dart';
import '../../domain/entities/enums.dart';

class SignalementScreen extends StatefulWidget {
  const SignalementScreen({super.key});

  @override
  State<SignalementScreen> createState() => _SignalementScreenState();
}

class _SignalementScreenState extends State<SignalementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  Priorite _priorite = Priorite.MOYENNE;
  
  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Signaler un déchet'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<SignalementProvider>(
        builder: (context, signalementProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Section
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: signalementProvider.imagePath != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              'https://via.placeholder.com/400x200',
                              fit: BoxFit.cover,
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.camera_alt,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Aucune photo',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Photo Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: signalementProvider.isLoading ? null : () async {
                            await signalementProvider.takePicture();
                          },
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Prendre une photo'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: signalementProvider.isLoading ? null : () async {
                            await signalementProvider.pickImageFromGallery();
                          },
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Galerie'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Location Section
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.location_on, color: Colors.green.shade600),
                              const SizedBox(width: 8),
                              const Text(
                                'Localisation',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              if (signalementProvider.currentLocation == null)
                                TextButton.icon(
                                  onPressed: signalementProvider.isLoading ? null : () async {
                                    await signalementProvider.getCurrentLocation();
                                  },
                                  icon: const Icon(Icons.gps_fixed),
                                  label: const Text('GPS'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (signalementProvider.currentLocation != null)
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.green.shade200),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.check_circle, color: Colors.green.shade600),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      signalementProvider.currentLocation!.formaterAdresse(),
                                      style: TextStyle(
                                        color: Colors.green.shade800,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Text(
                              'Localisation non déterminée',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 14,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Priority Section
                  const Text(
                    'Priorité',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  Row(
                    children: Priorite.values.map((priorite) {
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: FilterChip(
                            label: Text(_getPriorityText(priorite)),
                            selected: _priorite == priorite,
                            onSelected: (selected) {
                              setState(() {
                                _priorite = priorite;
                              });
                            },
                            backgroundColor: _getPriorityColor(priorite).withOpacity(0.1),
                            selectedColor: _getPriorityColor(priorite).withOpacity(0.3),
                            labelStyle: TextStyle(
                              color: _priorite == priorite 
                                  ? _getPriorityColor(priorite)
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Description Section
                  const Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Décrivez le type et la quantité de déchets...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignLabelWithHint: true,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez décrire le signalement';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Error Message
                  if (signalementProvider.errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error, color: Colors.red.shade600, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              signalementProvider.errorMessage!,
                              style: TextStyle(color: Colors.red.shade600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  
                  const SizedBox(height: 16),
                  
                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: (signalementProvider.isLoading || 
                               signalementProvider.currentLocation == null) ? null : () async {
                        if (_formKey.currentState!.validate()) {
                          final authProvider = Provider.of<AuthProvider>(context, listen: false);
                          await signalementProvider.createSignalement(
                            userId: authProvider.currentUser?.id ?? '',
                            description: _descriptionController.text,
                            priorite: _priorite,
                          );
                          
                          if (signalementProvider.currentSignalement != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Signalement créé avec succès!'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            context.go('/home');
                          }
                        }
                      },
                      icon: signalementProvider.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send),
                      label: Text(
                        signalementProvider.isLoading 
                            ? 'Envoi en cours...' 
                            : 'Envoyer le signalement',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _getPriorityText(Priorite priorite) {
    switch (priorite) {
      case Priorite.URGENTE:
        return 'Urgent';
      case Priorite.ELEVEE:
        return 'Élevée';
      case Priorite.MOYENNE:
        return 'Moyenne';
      case Priorite.FAIBLE:
        return 'Faible';
    }
  }

  Color _getPriorityColor(Priorite priorite) {
    switch (priorite) {
      case Priorite.URGENTE:
        return Colors.red;
      case Priorite.ELEVEE:
        return Colors.orange;
      case Priorite.MOYENNE:
        return Colors.yellow;
      case Priorite.FAIBLE:
        return Colors.green;
    }
  }
}
