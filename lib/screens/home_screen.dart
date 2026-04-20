// lib/screens/home_screen.dart
// ignore_for_file: use_key_in_widget_constructors, library_private_types_in_public_api, deprecated_member_use

import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});  // Add const constructor

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _memberCount = 0;
  int _leaderCount = 0;
  List<Map<String, dynamic>> _summaryData = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = DatabaseHelper();
    final members = await db.getAllMembers();
    final leaders = await db.getAllLeaders();
    final summary = await db.getScheduleSummary();
    
    setState(() {
      _memberCount = members.length;
      _leaderCount = leaders.length;
      _summaryData = (summary['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Church Member Manager'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue[800]),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.church, size: 40, color: Colors.white),
                  SizedBox(height: 8),
                  Text('Church Management', style: TextStyle(color: Colors.white, fontSize: 20)),
                  Text('v1.0.0', style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Dashboard'),
              onTap: () {
                Navigator.pop(context);
                _loadData();
              },
            ),
            ListTile(
              leading: const Icon(Icons.upload_file),
              title: const Text('Import Members'),
              onTap: () => Navigator.pushNamed(context, '/import'),
            ),
            ListTile(
              leading: const Icon(Icons.people),
              title: const Text('Members List'),
              onTap: () => Navigator.pushNamed(context, '/members'),
            ),
            ListTile(
              leading: const Icon(Icons.people_outline),
              title: const Text('Manage Leaders'),
              onTap: () => Navigator.pushNamed(context, '/leaders'),
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Call Schedule'),
              onTap: () => Navigator.pushNamed(context, '/schedule'),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats Cards
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Total Members',
                      _memberCount.toString(),
                      Icons.people,
                      Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Total Leaders',
                      _leaderCount.toString(),
                      Icons.people_outline,
                      Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Avg Calls/Leader',
                      _leaderCount > 0 ? (_memberCount / _leaderCount).ceil().toString() : '0',
                      Icons.phone,
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Pending Calls',
                      _getPendingCallsCount().toString(),
                      Icons.pending_actions,
                      Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Quick Actions
              const Text('Quick Actions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/import'),
                    icon: const Icon(Icons.upload),
                    label: const Text('Import Excel'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/leaders'),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Leaders'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/schedule'),
                    icon: const Icon(Icons.calendar_today),
                    label: const Text('View Schedule'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Recent Schedule Summary
              if (_summaryData.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Leader Performance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        ..._summaryData.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['leaderName']?.toString() ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  _buildStatusChip('Total: ${item['totalCalls'] ?? 0}', Colors.grey),
                                  const SizedBox(width: 8),
                                  _buildStatusChip('Completed: ${item['completedCalls'] ?? 0}', Colors.green),
                                  const SizedBox(width: 8),
                                  _buildStatusChip('Pending: ${item['pendingCalls'] ?? 0}', Colors.orange),
                                ],
                              ),
                              const Divider(),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  int _getPendingCallsCount() {
    int total = 0;
    for (var item in _summaryData) {
      total += (item['pendingCalls'] as int?) ?? 0;
    }
    return total;
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(title, style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label, style: TextStyle(fontSize: 12, color: color)),
    );
  }
}