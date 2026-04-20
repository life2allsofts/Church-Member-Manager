// lib/screens/schedule_screen.dart
// ignore_for_file: library_private_types_in_public_api, use_build_context_synchronously

import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/call_schedule.dart';
import '../models/leader.dart';
import '../models/member.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  _ScheduleScreenState createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  List<CallSchedule> _schedules = [];
  List<Leader> _leaders = [];
  List<Member> _members = [];
  int? _selectedLeaderId;
  String _filterStatus = 'All';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = DatabaseHelper();
    final schedules = await db.getAllCallSchedules();
    final leaders = await db.getAllLeaders();
    final members = await db.getAllMembers();
    
    setState(() {
      _schedules = schedules;
      _leaders = leaders;
      _members = members;
    });
  }

  List<CallSchedule> get _filteredSchedules {
    return _schedules.where((schedule) {
      if (_selectedLeaderId != null && schedule.leaderId != _selectedLeaderId) {
        return false;
      }
      if (_filterStatus != 'All' && schedule.status != _filterStatus) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> _updateStatus(CallSchedule schedule, String newStatus) async {
    final db = DatabaseHelper();
    await db.updateCallScheduleStatus(schedule.id!, newStatus);
    _loadData();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Call marked as $newStatus')),
    );
  }

  String _getLeaderName(int leaderId) {
    final leader = _leaders.firstWhere((l) => l.id == leaderId, orElse: () => Leader(name: 'Unknown', phoneNumber: '', role: ''));
    return leader.name;
  }

  String _getMemberName(int memberId) {
    final member = _members.firstWhere((m) => m.id == memberId, orElse: () => Member(
      title: '', firstName: 'Unknown', middleName: '', lastName: '',
      gender: '', placeOfBirth: '', phoneNumber: '', email: '',
      membershipType: '', maritalStatus: '', addressLine1: '', gpsAddress: '',
      hometown: '', streetName: '', apartmentNo: '', city: '', postalCode: '',
      nationality: '', countryOfBirth: '', familyMemberName: '', relationship: '',
      residentialAddress: '', telephone: '', locality: '', emailAddress: '',
      landmark: '', holyGhostBaptism: '', waterBaptism: '', formerChurch: '',
      placeOfBaptism: '', officiatingMinisterBaptism: '', officiatingMinisterDistrict: '',
      communicant: '', positionInChurch: '', rolesPlayed: '', otherAppointments: '',
      ministry: '', zone: '', occupation: '', humStatus: '', levelOfEducation: '',
      schoolName: '', locationOfSchool: '', isEntrepreneur: '', isRetired: '',
      hasDisability: '', disabilityNature: '', assistiveDevice: '', royal: '',
      royalStatus: '', traditionalArea: '', yearAppointed: '', parentGuardianName: '',
      parentGuardianContact: '', dedicated: '', officiatingMinisterDedication: '',
      churchDedication: '',
    ));
    return member.fullName;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Call Schedule'),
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
          // Filters
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DropdownButtonFormField<int?>(
                  decoration: const InputDecoration(
                    labelText: 'Filter by Leader',
                    border: OutlineInputBorder(),
                  ),
                  initialValue: _selectedLeaderId,
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All Leaders')),
                    ..._leaders.map((leader) => DropdownMenuItem(
                      value: leader.id,
                      child: Text(leader.name),
                    )),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedLeaderId = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'All', label: Text('All')),
                    ButtonSegment(value: 'pending', label: Text('Pending')),
                    ButtonSegment(value: 'completed', label: Text('Completed')),
                    ButtonSegment(value: 'missed', label: Text('Missed')),
                  ],
                  selected: {_filterStatus},
                  onSelectionChanged: (Set<String> selection) {
                    setState(() {
                      _filterStatus = selection.first;
                    });
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _filteredSchedules.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No schedules found', style: TextStyle(fontSize: 18, color: Colors.grey)),
                        SizedBox(height: 8),
                        Text('Generate a schedule from the Leaders screen', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredSchedules.length,
                    itemBuilder: (context, index) {
                      final schedule = _filteredSchedules[index];
                      final member = _members.cast<Member?>().firstWhere((m) => m?.id == schedule.memberId, orElse: () => null);
                      
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getStatusColor(schedule.status),
                            child: Icon(
                              schedule.status == 'completed' ? Icons.check : 
                              schedule.status == 'missed' ? Icons.close : Icons.schedule,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            _getMemberName(schedule.memberId),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Leader: ${_getLeaderName(schedule.leaderId)}'),
                              Text('📞 ${member?.phoneNumber ?? 'No phone'}'),
                              Text('📅 ${_formatDate(schedule.scheduledDate)}'),
                              Text('Status: ${schedule.status.toUpperCase()}'),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            itemBuilder: (context) => [
                              if (schedule.status == 'pending')
                                const PopupMenuItem(
                                  value: 'completed',
                                  child: Row(
                                    children: [
                                      Icon(Icons.check_circle, color: Colors.green),
                                      SizedBox(width: 8),
                                      Text('Mark as Completed'),
                                    ],
                                  ),
                                ),
                              if (schedule.status == 'pending')
                                const PopupMenuItem(
                                  value: 'missed',
                                  child: Row(
                                    children: [
                                      Icon(Icons.cancel, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text('Mark as Missed'),
                                    ],
                                  ),
                                ),
                              const PopupMenuItem(
                                value: 'details',
                                child: Row(
                                  children: [
                                    Icon(Icons.info, color: Colors.blue),
                                    SizedBox(width: 8),
                                    Text('View Details'),
                                  ],
                                ),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'completed' || value == 'missed') {
                                _updateStatus(schedule, value);
                              } else if (value == 'details') {
                                _showScheduleDetails(schedule);
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed': return Colors.green;
      case 'missed': return Colors.red;
      default: return Colors.orange;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showScheduleDetails(CallSchedule schedule) {
    final leader = _leaders.firstWhere((l) => l.id == schedule.leaderId);
    final member = _members.firstWhere((m) => m.id == schedule.memberId);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Call Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('👤 Member: ${member.fullNameWithTitle}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('📞 ${member.phoneNumber}'),
              if (member.email.isNotEmpty) Text('📧 ${member.email}'),
              const Divider(),
              Text('👔 Leader: ${leader.name}'),
              Text('📞 ${leader.phoneNumber}'),
              const Divider(),
              Text('📅 Date: ${_formatDate(schedule.scheduledDate)}'),
              Text('✅ Status: ${schedule.status.toUpperCase()}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (schedule.status == 'pending')
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _updateStatus(schedule, 'completed');
              },
              child: const Text('Mark Completed', style: TextStyle(color: Colors.green)),
            ),
        ],
      ),
    );
  }
}