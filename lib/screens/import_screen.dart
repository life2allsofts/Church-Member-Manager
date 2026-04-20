// lib/screens/import_screen.dart
// ignore_for_file: use_key_in_widget_constructors, library_private_types_in_public_api, avoid_print, use_build_context_synchronously, empty_catches

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/member.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  _ImportScreenState createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  bool _isImporting = false;
  String _status = '';

  Future<void> _importExcel() async {
    try {
      setState(() {
        _isImporting = true;
        _status = 'Selecting file...';
      });

      // Use FilePicker.platform with path instead of bytes
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
        withReadStream: false,
        withData: false, // Don't load bytes into memory
      );

      if (result == null) {
        setState(() {
          _isImporting = false;
          _status = 'Import cancelled';
        });
        return;
      }

      setState(() {
        _status = 'Reading Excel file...';
      });

      // Get the file path
      String filePath = result.files.single.path!;
      
      // Read the file from path
      File file = File(filePath);
      if (!await file.exists()) {
        throw Exception('File does not exist');
      }
      
      // Read bytes from the file
      var bytes = await file.readAsBytes();
      if (bytes.isEmpty) {
        throw Exception('File is empty');
      }
      
      var excel = Excel.decodeBytes(bytes);
      var sheet = excel.tables[excel.tables.keys.first];
      
      if (sheet == null) {
        throw Exception('No sheet found in the Excel file');
      }

      setState(() {
        _status = 'Parsing data...';
      });

      List<Member> members = [];
      int rowCount = 0;
      int errorCount = 0;

      // Skip header row (row 0)
      for (var row in sheet.rows.skip(1)) {
        if (row.isEmpty || row.length < 10) continue;
        
        try {
          Member member = Member(
            title: _getCellValue(row, 0),
            firstName: _getCellValue(row, 1),
            middleName: _getCellValue(row, 2),
            lastName: _getCellValue(row, 3),
            gender: _getCellValue(row, 4),
            dateOfBirth: _parseDate(_getCellValue(row, 5)),
            placeOfBirth: _getCellValue(row, 6),
            phoneNumber: _getCellValue(row, 7),
            email: _getCellValue(row, 8),
            membershipType: _getCellValue(row, 9),
            maritalStatus: _getCellValue(row, 10),
            addressLine1: _getCellValue(row, 11),
            gpsAddress: _getCellValue(row, 12),
            hometown: _getCellValue(row, 13),
            streetName: _getCellValue(row, 14),
            apartmentNo: _getCellValue(row, 15),
            city: _getCellValue(row, 16),
            postalCode: _getCellValue(row, 17),
            nationality: _getCellValue(row, 18),
            countryOfBirth: _getCellValue(row, 19),
            familyMemberName: _getCellValue(row, 20),
            relationship: _getCellValue(row, 21),
            residentialAddress: _getCellValue(row, 22),
            telephone: _getCellValue(row, 23),
            locality: _getCellValue(row, 24),
            emailAddress: _getCellValue(row, 25),
            landmark: _getCellValue(row, 26),
            holyGhostBaptism: _getCellValue(row, 27),
            dateOfHolySpiritBaptism: _parseDate(_getCellValue(row, 28)),
            waterBaptism: _getCellValue(row, 29),
            dateOfBaptism: _parseDate(_getCellValue(row, 30)),
            dateOfConversion: _parseDate(_getCellValue(row, 31)),
            formerChurch: _getCellValue(row, 32),
            dateOfJoiningUs: _parseDate(_getCellValue(row, 33)),
            placeOfBaptism: _getCellValue(row, 34),
            officiatingMinisterBaptism: _getCellValue(row, 35),
            officiatingMinisterDistrict: _getCellValue(row, 36),
            communicant: _getCellValue(row, 37),
            positionInChurch: _getCellValue(row, 38),
            rolesPlayed: _getCellValue(row, 39),
            otherAppointments: _getCellValue(row, 40),
            ministry: _getCellValue(row, 41),
            zone: _getCellValue(row, 42),
            occupation: _getCellValue(row, 43),
            humStatus: _getCellValue(row, 44),
            levelOfEducation: _getCellValue(row, 45),
            schoolName: _getCellValue(row, 46),
            locationOfSchool: _getCellValue(row, 47),
            isEntrepreneur: _getCellValue(row, 48),
            isRetired: _getCellValue(row, 49),
            dateOfRetirement: _parseDate(_getCellValue(row, 50)),
            hasDisability: _getCellValue(row, 51),
            disabilityNature: _getCellValue(row, 52),
            assistiveDevice: _getCellValue(row, 53),
            royal: _getCellValue(row, 54),
            royalStatus: _getCellValue(row, 55),
            traditionalArea: _getCellValue(row, 56),
            yearAppointed: _getCellValue(row, 57),
            parentGuardianName: _getCellValue(row, 58),
            parentGuardianContact: _getCellValue(row, 59),
            dedicated: _getCellValue(row, 60),
            dedicationDate: _parseDate(_getCellValue(row, 61)),
            officiatingMinisterDedication: _getCellValue(row, 62),
            churchDedication: _getCellValue(row, 63),
          );
          
          members.add(member);
          rowCount++;
        } catch (e) {
          errorCount++;
          print('Error parsing row ${rowCount + 1}: $e');
        }
      }

      if (members.isEmpty) {
        throw Exception('No valid member data found in the Excel file');
      }

      setState(() {
        _status = 'Saving to database...';
      });

      final db = DatabaseHelper();
      
      // Append data (don't clear existing)
      for (var member in members) {
        await db.insertMember(member);
      }

      setState(() {
        _isImporting = false;
        _status = 'Successfully imported $rowCount members!${errorCount > 0 ? ' ($errorCount errors)' : ''}';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Imported $rowCount members successfully!'),
            backgroundColor: Colors.green,
          ),
        );

        // Wait 2 seconds then go back
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          Navigator.pop(context);
        }
      }

    } catch (e) {
      print('Import error details: $e');
      setState(() {
        _isImporting = false;
        _status = 'Error: ${e.toString()}';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Import failed: ${e.toString()}'), 
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getCellValue(List<Data?> row, int index) {
    if (index >= row.length) return '';
    final cell = row[index];
    if (cell == null || cell.value == null) return '';
    return cell.value.toString().trim();
  }

  DateTime? _parseDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      // Try parsing standard ISO format
      return DateTime.parse(dateStr);
    } catch (e) {
      // Try parsing Excel serial number
      try {
        if (double.tryParse(dateStr) != null) {
          double excelDate = double.parse(dateStr);
          // Excel dates start from 1900-01-01
          DateTime baseDate = DateTime(1900, 1, 1);
          return baseDate.add(Duration(days: excelDate.toInt() - 2));
        }
      } catch (e2) {
        // Try parsing common date formats
        try {
          List<String> formats = [
            'dd/MM/yyyy',
            'MM/dd/yyyy',
            'yyyy-MM-dd',
            'dd-MM-yyyy',
            'yyyy/MM/dd',
            'dd.MM.yyyy',
          ];
          for (var format in formats) {
            try {
              return DateFormat(format).parse(dateStr);
            } catch (_) {}
          }
        } catch (e3) {}
      }
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import Members from Excel'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.upload_file, size: 80, color: Colors.blue),
              const SizedBox(height: 24),
              const Text(
                'Import Church Member Data',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                'Select an Excel file (.xlsx or .xls) with member data\n'
                'The file should have headers matching the member fields',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 32),
              if (_isImporting)
                Column(
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(_status),
                  ],
                )
              else
                Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _importExcel,
                      icon: const Icon(Icons.cloud_upload),
                      label: const Text('Select Excel File'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        textStyle: const TextStyle(fontSize: 18),
                      ),
                    ),
                    if (_status.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(_status, style: const TextStyle(color: Colors.green)),
                    ],
                  ],
                ),
              const SizedBox(height: 24),
              Card(
                color: Colors.blue[50],
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('📋 Instructions:', style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      Text('1. Prepare Excel file with all member fields as headers'),
                      Text('2. Each row represents one member'),
                      Text('3. First row should contain column headers'),
                      Text('4. Required fields: Title, First Name, Last Name, Gender'),
                      Text('5. Date formats: YYYY-MM-DD, DD/MM/YYYY, or Excel serial number'),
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
}