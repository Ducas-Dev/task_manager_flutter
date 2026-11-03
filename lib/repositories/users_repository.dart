import 'package:task_manager/services/api_service.dart';
import 'package:task_manager/models/users.dart';

class UserRepository {
  final ApiService _apiService;

  UserRepository({
    ApiService? apiService,
  }) : _apiService = apiService ?? ApiService();

  // INSCRIPTION VIA API NESTJS
  Future<int> insert(User user) async {
    try {
      final response = await _apiService.registerUser(
        nom: user.nom,
        prenom: user.prenom,
        email: user.email,
        password: user.password,
        username: user.username,
      );

      if (response is! Map) {
        throw Exception(
          'Réponse invalide du serveur lors de l’inscription.',
        );
      }

      final data = Map<String, dynamic>.from(response);

      if (data['id'] == null) {
        throw Exception(
          'L’identifiant de l’utilisateur est absent de la réponse API.',
        );
      }

      return int.parse(data['id'].toString());

    } catch (e) {
      final message = e.toString();

      if (message.contains('already exists')) {
        throw Exception(
          'Ce nom d’utilisateur existe déjà. Veuillez en choisir un autre.',
        );
      }

      if (message.contains('400')) {
        throw Exception(
          'Informations invalides ou utilisateur déjà existant.',
        );
      }

      rethrow;
    }
  }

  // CONNEXION VIA API NESTJS
  Future<Map<String, dynamic>> login({
  required String username,
  required String password,
}) async {
  try {
    final response = await _apiService.loginUser(
      username: username,
      password: password,
    );

    print('RESPONSE LOGIN : $response');

    if (response is! Map) {
      throw Exception('Réponse invalide du serveur.');
    }

    final result = Map<String, dynamic>.from(response);

    print('ACCESS TOKEN : ${result['access_token']}');
    print('REFRESH TOKEN : ${result['refresh_token']}');

    return result;

  } catch (e) {
    print('ERREUR AUTH : $e');

    final message = e.toString();

    if (message.contains('401')) {
      throw Exception(
        'Nom d’utilisateur ou mot de passe incorrect.',
      );
    }

    rethrow;
  }
}

}
