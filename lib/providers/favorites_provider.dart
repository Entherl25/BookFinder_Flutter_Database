// Import necessary packages and files
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:bookfinder/models/book_work.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:bookfinder/core/errors.dart';

class FavoritesProvider with ChangeNotifier {
  final _firestore = FirebaseFirestore.instance;
  StreamSubscription<QuerySnapshot>? _favoritesSubscription;
  List<Book> _favorites = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<Book> get favorites => _favorites;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  FavoritesProvider() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        subscribeToFavorites(user.uid);
      } else {
        unsubscribeFromFavorites();
      }
    });
  }

  void subscribeToFavorites(String uid) {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    _favoritesSubscription?.cancel();

    try {
      final favoritesCollection =
      _firestore.collection('users').doc(uid).collection('favorites');

      _favoritesSubscription = favoritesCollection.snapshots().listen(
            (snapshot) {
          _favorites = snapshot.docs.map((doc) {
            final data = doc.data();
            return Book(
              title: data['title'] as String,
              workKey: doc.id,
              authors: List<String>.from(data['authors'] as List),
              coverUrl: data['coverUrl'] as String?,
              firstPublishYear: data['firstPublishYear'] as String?,
              addedAt: (data['addedAt'] as Timestamp?)?.toDate(),
            );
          }).toList();
          _isLoading = false;
          _errorMessage = '';
          notifyListeners();
        },
        onError: (error) {
          _isLoading = false;
          _errorMessage = 'Failed to load favorites: $error';
          _favorites = [];
          notifyListeners();
          throw Failure('Failed to load favorites.');
        },
      );
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to subscribe to favorites: $e';
      _favorites = [];
      notifyListeners();
      throw Failure('Failed to subscribe to favorites.');
    }
  }

  void unsubscribeFromFavorites() {
    _favoritesSubscription?.cancel();
    _favorites = [];
    notifyListeners();
  }

  Future<void> addFavorite(Book book) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final favoriteDoc =
    _firestore.collection('users').doc(uid).collection('favorites').doc(book.workKey);

    await favoriteDoc.set({
      'title': book.title,
      'authors': book.authors,
      'coverUrl': book.coverUrl,
      'firstPublishYear': book.firstPublishYear,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFavorite(String workKey) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    final favoriteDoc =
    _firestore.collection('users').doc(uid).collection('favorites').doc(workKey);

    await favoriteDoc.delete();
  }

  @override
  void dispose() {
    _favoritesSubscription?.cancel();
    super.dispose();
  }
}