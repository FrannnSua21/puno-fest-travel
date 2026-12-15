import 'corridor.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../models/festival.dart';
import '../models/local_business.dart';
import '../models/tourist_place.dart';

class FirestoreRepository {
  FirestoreRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _events =>
      _firestore.collection('events');

  CollectionReference<Map<String, dynamic>> get _businesses =>
      _firestore.collection('businesses');

  CollectionReference<Map<String, dynamic>> get _places =>
      _firestore.collection('places');

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('Inicia sesión para continuar.');
    return uid;
  }

  Stream<List<Festival>> watchPublishedEvents() => _events
      .where('status', isEqualTo: 'published')
      .orderBy('startsAt')
      .snapshots()
      .asyncMap(_mapEvents);

  Stream<List<Festival>> watchManageableEvents(AppUser user) {
    final query = user.role == AppRole.admin
        ? _events.orderBy('updatedAt', descending: true)
        : _events
              .where('organizerId', isEqualTo: user.uid)
              .orderBy('updatedAt', descending: true);
    return query.snapshots().asyncMap(_mapEvents);
  }

  Future<List<Festival>> _mapEvents(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final events = await Future.wait(
      snapshot.docs.map((document) async {
        final activities = await document.reference
            .collection('activities')
            .orderBy('order')
            .get();
        final routePoints = await document.reference
            .collection('routePoints')
            .orderBy('order')
            .get();
        return Festival.fromFirestore(
          document.id,
          document.data(),
          activities.docs
              .map((activity) => activity.data())
              .toList(growable: false),
          routePoints.docs.map((point) => point.data()).toList(growable: false),
        );
      }),
    );
    return events;
  }

  Future<Festival?> getEvent(String eventId) async {
    final event = await _events.doc(eventId).get();
    if (!event.exists) return null;
    final activities = await event.reference
        .collection('activities')
        .orderBy('order')
        .get();
    final routePoints = await event.reference
        .collection('routePoints')
        .orderBy('order')
        .get();
    return Festival.fromFirestore(
      event.id,
      event.data()!,
      activities.docs.map((item) => item.data()).toList(growable: false),
      routePoints.docs.map((item) => item.data()).toList(growable: false),
    );
  }

  Stream<List<LocalBusiness>> watchPublishedBusinesses({String? type}) {
    Query<Map<String, dynamic>> query = _businesses.where(
      'status',
      isEqualTo: 'published',
    );
    if (type != null) query = query.where('type', isEqualTo: type);
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => LocalBusiness.fromFirestore(doc.id, doc.data()))
          .toList(growable: false),
    );
  }

  Stream<List<TouristPlace>> watchPublishedPlaces() => _places
      .where('status', isEqualTo: 'published')
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs
                .map((doc) => TouristPlace.fromFirestore(doc.id, doc.data()))
                .toList()
              ..sort((a, b) => a.name.compareTo(b.name)),
      );

  Stream<List<Map<String, dynamic>>> watchManageablePlaces() => _places
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList(growable: false),
      );

  Future<String> createTouristPlace({
    required AppUser user,
    required String name,
    required String subtitle,
    required String description,
    required String distance,
    required double rating,
    required GeoPoint position,
    String? imageUrl,
  }) async {
    if (user.role != AppRole.admin) {
      throw StateError('Solo un administrador puede crear lugares turísticos.');
    }
    final document = await _places.add({
      'name': name.trim(),
      'subtitle': subtitle.trim(),
      'description': description.trim(),
      'distance': distance.trim(),
      'rating': rating,
      'location': position,
      if (imageUrl != null && imageUrl.trim().isNotEmpty)
        'imageUrl': imageUrl.trim(),
      'status': 'draft',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return document.id;
  }

  Future<void> reviewTouristPlace({
    required AppUser user,
    required String placeId,
    required String status,
  }) async {
    if (user.role != AppRole.admin) {
      throw StateError(
        'Solo un administrador puede revisar lugares turísticos.',
      );
    }
    if (!{'published', 'rejected'}.contains(status)) {
      throw ArgumentError.value(status, 'status', 'Invalid place status.');
    }
    await _places.doc(placeId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<LocalBusiness>> getBusinessesForEvent(Festival event) async {
    final snapshot = await _businesses
        .where('status', isEqualTo: 'published')
        .get();
    final path = event.path.isNotEmpty
        ? event.path
        : [if (event.locationPosition != null) event.locationPosition!];
    final nearby = <({LocalBusiness business, double distance})>[];
    for (final document in snapshot.docs) {
      final data = document.data();
      final position = data['location'];
      final distance = position is GeoPoint
          ? distanceToRoute(position, path) / 1000
          : double.infinity;
      if (event.businessIds.contains(document.id) || distance <= .5) {
        nearby.add((
          business: LocalBusiness.fromFirestore(
            document.id,
            data,
            distanceFromEvent: distance.isFinite
                ? '${distance.toStringAsFixed(1)} km del recorrido'
                : 'Asociado al evento',
          ),
          distance: distance,
        ));
      }
    }
    nearby.sort((a, b) => a.distance.compareTo(b.distance));
    return nearby.map((item) => item.business).toList(growable: false);
  }

  Stream<Set<String>> watchFavorites() => _firestore
      .collection('users')
      .doc(_uid)
      .collection('favorites')
      .snapshots()
      .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());

  Future<void> toggleFavorite(String eventId, {required bool save}) async {
    final reference = _firestore
        .collection('users')
        .doc(_uid)
        .collection('favorites')
        .doc(eventId);
    if (save) {
      await reference.set({
        'eventId': eventId,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await reference.delete();
    }
  }

  Future<void> requestRole({
    required AppRole role,
    required String organizationName,
    required String notes,
  }) async {
    if (role != AppRole.organizer && role != AppRole.business) {
      throw ArgumentError.value(role, 'role', 'Unsupported requested role.');
    }
    await _firestore.collection('roleRequests').doc(_uid).set({
      'requestedRole': role.name,
      'status': 'pending',
      'organizationName': organizationName.trim(),
      'notes': notes.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<Map<String, dynamic>?> watchRoleRequest() => _firestore
      .collection('roleRequests')
      .doc(_uid)
      .snapshots()
      .map((snapshot) => snapshot.data());

  Stream<List<Map<String, dynamic>>> watchRoleRequests() => _firestore
      .collection('roleRequests')
      .where('status', isEqualTo: 'pending')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList(growable: false),
      );

  Future<void> reviewRoleRequest({
    required String uid,
    required String role,
    required bool approve,
  }) async {
    final batch = _firestore.batch();
    final request = _firestore.collection('roleRequests').doc(uid);
    if (approve) {
      batch.update(_firestore.collection('users').doc(uid), {
        'role': role,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    batch.update(request, {
      'status': approve ? 'approved' : 'rejected',
      'reviewedAt': FieldValue.serverTimestamp(),
      'reviewedBy': _uid,
    });
    await batch.commit();
  }

  Future<String> createEvent({
    required AppUser user,
    required String name,
    required String description,
    required String category,
    required DateTime startsAt,
    required DateTime endsAt,
    required String locationName,
    required GeoPoint position,
    required List<EventActivityInput> activities,
    required List<EventRouteInput> routePoints,
    String? coverImageUrl,
  }) async {
    if (user.role != AppRole.organizer && user.role != AppRole.admin) {
      throw StateError('Solo un organizador puede crear eventos.');
    }
    final reference = _events.doc();
    final batch = _firestore.batch();
    batch.set(reference, {
      'name': name.trim(),
      'description': description.trim(),
      'category': category.trim(),
      'organizerId': user.uid,
      'status': 'draft',
      'startsAt': Timestamp.fromDate(startsAt),
      'endsAt': Timestamp.fromDate(endsAt),
      'location': {'name': locationName.trim(), 'position': position},
      if (coverImageUrl != null && coverImageUrl.trim().isNotEmpty)
        'coverImageUrl': coverImageUrl.trim(),
      'businessIds': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    for (var index = 0; index < activities.length; index++) {
      final item = activities[index];
      batch.set(reference.collection('activities').doc(), {
        'title': item.title.trim(),
        'locationName': item.locationName.trim(),
        'startsAt': Timestamp.fromDate(item.startsAt),
        'position': item.position,
        'order': index + 1,
      });
    }
    for (var index = 0; index < routePoints.length; index++) {
      final point = routePoints[index];
      batch.set(reference.collection('routePoints').doc(), {
        'name': point.name.trim(),
        'position': point.position,
        'instructions': point.instructions.trim(),
        'order': index + 1,
      });
    }
    await batch.commit();
    return reference.id;
  }

  Future<void> replaceRoute(
    String eventId,
    List<EventRouteInput> points,
  ) async {
    if (points.length < 2 || points.length > 400) {
      throw ArgumentError('Recorrido inválido');
    }
    final ref = _events.doc(eventId);
    final collection = ref.collection('routePoints');
    final previous = await collection
        .orderBy('order')
        .get(const GetOptions(source: Source.server));
    if (previous.docs.length > 490) {
      throw StateError('Recorrido demasiado extenso');
    }
    final batch = _firestore.batch();
    for (int i = 0; i < points.length; i++) {
      final point = points[i];
      batch.set(
        i < previous.docs.length
            ? previous.docs[i].reference
            : collection.doc(),
        {
          'order': i + 1,
          'name': point.name,
          'position': point.position,
          'instructions': point.instructions,
        },
      );
    }
    for (final extra in previous.docs.skip(points.length)) {
      batch.delete(extra.reference);
    }
    batch.update(ref, {
      'location.position': points.first.position,
      'status': 'draft',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Future<void> updateEventStatus(String eventId, String status) async {
    if (status != 'pending' && status != 'published' && status != 'rejected') {
      throw ArgumentError.value(status, 'status', 'Invalid event status.');
    }
    await _events.doc(eventId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Map<String, dynamic>>> watchBusinessApplications({
    required AppUser user,
  }) {
    final query = user.role == AppRole.admin
        ? _businesses.orderBy('updatedAt', descending: true)
        : _businesses.where('ownerId', isEqualTo: user.uid);
    return query.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList(growable: false),
    );
  }

  Future<String> createBusiness({
    required AppUser user,
    required String type,
    required String name,
    required String description,
    required String address,
    required GeoPoint position,
    required String phone,
    required String openingHours,
    required String priceDescription,
    required List<String> imageUrls,
  }) async {
    if (user.role != AppRole.business && user.role != AppRole.admin) {
      throw StateError('Solicita el rol de negocio antes de crear una ficha.');
    }
    final document = await _businesses.add({
      'ownerId': user.uid,
      'type': type,
      'name': name.trim(),
      'description': description.trim(),
      'address': address.trim(),
      'location': position,
      'phone': phone.trim(),
      'openingHours': openingHours.trim(),
      'priceDescription': priceDescription.trim(),
      'imageUrls': imageUrls,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return document.id;
  }

  Future<void> reviewBusiness(String businessId, String status) async {
    if (status != 'published' && status != 'rejected') {
      throw ArgumentError.value(status, 'status', 'Invalid business status.');
    }
    await _businesses.doc(businessId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}

class EventActivityInput {
  const EventActivityInput({
    required this.title,
    required this.locationName,
    required this.startsAt,
    required this.position,
  });

  final String title;
  final String locationName;
  final DateTime startsAt;
  final GeoPoint position;
}

class EventRouteInput {
  const EventRouteInput({
    required this.name,
    required this.position,
    this.instructions = '',
  });

  final String name;
  final GeoPoint position;
  final String instructions;
}
