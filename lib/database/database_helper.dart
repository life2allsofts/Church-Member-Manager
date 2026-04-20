// lib/database/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/member.dart';
import '../models/leader.dart';
import '../models/call_schedule.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'church_members.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE members(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        firstName TEXT,
        middleName TEXT,
        lastName TEXT,
        gender TEXT,
        dateOfBirth TEXT,
        placeOfBirth TEXT,
        phoneNumber TEXT,
        email TEXT,
        membershipType TEXT,
        maritalStatus TEXT,
        addressLine1 TEXT,
        gpsAddress TEXT,
        hometown TEXT,
        streetName TEXT,
        apartmentNo TEXT,
        city TEXT,
        postalCode TEXT,
        nationality TEXT,
        countryOfBirth TEXT,
        familyMemberName TEXT,
        relationship TEXT,
        residentialAddress TEXT,
        telephone TEXT,
        locality TEXT,
        emailAddress TEXT,
        landmark TEXT,
        holyGhostBaptism TEXT,
        dateOfHolySpiritBaptism TEXT,
        waterBaptism TEXT,
        dateOfBaptism TEXT,
        dateOfConversion TEXT,
        formerChurch TEXT,
        dateOfJoiningUs TEXT,
        placeOfBaptism TEXT,
        officiatingMinisterBaptism TEXT,
        officiatingMinisterDistrict TEXT,
        communicant TEXT,
        positionInChurch TEXT,
        rolesPlayed TEXT,
        otherAppointments TEXT,
        ministry TEXT,
        zone TEXT,
        occupation TEXT,
        humStatus TEXT,
        levelOfEducation TEXT,
        schoolName TEXT,
        locationOfSchool TEXT,
        isEntrepreneur TEXT,
        isRetired TEXT,
        dateOfRetirement TEXT,
        hasDisability TEXT,
        disabilityNature TEXT,
        assistiveDevice TEXT,
        royal TEXT,
        royalStatus TEXT,
        traditionalArea TEXT,
        yearAppointed TEXT,
        parentGuardianName TEXT,
        parentGuardianContact TEXT,
        dedicated TEXT,
        dedicationDate TEXT,
        officiatingMinisterDedication TEXT,
        churchDedication TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE leaders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        phoneNumber TEXT,
        role TEXT,
        assignedMembersCount INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE call_schedules(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        leaderId INTEGER,
        memberId INTEGER,
        scheduledDate TEXT,
        status TEXT,
        notes TEXT,
        FOREIGN KEY(leaderId) REFERENCES leaders(id),
        FOREIGN KEY(memberId) REFERENCES members(id)
      )
    ''');
  }

  // Member CRUD
  Future<int> insertMember(Member member) async {
    Database db = await database;
    return await db.insert('members', member.toMap());
  }

  Future<List<Member>> getAllMembers() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('members');
    return List.generate(maps.length, (i) => Member.fromMap(maps[i]));
  }

  Future<int> deleteMember(int id) async {
    Database db = await database;
    return await db.delete('members', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> insertMultipleMembers(List<Member> members) async {
    Database db = await database;
    Batch batch = db.batch();
    for (var member in members) {
      batch.insert('members', member.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<void> clearMembers() async {
    Database db = await database;
    await db.delete('members');
  }

  // Leader CRUD
  Future<int> insertLeader(Leader leader) async {
    Database db = await database;
    return await db.insert('leaders', leader.toMap());
  }

  Future<List<Leader>> getAllLeaders() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('leaders');
    return List.generate(maps.length, (i) => Leader.fromMap(maps[i]));
  }

  Future<int> updateLeader(Leader leader) async {
    Database db = await database;
    return await db.update('leaders', leader.toMap(), where: 'id = ?', whereArgs: [leader.id]);
  }

  Future<int> deleteLeader(int id) async {
    Database db = await database;
    return await db.delete('leaders', where: 'id = ?', whereArgs: [id]);
  }

  // Call Schedule CRUD
  Future<int> insertCallSchedule(CallSchedule schedule) async {
    Database db = await database;
    return await db.insert('call_schedules', schedule.toMap());
  }

  Future<List<CallSchedule>> getAllCallSchedules() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('call_schedules');
    return List.generate(maps.length, (i) => CallSchedule.fromMap(maps[i]));
  }

  Future<List<CallSchedule>> getSchedulesByLeader(int leaderId) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'call_schedules',
      where: 'leaderId = ?',
      whereArgs: [leaderId],
    );
    return List.generate(maps.length, (i) => CallSchedule.fromMap(maps[i]));
  }

  Future<int> updateCallScheduleStatus(int id, String status) async {
    Database db = await database;
    return await db.update(
      'call_schedules',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteCallSchedulesForMember(int memberId) async {
    Database db = await database;
    await db.delete('call_schedules', where: 'memberId = ?', whereArgs: [memberId]);
  }

  // Schedule generation
  Future<void> generateCallSchedule(int membersPerLeader) async {
    List<Member> members = await getAllMembers();
    List<Leader> leaders = await getAllLeaders();
    
    if (members.isEmpty || leaders.isEmpty) return;

    // Clear existing schedules
    Database db = await database;
    await db.delete('call_schedules');

    List<CallSchedule> schedules = [];
    int leaderIndex = 0;

    for (var member in members) {
      Leader currentLeader = leaders[leaderIndex];
      
      schedules.add(CallSchedule(
        leaderId: currentLeader.id!,
        memberId: member.id!,
        scheduledDate: DateTime.now().add(Duration(days: schedules.length)),
        status: 'pending',
      ));

      // Update leader's assigned count
      currentLeader.assignedMembersCount++;
      await updateLeader(currentLeader);

      // Move to next leader if current has reached limit
      if (currentLeader.assignedMembersCount >= membersPerLeader) {
        leaderIndex++;
        if (leaderIndex >= leaders.length) {
          // Reset all leaders' counts and start over
          for (var leader in leaders) {
            leader.assignedMembersCount = 0;
            await updateLeader(leader);
          }
          leaderIndex = 0;
        }
      }
    }

    for (var schedule in schedules) {
      await insertCallSchedule(schedule);
    }
  }

  Future<Map<String, dynamic>> getScheduleSummary() async {
    Database db = await database;
    
    var result = await db.rawQuery('''
      SELECT 
        l.name as leaderName,
        COUNT(cs.id) as totalCalls,
        SUM(CASE WHEN cs.status = 'completed' THEN 1 ELSE 0 END) as completedCalls,
        SUM(CASE WHEN cs.status = 'pending' THEN 1 ELSE 0 END) as pendingCalls,
        SUM(CASE WHEN cs.status = 'missed' THEN 1 ELSE 0 END) as missedCalls
      FROM call_schedules cs
      JOIN leaders l ON cs.leaderId = l.id
      GROUP BY l.id
    ''');
    
    return {'data': result};
  }
}