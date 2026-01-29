import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AgendaScreen extends StatelessWidget {
  const AgendaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendrier de collecte'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () {
              _showCalendarDialog(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Quarter Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sélectionner votre quartier',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.location_city),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'poto-poto', child: Text('Poto-Poto')),
                        DropdownMenuItem(value: 'brazzaville-ville', child: Text('Brazzaville-Ville')),
                        DropdownMenuItem(value: 'moungali', child: Text('Moungali')),
                        DropdownMenuItem(value: 'ouenze', child: Text('Ouenzé')),
                        DropdownMenuItem(value: 'talangai', child: Text('Talangaï')),
                        DropdownMenuItem(value: 'mfilou', child: Text('Mfilou')),
                        DropdownMenuItem(value: 'madibou', child: Text('Madibou')),
                        DropdownMenuItem(value: 'djembe', child: Text('Djémbo')),
                      ],
                      onChanged: (value) {
                        // Update schedule based on selected quarter
                      },
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Next Collections
            const Text(
              'Prochaines collectes',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Collection Schedule Cards
            _buildCollectionCard(
              'Lundi',
              'Poto-Poto, Moungali',
              '06:00 - 08:00',
              'Déchets ménagers',
              Colors.blue,
              Icons.home,
            ),
            
            _buildCollectionCard(
              'Mardi',
              'Brazzaville-Ville, Ouenzé',
              '06:00 - 08:00',
              'Déchets recyclables',
              Colors.green,
              Icons.recycling,
            ),
            
            _buildCollectionCard(
              'Mercredi',
              'Talangaï, Mfilou',
              '06:00 - 08:00',
              'Déchets ménagers',
              Colors.blue,
              Icons.home,
            ),
            
            _buildCollectionCard(
              'Jeudi',
              'Madibou, Djémbo',
              '06:00 - 08:00',
              'Déchets organiques',
              Colors.orange,
              Icons.compost,
            ),
            
            _buildCollectionCard(
              'Vendredi',
              'Tous les quartiers',
                  '06:00 - 08:00',
              'Grande collecte',
              Colors.red,
              Icons.delete_sweep,
            ),
            
            const SizedBox(height: 24),
            
            // Tips Section
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.lightbulb, color: Colors.green.shade600),
                        const SizedBox(width: 8),
                        const Text(
                          'Conseils',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildTip('Sortez vos déchets 30min avant l\'heure de collecte'),
                    _buildTip('Utilisez des sacs fermés et étanches'),
                    _buildTip('Séparez les déchets recyclables des autres'),
                    _buildTip('Ne déposez pas les déchets la veille'),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Notification Settings
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('Rappel collecte'),
                      subtitle: const Text('1 jour avant'),
                      value: true,
                      onChanged: (value) {},
                    ),
                    SwitchListTile(
                      title: const Text('Alerte changement'),
                      subtitle: const Text('En cas de modification'),
                      value: true,
                      onChanged: (value) {},
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollectionCard(
    String day,
    String quarters,
    String time,
    String type,
    Color color,
    IconData icon,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(
          day,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(quarters),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    type,
                    style: TextStyle(
                      fontSize: 10,
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.notifications_active),
        onTap: () {
          // Set reminder
        },
      ),
    );
  }

  Widget _buildTip(String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle,
            size: 16,
            color: Colors.green.shade600,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tip,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showCalendarDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Calendrier mensuel'),
        content: SizedBox(
          width: double.maxFinite,
          height: 300,
          child: Column(
            children: [
              // Calendar placeholder
              Container(
                height: 250,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.calendar_month, size: 48, color: Colors.grey),
                      SizedBox(height: 8),
                      Text('Calendrier interactif'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}
