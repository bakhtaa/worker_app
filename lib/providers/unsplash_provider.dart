import 'package:flutter/material.dart';
import '../models/unsplash_photo_model.dart';
import '../services/unsplash_service.dart';

class UnsplashProvider extends ChangeNotifier {
  final UnsplashService _service = UnsplashService();

  List<UnsplashPhoto> _photos     = [];
  bool                _isLoading  = false;
  String?             _errorMsg;
  String              _query      = '';
  int                 _page       = 1;
  bool                _hasMore    = true;

  List<UnsplashPhoto> get photos    => _photos;
  bool                get isLoading => _isLoading;
  String?             get errorMsg  => _errorMsg;
  bool                get hasMore   => _hasMore;

  Future<void> loadRandom() async {
    _isLoading = true;
    _errorMsg  = null;
    _query     = '';
    notifyListeners();

    try {
      _photos  = await _service.getRandomPhotos();
      _hasMore = false;
    } catch (e) {
      _errorMsg = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchPhotos(String query) async {
    if (query.trim().isEmpty) {
      await loadRandom();
      return;
    }

    _isLoading = true;
    _errorMsg  = null;
    _query     = query;
    _page      = 1;
    _photos    = [];
    notifyListeners();

    try {
      _photos  = await _service.searchPhotos(query, page: _page);
      _hasMore = _photos.length == 20;
    } catch (e) {
      _errorMsg = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_isLoading || !_hasMore || _query.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      _page++;
      final more = await _service.searchPhotos(_query, page: _page);
      _photos.addAll(more);
      _hasMore = more.length == 20;
    } catch (e) {
      _page--;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void reset() {
    _photos    = [];
    _isLoading = false;
    _errorMsg  = null;
    _query     = '';
    _page      = 1;
    _hasMore   = true;
    notifyListeners();
  }
}