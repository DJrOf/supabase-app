import 'package:flutter/material.dart';
import 'package:flutter_supabase/core/profile_service.dart';
import 'package:flutter_supabase/models/user_profile.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileViewModel extends ChangeNotifier {
  final ProfileService _profileService = ProfileService();
  final SupabaseClient _client = Supabase.instance.client;

  UserProfile? profile;
  bool isLoading = false;

  Future<void> loadUserProfile() async {
    isLoading = true;
    notifyListeners();

    try {
      profile = await _profileService.fecthUserProfile();
    } catch (e) {
      print("errore caricamento profilo $e");
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> createUserProfile(
    String username,
    DateTime birthdate, {
    String? avatarUrl,
  }) async {
    final id = _client.auth.currentUser?.id;
    if (id == null) {
      throw Exception('utente non autenticato');
    }

    final newProfile = UserProfile(
      id: id,
      username: username,
      birthdate: birthdate,
      avatarUrl: avatarUrl,
    );

    try {
      await _profileService.createUserProfile(newProfile);
      profile = newProfile;
      notifyListeners();
    } catch (e) {
      print("errore nella creazione del profilo utente $e");
      rethrow;
    }
  }

  Future<void> updateUserProfile(UserProfile updatedProfile) async {
    try {
      await _profileService.updateUserProfile(updatedProfile);
      profile = updatedProfile;
      notifyListeners();
    } catch (e) {
      print("errore nell'aggiornamento del profilo utente $e");
      rethrow;
    }
  }
}
