import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/image_model.dart';

class ImageService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _collection = 'gallery_images';

  // ── Sample data ────────────────────────────────────────────────────────────

  static List<ImageModel> get sampleImages => [
        ImageModel(
          id: 'sample_1',
          title: 'Misty Mountains',
          description: 'Fog rolling over pine-covered peaks.',
          imagePath: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=1200',
          isLocal: false,
        ),
        ImageModel(
          id: 'sample_2',
          title: 'Ocean View',
          description: 'Golden sunset over the ocean.',
          imagePath: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1200',
          isLocal: false,
        ),
        ImageModel(
          id: 'sample_3',
          title: 'City Lights',
          description: 'Skyscrapers glowing at night.',
          imagePath: 'https://images.unsplash.com/photo-1499346030926-9a72daac6c63?w=1200',
          isLocal: false,
        ),
        ImageModel(
          id: 'sample_4',
          title: 'Forest Path',
          description: 'A winding path through autumn woods.',
          imagePath: 'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=1200',
          isLocal: false,
        ),
        ImageModel(
          id: 'sample_5',
          title: 'Desert Dunes',
          description: 'Ripples in golden sand.',
          imagePath: 'https://images.unsplash.com/photo-1509316785289-025f5b846b35?w=1200',
          isLocal: false,
        ),
        ImageModel(
          id: 'sample_6',
          title: 'Countryside',
          description: 'Rolling hills and a lonely barn.',
          imagePath: 'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=1200',
          isLocal: false,
        ),
        ImageModel(
          id: 'sample_7',
          title: 'Snow Ridge',
          description: 'Crisp winter morning above the clouds.',
          imagePath: 'https://images.unsplash.com/photo-1482192505345-5655af888cc4?w=1200',
          isLocal: false,
        ),
        ImageModel(
          id: 'sample_8',
          title: 'Tropical Cove',
          description: 'Turquoise water and white sand.',
          imagePath: 'https://images.unsplash.com/photo-1528150230181-99ab9e829f3b?w=1200',
          isLocal: false,
        ),
      ];

  // ── Stream ─────────────────────────────────────────────────────────────────

  /// Returns a real-time stream from Firestore.
  /// Falls back to sampleImages if Firestore is empty.
  /// On permission-denied or any error, emits sampleImages so UI never hangs.
  static Stream<List<ImageModel>> streamImages() async* {
    try {
      debugPrint('[ImageService] Starting Firestore stream...');
      await for (final snap in _db
          .collection(_collection)
          .orderBy('createdAt', descending: true)
          .snapshots()) {
        if (snap.docs.isEmpty) {
          debugPrint('[ImageService] Firestore empty — yielding sample images.');
          yield sampleImages;
        } else {
          debugPrint('[ImageService] Firestore returned ${snap.docs.length} docs.');
          yield snap.docs
              .map((doc) => ImageModel.fromJson({...doc.data(), 'id': doc.id}))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('[ImageService] streamImages error — yielding sample images: $e');
      yield sampleImages;
    }
  }

  // ── Add ────────────────────────────────────────────────────────────────────

  static Future<void> addImage(ImageModel image) async {
    debugPrint('[ImageService] Adding image: ${image.title}');
    final data = image.toJson();
    data.remove('id');
    data['imageBytes'] = null; // never store bytes in Firestore
    data.remove('imageBytes');
    await _db.collection(_collection).add(data);
    debugPrint('[ImageService] Image added successfully.');
  }

  // ── Update ─────────────────────────────────────────────────────────────────

  static Future<void> updateImage(ImageModel image) async {
    debugPrint('[ImageService] Updating image: ${image.id}');
    final data = image.toJson();
    data.remove('id');
    data.remove('imageBytes');
    await _db.collection(_collection).doc(image.id).update(data);
    debugPrint('[ImageService] Image updated successfully.');
  }

  // ── Delete ─────────────────────────────────────────────────────────────────

  static Future<void> deleteImage(String id) async {
    debugPrint('[ImageService] Deleting image: $id');
    await _db.collection(_collection).doc(id).delete();
    debugPrint('[ImageService] Image deleted successfully.');
  }

  // ── Cleanup ────────────────────────────────────────────────────────────────

  /// Deletes any Firestore documents that have an empty or missing imagePath.
  /// Call once after login to remove corrupted records like the 'Lion' entry.
  static Future<void> deleteCorruptedDocuments() async {
    try {
      final snap = await _db.collection(_collection).get();
      final batch = _db.batch();
      int count = 0;
      for (final doc in snap.docs) {
        final path = doc.data()['imagePath'] as String? ?? '';
        if (path.isEmpty) {
          batch.delete(doc.reference);
          count++;
          debugPrint('[ImageService] Marking corrupted doc for deletion: ${doc.id}');
        }
      }
      if (count > 0) {
        await batch.commit();
        debugPrint('[ImageService] Deleted $count corrupted document(s).');
      } else {
        debugPrint('[ImageService] No corrupted documents found.');
      }
    } catch (e) {
      debugPrint('[ImageService] deleteCorruptedDocuments error: $e');
    }
  }

  // ── Seed ───────────────────────────────────────────────────────────────────

  /// Seeds Firestore with sample images if the collection is empty.
  /// Must be called after the user is authenticated.
  static Future<void> seedSampleImagesIfEmpty() async {
    try {
      debugPrint('[ImageService] Checking if Firestore needs seeding...');
      final snap = await _db.collection(_collection).limit(1).get();
      if (snap.docs.isNotEmpty) {
        debugPrint('[ImageService] Firestore already has data. Skipping seed.');
        return;
      }
      debugPrint('[ImageService] Seeding Firestore with sample images...');
      final batch = _db.batch();
      for (final image in sampleImages) {
        final ref = _db.collection(_collection).doc();
        final data = image.toJson();
        data.remove('id');
        data.remove('imageBytes');
        batch.set(ref, data);
      }
      await batch.commit();
      debugPrint('[ImageService] Firestore seeded successfully.');
    } catch (e) {
      debugPrint('[ImageService] Seed failed: $e');
      rethrow;
    }
  }
}
