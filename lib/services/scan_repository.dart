import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/scan.dart';

class ScanRepository {
  ScanRepository(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  CollectionReference<Map<String, dynamic>> get _scans =>
      _db.collection('users').doc(_uid).collection('scans');

  /// Not awaited by callers: offline writes only complete after syncing.
  Future<void> save(Scan scan) => _scans.add({
        ...scan.toJson(),
        'createdAt': FieldValue.serverTimestamp(),
      });

  Stream<List<Scan>> watch() => _scans
      .orderBy('createdAt', descending: true)
      .limit(50)
      .snapshots()
      .map((s) => s.docs.map((d) {
            final data = d.data();
            final time = data['createdAt'] as Timestamp?;
            return Scan.fromJson(data, createdAt: time?.toDate());
          }).toList());
}
