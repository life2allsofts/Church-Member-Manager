// lib/screens/leaders_screen.dart
// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/leader.dart';
import '../models/member.dart';

class LeadersScreen extends StatefulWidget {
  const LeadersScreen({super.key});

  @override
  _LeadersScreenState createState() => _LeadersScreenState();
}

class _LeadersScreenState extends State<LeadersScreen> {
  List<Leader> _leaders = [];
  List<Member> _members = [];
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _roleController = TextEditingController();
  int _membersPerLeader = 10;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _roleController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final db = DatabaseHelper();
    final leaders = await db.getAllLeaders();
    final members = await db.getAllMembers();
    setState(() {
      _leaders = leaders;
      _members = members;
    });
  }

  Future<void> _addLeader(Leader leader) async {
    final db = DatabaseHelper();
    await db.insertLeader(leader);
    _loadData();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${leader.name} added as leader successfully')),
      );
    }
  }

  Future<void> _deleteLeader(Leader leader) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Leader'),
        content: Text('Are you sure you want to delete ${leader.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final db = DatabaseHelper();
              await db.deleteLeader(leader.id!);
              if (mounted) {
                Navigator.pop(context);
                _loadData();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${leader.name} deleted')),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _generateSchedule() async {
    if (_leaders.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one leader first'), backgroundColor: Colors.orange),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generate Call Schedule'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('How many members should each leader call?'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: _membersPerLeader.toString(),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Members per leader',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      _membersPerLeader = int.tryParse(value) ?? 10;
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final db = DatabaseHelper();
              
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const AlertDialog(
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Generating schedule...'),
                    ],
                  ),
                ),
              );
              
              await db.generateCallSchedule(_membersPerLeader);
              
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Schedule generated successfully!')),
                );
                _loadData();
              }
            },
            child: const Text('Generate', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  void _showAddLeaderDialog() {
    _nameController.clear();
    _phoneController.clear();
    _roleController.clear();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Leader Manually'),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) => value!.isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (value) => value!.isEmpty ? 'Enter phone number' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _roleController,
                decoration: const InputDecoration(
                  labelText: 'Role (e.g., Elder, Deacon)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.assignment_ind),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                final leader = Leader(
                  name: _nameController.text,
                  phoneNumber: _phoneController.text,
                  role: _roleController.text.isNotEmpty ? _roleController.text : 'Leader',
                  assignedMembersCount: 0,
                );
                _addLeader(leader);
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showSelectMemberDialog() {
    if (_members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No members found. Please import members first.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Create a local copy of members for filtering
    List<Member> filteredMembers = List.from(_members);
    TextEditingController searchController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            void filterMembers(String query) {
              setDialogState(() {
                if (query.isEmpty) {
                  filteredMembers = List.from(_members);
                } else {
                  filteredMembers = _members.where((member) {
                    final name = member.fullName.toLowerCase();
                    final phone = member.phoneNumber.toLowerCase();
                    final title = member.title.toLowerCase();
                    final membership = member.membershipType.toLowerCase();
                    final searchLower = query.toLowerCase();
                    
                    return name.contains(searchLower) || 
                           phone.contains(searchLower) || 
                           title.contains(searchLower) ||
                           membership.contains(searchLower);
                  }).toList();
                }
              });
            }

            return AlertDialog(
              title: const Text('Select Member to Add as Leader'),
              content: SizedBox(
                width: double.maxFinite,
                height: 500,
                child: Column(
                  children: [
                    // Search Bar
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: TextField(
                        controller: searchController,
                        decoration: InputDecoration(
                          hintText: 'Search by name, phone, title, or membership...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              searchController.clear();
                              filterMembers('');
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        autofocus: true,
                        onChanged: (value) {
                          filterMembers(value);
                        },
                      ),
                    ),
                    
                    // Results count
                    Container(
                      alignment: Alignment.centerLeft,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '${filteredMembers.length} members found',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                    
                    // Members List
                    Expanded(
                      child: filteredMembers.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.search_off, size: 48, color: Colors.grey[400]),
                                const SizedBox(height: 8),
                                Text(
                                  'No members found',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: filteredMembers.length,
                            itemBuilder: (context, index) {
                              final member = filteredMembers[index];
                              final isAlreadyLeader = _leaders.any(
                                (leader) => leader.name == member.fullName
                              );
                              
                              return Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: member.gender == 'Male' ? Colors.blue : Colors.pink,
                                    child: Text(
                                      member.firstName.isNotEmpty ? member.firstName[0] : '?',
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  title: Text(
                                    member.fullNameWithTitle,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('📞 ${member.phoneNumber}'),
                                      Text('💒 ${member.membershipType}'),
                                      if (member.positionInChurch.isNotEmpty)
                                        Text('👔 ${member.positionInChurch}'),
                                    ],
                                  ),
                                  trailing: isAlreadyLeader 
                                    ? const Icon(Icons.check_circle, color: Colors.green)
                                    : ElevatedButton.icon(
                                        icon: const Icon(Icons.person_add, size: 18),
                                        label: const Text('Add'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue,
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        ),
                                        onPressed: () {
                                          final leader = Leader(
                                            name: member.fullName,
                                            phoneNumber: member.phoneNumber,
                                            role: member.positionInChurch.isNotEmpty 
                                              ? member.positionInChurch 
                                              : 'Member',
                                            assignedMembersCount: 0,
                                          );
                                          _addLeader(leader);
                                          Navigator.pop(context);
                                        },
                                      ),
                                  enabled: !isAlreadyLeader,
                                  onTap: isAlreadyLeader 
                                    ? null 
                                    : () {
                                        final leader = Leader(
                                          name: member.fullName,
                                          phoneNumber: member.phoneNumber,
                                          role: member.positionInChurch.isNotEmpty 
                                            ? member.positionInChurch 
                                            : 'Member',
                                          assignedMembersCount: 0,
                                        );
                                        _addLeader(leader);
                                        Navigator.pop(context);
                                      },
                                ),
                              );
                            },
                          ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Leaders'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add),
            onPressed: _showSelectMemberDialog,
            tooltip: 'Add from Members',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddLeaderDialog,
            tooltip: 'Add Manually',
          ),
          IconButton(
            icon: const Icon(Icons.schedule),
            onPressed: _generateSchedule,
            tooltip: 'Generate Schedule',
          ),
        ],
      ),
      body: _leaders.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.people_outline, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('No leaders added yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _showSelectMemberDialog,
                        icon: const Icon(Icons.person_add),
                        label: const Text('Add from Members'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: _showAddLeaderDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Manually'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      ),
                    ],
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _leaders.length,
              itemBuilder: (context, index) {
                final leader = _leaders[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Text(
                        leader.name.isNotEmpty ? leader.name[0] : 'L',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(leader.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('📞 ${leader.phoneNumber}'),
                        Text('👔 ${leader.role}'),
                        Text('👥 Assigned: ${leader.assignedMembersCount} members'),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteLeader(leader),
                    ),
                    onTap: () => _showLeaderDetails(leader),
                  ),
                );
              },
            ),
      floatingActionButton: _leaders.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _showSelectMemberDialog,
              icon: const Icon(Icons.person_add),
              label: const Text('Add Leader'),
              backgroundColor: Colors.green,
            )
          : null,
    );
  }

  void _showLeaderDetails(Leader leader) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(leader.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📞 ${leader.phoneNumber}'),
            const SizedBox(height: 8),
            Text('👔 ${leader.role}'),
            const SizedBox(height: 8),
            Text('👥 Assigned Members: ${leader.assignedMembersCount}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}