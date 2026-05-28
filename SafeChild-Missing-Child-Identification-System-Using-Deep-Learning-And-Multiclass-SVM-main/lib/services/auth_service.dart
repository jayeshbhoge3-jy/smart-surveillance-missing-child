import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';

class AuthService {
  late final Client client;
  late final Account account;

  AuthService() {
    client = Client()
        .setEndpoint('https://cloud.appwrite.io/v1')  // Update with your actual endpoint
        .setProject('67af79690014346058a3');   
    account = Account(client);
  }

  Future<Session> login({
    required String email,
    required String password,
  }) async {
    try {
      final session = await account.createEmailPasswordSession(
        email: email,
        password: password,
      );
      return session;
    } on AppwriteException catch (e) {
      throw Exception('Login failed: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error during login: $e');
    }
  }

  Future<void> logout() async {
    try {
      await account.deleteSession(sessionId: 'current');
    } on AppwriteException catch (e) {
      throw Exception('Logout failed: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error during logout: $e');
    }
  }

  Future<User> getCurrentUser() async {
    return await account.get();
  }

  Future<String?> getCurrentUserId() async {
    try {
      Account account = Account(client);
      final user = await account.get();
      return user.$id;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }
}
