import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../state/app_state.dart';
import '../../../data/remote/api_service.dart';
import '../widgets/collaborator_card.dart';
import '../widgets/shared_alert_card.dart';

class CollaborationPage extends StatefulWidget {
  const CollaborationPage({super.key});

  @override
  State<CollaborationPage> createState() => _CollaborationPageState();
}

class _CollaborationPageState extends State<CollaborationPage> {
  final ApiService _apiService = ApiService();
  List<Map<String, dynamic>> _collaborators = [];
  List<Map<String, dynamic>> _sharedAlerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCollaborationData();
  }

  Future<void> _loadCollaborationData() async {
    setState(() => _isLoading = true);

    try {
      // Replace with actual farm ID
      final collaborators = await _apiService.getCollaborators('farm_1');
      setState(() {
        _collaborators = collaborators;
      });

      // Load shared alerts from state
      final appState = Provider.of<AppState>(context, listen: false);
      setState(() {
        _sharedAlerts = appState.sharedAlerts;
      });
    } catch (e) {
      print('Error loading collaboration data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Team Collaboration'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Team Members'),
              Tab(text: 'Shared Alerts'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () => _showAddCollaboratorDialog(),
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _buildCollaboratorsTab(),
                  _buildAlertsTab(),
                ],
              ),
      ),
    );
  }

  Widget _buildCollaboratorsTab() {
    if (_collaborators.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No collaborators yet',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _showAddCollaboratorDialog(),
              child: const Text('Add Collaborator'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _collaborators.length,
      itemBuilder: (context, index) {
        return CollaboratorCard(
          collaborator: _collaborators[index],
          onTap: () {},
        );
      },
    );
  }

  Widget _buildAlertsTab() {
    if (_sharedAlerts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'No shared alerts',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _sharedAlerts.length,
      itemBuilder: (context, index) {
        return SharedAlertCard(
          alert: _sharedAlerts[index],
          onTap: () {},
        );
      },
    );
  }

  void _showAddCollaboratorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Collaborator'),
        content: TextField(
          decoration: const InputDecoration(
            labelText: 'User ID or Email',
            hintText: 'Enter collaborator identifier',
          ),
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              _addCollaborator(value);
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Get value from text field and add
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _addCollaborator(String identifier) async {
    try {
      // Add collaborator via API
      // await _apiService.addCollaborator('farm_1', identifier);
      await _loadCollaborationData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add collaborator: $e')),
      );
    }
  }
}

