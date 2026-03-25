import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/Hebergements.dart';
import '../models/lieu.dart';
import '../models/Restaurants.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Modifié en Stream pour la mise à jour en temps réel
  Stream<List<Hebergement>> getHebergements() {
    return _db.collection('hebergements').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Hebergement.fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  Stream<List<Lieu>> getLieux() {
    return _db.collection('lieux').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Lieu.fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  Stream<List<Restaurant>> getRestaurants() {
    return _db.collection('restaurants').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        // doc.data() est un MAP<String, dynamic>
        return Restaurant.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }
}