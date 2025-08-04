import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../routes/app_routes.dart';

class AuthController extends GetxController {
  final ApiService _apiService = ApiService();
  final GetStorage _storage = GetStorage();

  final Rx<User?> _currentUser = Rx<User?>(null);
  final RxBool _isLoading = false.obs;
  final RxBool _isLoggedIn = false.obs;

  User? get currentUser => _currentUser.value;
  bool get isLoading => _isLoading.value;
  bool get isLoggedIn => _isLoggedIn.value;

  @override
  void onInit() {
    super.onInit();
    _checkLoginStatus();
  }

  void _checkLoginStatus() {
    final token = _storage.read('auth_token');
    final userData = _storage.read('user_data');
    
    if (token != null && userData != null) {
      _currentUser.value = User.fromJson(Map<String, dynamic>.from(userData));
      _isLoggedIn.value = true;
    }
  }

  Future<void> login(String studentNumber, String password) async {
    try {
      _isLoading.value = true;
      
      final response = await _apiService.login(
        studentNumber: studentNumber,
        password: password,
      );

      if (response['success'] == true) {
        final userData = response['data']['user'];
        final token = response['data']['token'];

        // Store token and user data
        await _storage.write('auth_token', token);
        await _storage.write('user_data', userData);

        // Update state
        _currentUser.value = User.fromJson(userData);
        _isLoggedIn.value = true;

        Get.snackbar(
          'Success',
          'Login successful!',
          snackPosition: SnackPosition.BOTTOM,
        );

        Get.offAllNamed(AppRoutes.home);
      } else {
        throw Exception(response['message'] ?? 'Login failed');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String studentNumber,
    required String major,
    required int classYear,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      _isLoading.value = true;

      final response = await _apiService.register(
        name: name,
        email: email,
        studentNumber: studentNumber,
        major: major,
        classYear: classYear,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      if (response['success'] == true) {
        final userData = response['data']['user'];
        final token = response['data']['token'];

        // Store token and user data
        await _storage.write('auth_token', token);
        await _storage.write('user_data', userData);

        // Update state
        _currentUser.value = User.fromJson(userData);
        _isLoggedIn.value = true;

        Get.snackbar(
          'Success',
          'Registration successful!',
          snackPosition: SnackPosition.BOTTOM,
        );

        Get.offAllNamed(AppRoutes.home);
      } else {
        throw Exception(response['message'] ?? 'Registration failed');
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.logout();
    } catch (e) {
      // Continue with logout even if API call fails
    } finally {
      _currentUser.value = null;
      _isLoggedIn.value = false;
      Get.offAllNamed(AppRoutes.login);
    }
  }

  // Form validation methods
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  String? validateStudentNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Student number is required';
    }
    return null;
  }

  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    return null;
  }

  String? validateMajor(String? value) {
    if (value == null || value.isEmpty) {
      return 'Major is required';
    }
    return null;
  }

  String? validateClassYear(String? value) {
    if (value == null || value.isEmpty) {
      return 'Class year is required';
    }
    final year = int.tryParse(value);
    if (year == null || year < 2020 || year > 2030) {
      return 'Please enter a valid class year';
    }
    return null;
  }

  String? validatePasswordConfirmation(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Password confirmation is required';
    }
    if (value != password) {
      return 'Passwords do not match';
    }
    return null;
  }
}