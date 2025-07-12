import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  static String get supabaseUrl => 
      dotenv.env['SUPABASE_URL'] ?? 'https://placeholder.supabase.co';
  
  static String get supabaseAnonKey => 
      dotenv.env['SUPABASE_ANON_KEY'] ?? 'placeholder-key';
  
  static String get razorpayKeyId => 
      dotenv.env['RAZORPAY_KEY_ID'] ?? 'rzp_test_placeholder';
  
  static bool get isDevelopment => 
      dotenv.env['ENVIRONMENT'] == 'development';
  
  // App Constants
  static const String appName = 'Matrimonial App';
  static const String appVersion = '1.0.0';
  static const int profileImageMaxSize = 5 * 1024 * 1024; // 5MB
  static const List<String> supportedImageFormats = ['jpg', 'jpeg', 'png', 'gif'];
  
  // API Endpoints
  static const String baseApiUrl = '/api';
  static const String registerEndpoint = '$baseApiUrl/register';
  static const String razorpayKeyEndpoint = '$baseApiUrl/razorpay-key';
  
  // Supabase Storage
  static const String profilePhotoBucket = 'profiles';
  static const String profilePhotoPath = 'profile-photos';
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 50;
  
  // Cache Duration
  static const Duration cacheExpiry = Duration(minutes: 30);
  
  // Validation
  static const int minPasswordLength = 6;
  static const int minAge = 18;
  static const int maxAge = 100;
  static const int maxNameLength = 100;
  static const int maxBioLength = 1000;
  
  // Premium Features
  static const Map<String, dynamic> premiumPlans = {
    'basic': {
      'name': 'Basic Plan',
      'price': 499,
      'duration': '1 Month',
      'features': [
        'View 10 contact details',
        'Basic search filters',
        'Profile visibility boost',
        'Email support'
      ],
    },
    'premium': {
      'name': 'Premium Plan',
      'price': 999,
      'duration': '1 Month',
      'popular': true,
      'features': [
        'Unlimited contact details',
        'Advanced search filters',
        'See who viewed your profile',
        'Priority customer support',
        'Profile verification badge',
        'Featured profile listing'
      ],
    },
    'gold': {
      'name': 'Gold Plan',
      'price': 2499,
      'duration': '3 Months',
      'features': [
        'All Premium features',
        'Personal matchmaker assistance',
        'Video call feature',
        'Background verification',
        'Exclusive member events',
        'Relationship counseling session'
      ],
    },
  };
}
