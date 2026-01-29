import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/index.dart';
import '../models/index.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    
    // Charger les données initiales
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    final signalementProvider = Provider.of<SignalementProvider>(context, listen: false);
    final educationProvider = Provider.of<EducationProvider>(context, listen: false);
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
    
    await Future.wait([
      signalementProvider.refresh(),
      educationProvider.refreshAll(),
    ]);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (!authProvider.isAdmin) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Accès refusé'),
              backgroundColor: Colors.red,
            ),
            body: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.block, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Accès réservé aux administrateurs',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Administration ECO CONGO'),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              tabs: const [
                Tab(icon: Icon(Icons.report_problem), text: 'Signalements'),
                Tab(icon: Icon(Icons.people), text: 'Utilisateurs'),
                Tab(icon: Icon(Icons.school), text: 'Éducation'),
                Tab(icon: Icon(Icons.analytics), text: 'Statistiques'),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _loadInitialData,
              ),
            ],
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildSignalementsTab(),
              _buildUsersTab(),
              _buildEducationTab(),
              _buildStatsTab(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSignalementsTab() {
    return Consumer<SignalementProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final signalements = provider.signalements;
        final pendingCount = provider.pendingSignalements.length;
        final urgentCount = provider.urgentSignalements.length;

        return Column(
          children: [
            // Statistiques rapides
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey.shade100,
              child: Row(
                children: [
                  Expanded(
                    child: _buildQuickStat(
                      'Total',
                      '${signalements.length}',
                      Icons.list,
                      Colors.blue,
                    ),
                  ),
                  Expanded(
                    child: _buildQuickStat(
                      'En attente',
                      '$pendingCount',
                      Icons.pending,
                      Colors.orange,
                    ),
                  ),
                  Expanded(
                    child: _buildQuickStat(
                      'Urgents',
                      '$urgentCount',
                      Icons.warning,
                      Colors.red,
                    ),
                  ),
                ],
              ),
            ),
            
            // Liste des signalements
            Expanded(
              child: signalements.isEmpty
                  ? const Center(
                      child: Text('Aucun signalement trouvé'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: signalements.length,
                      itemBuilder: (context, index) {
                        final signalement = signalements[index];
                        return _buildSignalementCard(signalement, provider);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildUsersTab() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Gestion des utilisateurs',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Fonctionnalité bientôt disponible',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationTab() {
    return Consumer<EducationProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final articles = provider.articles;

        return Column(
          children: [
            // Bouton d'ajout
            Container(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                onPressed: () => _showAddArticleDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Ajouter un article'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            
            // Liste des articles
            Expanded(
              child: articles.isEmpty
                  ? const Center(
                      child: Text('Aucun article trouvé'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(8),
                      itemCount: articles.length,
                      itemBuilder: (context, index) {
                        final article = articles[index];
                        return _buildArticleCard(article, provider);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatsTab() {
    return Consumer<SignalementProvider>(
      builder: (context, provider, child) {
        final stats = provider.stats;
        final signalements = provider.signalements;
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Statistiques générales',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              // Cartes de statistiques
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.5,
                children: [
                  _buildStatCard(
                    'Signalements totaux',
                    '${signalements.length}',
                    Icons.report_problem,
                    Colors.blue,
                  ),
                  _buildStatCard(
                    'Taux de résolution',
                    '${_calculateResolutionRate(signalements)}%',
                    Icons.trending_up,
                    Colors.green,
                  ),
                  _buildStatCard(
                    'Signalements urgents',
                    '${provider.urgentSignalements.length}',
                    Icons.warning,
                    Colors.red,
                  ),
                  _buildStatCard(
                    'En attente',
                    '${provider.pendingSignalements.length}',
                    Icons.pending,
                    Colors.orange,
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              const Text(
                'Répartition par priorité',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              // Graphique simple des priorités
              _buildPriorityChart(provider),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickStat(String title, String value, IconData icon, Color color) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignalementCard(Signalement signalement, SignalementProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getPriorityColor(signalement.priorite),
          child: const Icon(Icons.warning, color: Colors.white),
        ),
        title: Text(signalement.description),
        subtitle: Text(
          '${signalement.dateSignalement.day}/${signalement.dateSignalement.month}/${signalement.dateSignalement.year}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              signalement.statut.name,
              style: TextStyle(
                color: _getStatusColor(signalement.statut),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'approve') {
                  await provider.updateStatut(signalement.id, Statut.EN_COURS);
                } else if (value == 'complete') {
                  await provider.updateStatut(signalement.id, Statut.COLLECTE);
                } else if (value == 'cancel') {
                  await provider.updateStatut(signalement.id, Statut.ANNULE);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'approve',
                  child: Row(
                    children: [
                      Icon(Icons.check, color: Colors.green),
                      SizedBox(width: 8),
                      Text('Approuver'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'complete',
                  child: Row(
                    children: [
                      Icon(Icons.done_all, color: Colors.blue),
                      SizedBox(width: 8),
                      Text('Marquer comme collecté'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'cancel',
                  child: Row(
                    children: [
                      Icon(Icons.cancel, color: Colors.red),
                      SizedBox(width: 8),
                      Text('Annuler'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticleCard(ContenuEducatif article, EducationProvider provider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.teal,
          child: Text(
            article.getIconeType(),
            style: const TextStyle(fontSize: 20),
          ),
        ),
        title: Text(article.titre),
        subtitle: Text(article.type.name),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'edit') {
              // TODO: Implémenter l'édition
            } else if (value == 'delete') {
              await provider.deleteArticle(article.id);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('Modifier'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Supprimer'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityChart(SignalementProvider provider) {
    final counts = provider.getSignalementCountByPriorite();
    
    return Card(
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildPriorityBar('Urgente', counts[Priorite.URGENTE] ?? 0, Colors.red),
            const SizedBox(height: 8),
            _buildPriorityBar('Élevée', counts[Priorite.ELEVEE] ?? 0, Colors.orange),
            const SizedBox(height: 8),
            _buildPriorityBar('Moyenne', counts[Priorite.MOYENNE] ?? 0, Colors.yellow),
            const SizedBox(height: 8),
            _buildPriorityBar('Faible', counts[Priorite.FAIBLE] ?? 0, Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildPriorityBar(String label, int count, Color color) {
    final totalCount = count; // Simplifié pour l'exemple
    final percentage = totalCount > 0 ? 1.0 : 0.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text('$count'),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: Colors.grey.shade300,
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: percentage,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: color,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showAddArticleDialog() {
    // TODO: Implémenter le dialogue d'ajout d'article
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fonctionnalité bientôt disponible')),
    );
  }

  int _calculateResolutionRate(List<Signalement> signalements) {
    if (signalements.isEmpty) return 0;
    
    final resolved = signalements
        .where((s) => s.statut == Statut.COLLECTE)
        .length;
    
    return ((resolved / signalements.length) * 100).round();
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

  Color _getStatusColor(Statut statut) {
    switch (statut) {
      case Statut.EN_ATTENTE:
        return Colors.grey;
      case Statut.EN_COURS:
        return Colors.blue;
      case Statut.COLLECTE:
        return Colors.green;
      case Statut.ANNULE:
        return Colors.red;
    }
  }
}
