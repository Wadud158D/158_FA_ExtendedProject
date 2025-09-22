import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService{
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<AuthResponse>SignInWithEmailPassword(
      String email,
      String password,
      ) async{
    return await _supabase.auth.signInWithPassword(
        email: email,
        password: password
    );

  }

  Future<AuthResponse>SignupWithEmailPassword(
      String email,
      String password,
      )async{
    return await _supabase.auth.signUp(
        email: email,
        password: password
    );
  }

  Future<void>Signout()async{
    return await _supabase.auth.signOut();
  }
  String? getcurrentuseremail(){
    final session = _supabase.auth.currentSession;
    final user = session?.user;
    return user?.email;
  }
}