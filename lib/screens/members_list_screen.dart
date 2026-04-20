// lib/screens/members_list_screen.dart
// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/member.dart';
import '../models/leader.dart';

class MembersListScreen extends StatefulWidget {
  const MembersListScreen({super.key});

  @override
  _MembersListScreenState createState() => _MembersListScreenState();
}

class _MembersListScreenState extends State<MembersListScreen> {
  List<Member> _members = [];
  List<Member> _filteredMembers = [];
  List<Leader> _leaders = [];
  String _searchQuery = '';
  String _selectedFilter = 'All';
  
  final List<String> _filters = ['All', 'Officer', 'Full Member', 'New Member'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = DatabaseHelper();
    final members = await db.getAllMembers();
    final leaders = await db.getAllLeaders();
    setState(() {
      _members = members;
      _leaders = leaders;
      _applyFilter();
    });
  }

  bool _isMemberLeader(Member member) {
    return _leaders.any((leader) => leader.name == member.fullName);
  }

  Future<void> _makeLeader(Member member) async {
    final db = DatabaseHelper();
    
    // Check if already a leader
    if (_isMemberLeader(member)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This member is already a leader'), backgroundColor: Colors.orange),
      );
      return;
    }
    
    final leader = Leader(
      name: member.fullName,
      phoneNumber: member.phoneNumber,
      role: member.positionInChurch.isNotEmpty ? member.positionInChurch : 'Member',
      assignedMembersCount: 0,
    );
    
    await db.insertLeader(leader);
    await _loadData();
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${member.fullName} is now a leader!'), backgroundColor: Colors.green),
    );
  }

  void _applyFilter() {
    setState(() {
      _filteredMembers = _members.where((member) {
        bool matchesSearch = _searchQuery.isEmpty ||
            member.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            member.phoneNumber.contains(_searchQuery);
        
        bool matchesFilter = _selectedFilter == 'All' ||
            member.membershipType == _selectedFilter;
        
        return matchesSearch && matchesFilter;
      }).toList();
    });
  }

  Future<void> _deleteMember(Member member) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Member'),
        content: Text('Are you sure you want to delete ${member.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final db = DatabaseHelper();
              await db.deleteMember(member.id!);
              await db.deleteCallSchedulesForMember(member.id!);
              Navigator.pop(context);
              _loadData();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${member.fullName} deleted')),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Members (${_filteredMembers.length})'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by name or phone...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                  ),
                  onChanged: (value) {
                    _searchQuery = value;
                    _applyFilter();
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((filter) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(filter),
                          selected: _selectedFilter == filter,
                          onSelected: (selected) {
                            setState(() {
                              _selectedFilter = filter;
                              _applyFilter();
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _filteredMembers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text('No members found', style: TextStyle(fontSize: 18, color: Colors.grey)),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () => Navigator.pushNamed(context, '/import'),
                          icon: const Icon(Icons.upload),
                          label: const Text('Import Members'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredMembers.length,
                    itemBuilder: (context, index) {
                      final member = _filteredMembers[index];
                      final isLeader = _isMemberLeader(member);
                      
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: member.gender == 'Male' ? Colors.blue : Colors.pink,
                            child: Text(
                              member.firstName.isNotEmpty ? member.firstName[0] : '?',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  member.fullNameWithTitle,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                              if (isLeader)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'LEADER',
                                    style: TextStyle(color: Colors.white, fontSize: 10),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${member.membershipType} • ${member.phoneNumber}'),
                              if (member.ministry.isNotEmpty)
                                Text('Ministry: ${member.ministry}', style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'view',
                                child: Text('View Details'),
                              ),
                              if (!isLeader)
                                const PopupMenuItem(
                                  value: 'make_leader',
                                  child: Text('Make Leader', style: TextStyle(color: Colors.green)),
                                ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'delete') {
                                _deleteMember(member);
                              } else if (value == 'view') {
                                _showMemberDetails(member);
                              } else if (value == 'make_leader') {
                                _makeLeader(member);
                              }
                            },
                          ),
                          onTap: () => _showMemberDetails(member),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: _members.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.pushNamed(context, '/import'),
              icon: const Icon(Icons.upload),
              label: const Text('Import Members'),
              backgroundColor: Colors.blue,
            )
          : null,
    );
  }

  void _showMemberDetails(Member member) {
    final isLeader = _isMemberLeader(member);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Expanded(child: Text(member.fullNameWithTitle)),
            if (isLeader)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('LEADER', style: TextStyle(color: Colors.white, fontSize: 10)),
              ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('📞 Phone', member.phoneNumber),
              _buildDetailRow('📧 Email', member.email.isNotEmpty ? member.email : 'N/A'),
              _buildDetailRow('📅 Birthday', member.dateOfBirth != null 
                ? '${member.dateOfBirth!.day}/${member.dateOfBirth!.month}/${member.dateOfBirth!.year}' 
                : 'N/A'),
              _buildDetailRow('💒 Membership', member.membershipType),
              _buildDetailRow('💍 Marital Status', member.maritalStatus),
              _buildDetailRow('🏠 Hometown', member.hometown),
              _buildDetailRow('📍 Zone', member.zone),
              _buildDetailRow('💼 Occupation', member.occupation),
              _buildDetailRow('🎓 Education', member.levelOfEducation),
              _buildDetailRow('⛪ Ministry', member.ministry),
              _buildDetailRow('👔 Position', member.positionInChurch),
              _buildDetailRow('🗺️ GPS Address', member.gpsAddress),
            ],
          ),
        ),
        actions: [
          if (!isLeader)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _makeLeader(member);
              },
              child: const Text('Make Leader', style: TextStyle(color: Colors.green)),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value.isNotEmpty ? value : 'N/A')),
        ],
      ),
    );
  }
}