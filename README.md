# Church Member Manager

A comprehensive Flutter application for church leaders to manage member data, track attendance, and organize pastoral calling schedules.

## Features
- 📥 **Import Member Data** from Excel files (supports complex church-specific fields)
- 👥 **Member Management** with search, filter, and detail views
- 👔 **Leader Management** - Add leaders manually or promote from members
- 📞 **Call Schedule Generation** - Auto-assign members to leaders with configurable limits
- ✅ **Attendance Check** - Import a list of names and compare against database to track presence
- 📊 **Reports** - Export attendance results and member data

## Tech Stack
- **Frontend:** Flutter (Dart)
- **Database:** SQLite (local)
- **File Processing:** Excel, CSV
- **State Management:** setState (simple)

## Installation
1. Ensure Flutter SDK is installed (^3.7.0)
2. Clone the repository
3. Run `flutter pub get`
4. Run `flutter run`

## Usage
1. Import members via Excel (first import creates database)
2. Add leaders from member list or manually
3. Generate call schedule (distribute members to leaders)
4. Check attendance by importing name list

## License
MIT License

## Contributing