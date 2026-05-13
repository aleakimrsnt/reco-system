import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class LocalizationService extends ChangeNotifier {
  static final LocalizationService _instance = LocalizationService._internal();
  factory LocalizationService() => _instance;
  LocalizationService._internal();

  static Map<String, String> _localizedStrings = {};
  static Map<String, String> _defaultStrings = {
    // on boarding
    "first_onboarding":
        "Turn trash into usable material again- just scan and see!",
    "second_onboarding":
        "Discover creative DIY upcycling processes for every part.",
    "third_onboarding":
        "Join the movement towards a sustainable, zero-waste future.",
    "get_started": "Get Started",
    "next": "Next",

    // login
    "please_enter_your_email": "Please enter your email.",
    "please_enter_your_password": "Please enter your password.",
    "unverified_email":
        "The email has not been verified yet. Please check your e-mail.",
    "invalid_credential":
        "The email and password entered are either incorrect or not registered. Please try again.",
    "invalid_email": "The email address is poorly formatted.",
    "login": "Login",
    "enter_email": "Enter Email",
    "enter_password": "Enter Password",
    "forgot_password": "Forgot Password?",
    "havent_registered_yet": "Haven\'t registered yet?",
    "sign_up": "Sign Up",
    "login_failed": "Login Failed",
    "try_again": "Try Again",

    // sign up
    "please_input_valid_first_name": "Please input valid first name",
    "first_name_cannot":
        "First name cannot contain special characters or numbers",
    "please_input_valid_last_name": "Please input valid last name",
    "last_name_cannot":
        "Last name cannot contain special characters or numbers",
    "username_is_already_taken": "Username is already taken",
    "register": "Register",
    "first_name": "First Name",
    "enter_your_first_name": "Enter your First Name",
    "last_name": "Last Name",
    "enter_your_last_name": "Enter your Last Name",
    "username": "Username",
    "enter_username": "Enter Username",
    "this_field_cannot_be_empty": "This field cannot be empty",
    "username_must": "Username must be between 3 and 20 characters",
    "email": "Email",
    "enter_your_email": "Enter your email",
    "please_enter_your_valid_email_address":
        "Please enter a valid email address",
    "password": "Password",
    "enter_your_password": "Enter your password",
    "please_enter_a_password": "Please enter a password",
    "has_twelve_chars": "Password must have at least 12 characters",
    "contains_uppercase": "Must contain at least one uppercase letter (A-Z)",
    "contains_lowercase": "Must contain at least one lowercase letter (a-z)",
    "contains_number_and_symbol":
        "Must contain a number (0-9) and symbol \n (!@#\$%^&*)",
    "confirm_password": "Confirm Password",
    "reenter_your_password": "Re-enter your password",
    "passwords_do_not_match": "Passwords do not match",
    "email_verification_sent": "Email Verification Sent!",
    "check_email": "Please check your email and verify your account.",
    "ok": "OK",
    "email_already_in_use": "The email is already registered.",
    "e_message": "An unknown error occurred. Please try again.",
    "email_is_already_registered": "The email is already registered.",
    "sign_up": "Sign Up",
    "already_a_member": "Already a member?",

    // forgot password
    "error": "Error",
    "success": "Success",
    "email_sent": "A password reset link has been sent to your email.",
    "user_not_found": "No account found for this email.",
    "error_message": "An unexpected error occurred. Please try again",
    "enter_email_to_reset": "Enter your email to reset password",
    "send_reset_link": "Send Reset Link",

    // home tab
    "hello": "Hello",
    "find_project_today": "Find a project to make today!",
    "past_completed_projects": "Past Completed Projects",
    "continue_projects": "Continue On-Going Projects",
    "no_ongoing_found": "No ongoing projects found.",

    // ecospace tab
    "search_by_product_name": "Search by Product Name",
    "products_on_eco": "Your Products on Ecospace",
    "add_more_products": "Add More Products",
    "products_for_sale": "Products for Sale",
    "view": "View More",

    // scanner - main page
    "scan_your_recyclable_material": "Scan your recyclable material!",
    "capture_photo": "Capture Photo",
    "upload_photo": "Upload Photo",
    "scanner": "Scanner",
    "material_finder": "Material Finder",
    "tap_your_recyclable_material": "Tap your recyclable material.",
    "no_recyclable_material":
        "No recyclable material is found. Please try again with another image.",
    "loading_model": "Loading model, please wait...",

    // material detected
    "material_detected": "Material Detected",
    "you_have": "You have",
    "error_loading_data": "Error loading data",
    "no_projects_available": "No projects available",

    // instance segmentaion
    "tap_a_part_to_upcycle": "Tap a part to upcycle.",
    "no_recyclable_segment":
        "No recyclable material was segmented. Please try again with another image",

    // completed projects
    "your_completed_projects": "Your Completed Projects",
    "sort_by": "Sort by",
    "date_and_time_completed": "Date and Time Completed",
    "popularity": "Popularity",
    "alphabetical": "Alphabetical",
    "no_completed_projects": "No completed projects found.",

    // on going projects
    "your_on_going_projects": "Your on-going projects",
    "progress": "Progress",

    // project details
    "project_details": "Project Details",
    "project_not_found": "Project not found",
    "project_recommendation_for": "PROJECT RECOMMENDATION FOR",
    "description": "Description",
    "materials": "Materials",
    "tips": "Tips",
    "make_this_project_again": "Make this project again",
    "continue_diy_project": "Continue DIY Project",
    "start_diy_project": "Start DIY Project",

    // project steps
    "save_progress": "Save Progress",
    "do_you_want_to_save":
        "Do you want to save your progress to continue later?",
    "cancel": "Cancel",
    "save": "Save",
    "project_completed": "Project Completed",
    "you_have_completed_the_project": "You have completed the project!",
    "step_completed": "Step Completed!",
    "done": "Done",
    "mark_as_done": "Mark as Done",

    // upcycling project space
    "sort_by_tags": "Sort by tags",
    "upcycling_project_space": "Upcycling Project Space",
    "be_creative_today": "Be creative today! We got a lot of crafts for you",
    "categories": "Categories",
    "popular_projects": "Popular Projects",
    "all_projects": "All Projects",
    "search_results": "Search Results",

    // add products
    "fill_all_fields": "Please fill all fields and select an image",
    "user_not_logged_in": "User not logged in.",
    "product_added": "The product was added successfully!",
    "view_product": "View Product",
    "error_adding_product": "Error adding product",
    "sell_your_product": "Sell your product",
    "turn_creations":
        "Turn your creations into cash!\nSell your handcrafted masterpieces here",
    "add_photos": "Add photos",
    "sell": "Sell",

    // edit product
    "error_loading_users": "Error loading users",
    "product_updated": "Product updated successfully",
    "update_your_product": "Update your product",
    "update_masterpiece": "Update your masterpiece details here",
    "for_sale": "For Sale",
    "sold": "Sold",
    "select_buyer": "Select buyer",
    "sold_to": "Sold to ",
    "select_sold_date": "Select the date when the item was sold",
    "select_date": "Select date",
    "update": "Update",
    "title": "Title",
    "price": "Price",
    "mark_as": "Mark as",
    "enter_quantity_sold": "Enter quantity sold",
    "product_marked_as_sold": "Product marked as sold!",

    // output for sake
    "outputs_for_sale": "Outputs for Sale",
    "sort_by_name": "Sort by Name",
    "price_low_to_high": "Price: Low to High",
    "price_high_to_low": "Price: High to Low",
    "sort_by_posted_date": "Sort by Posted Date",
    "posted_on": "Posted on ",

    // product details
    "product_details": "Product Details",
    "message_seller": "Message Seller",

    // user product details
    "want_to_delete_product": "Are you sure you want to delete this product?",
    "back": "Back",
    "product_deleted_successfully": "Product deleted successfully!",
    "failed_to_delete": "Failed to delete product. Please try again.",
    "yes": "Yes",
    "delete_post": "Delete Post",
    "update_post": "Update Post",
    "sold_on": "Sold on ",
    "share_your_product": "Share your Product",
    "made_with": "Made with ",

    // user products
    "your_products": "Your Products",
    "all": "All",

    // user sale products
    "your_on_sale_products": "Your On-Sale Products",
    "search_products": "Search Products",

    // user sold products
    "your_sold_products": "Your Sold Products",
    "sort_by_sold_date": "Sort by Sold Date",
    "sold_in": "Sold in ",

    // edit profile
    "edit_profile": "Edit Profile",
    "profile_details": "Profile Details",
    "please_enter_your_first_name": "Please enter your first name.",
    "please_enter_your_last_name": "Please enter your last name",
    "please_enter_your_username": "Please enter your username",
    "new_password": "New Password",
    "bio": "Bio",
    "say_something_about_yourself": "Say something about yourself",
    "account_details": "Account Details",
    "change_password": "Change Password",
    "please_enter_your_new_password": "Please enter your new password.",
    "at_least_12_characters": "At least 12 characters",
    "at_least_one_uppercase_letter": "At least one uppercase letter (A-Z)",
    "at_least_one_lowercase_letter": "At least one lowercase letter (a-z)",
    "contain_number_and_symbol": "Contain number (0-9) & \n symbol (!@#\$%^&*)",
    "confirm_new_password": "Confirm New Password",

    // Profile Screen
    "logout": "Logout",
    "are_you_sure_you_want_to_logout": "Are you sure you want to logout?",
    "add_product": "Add Product",
    "sold_products": "Sold Products",
    "selling": "Selling",

    // Summary Report
    "summary_report": "Summary Report",
    "total_revenue": "Total Revenue",
    "product_views": "Product Views",
    "product_views_chart": "Product Views Chart",
    "views_count": "Views Count",
    "sold_products_per_month": "Sold Products per Month",
    "products_sold": "Products Sold",
    "view_more": "View More",
  };

  // List of listeners to notify on language changes
  static final List<Function()> _listeners = [];

  // Current language
  static String _currentLanguage = 'english'; // Default to English

  // Add a listener
  static void addLi(Function() listener) {
    _listeners.add(listener);
  }

  // Remove a listener
  static void removeLi(Function() listener) {
    _listeners.remove(listener);
  }

  // Notify all listeners
  static void _notifyListeners() {
    for (var listener in _listeners) {
      listener();
    }
  }

  // Load the language (only for non-default languages)
  static Future<void> loadLanguage(String languageCode) async {
    // Only process if language actually changes
    if (_currentLanguage != languageCode) {
      _currentLanguage = languageCode; // Store the current language

      if (languageCode == 'english') {
        // Use default English strings
        _localizedStrings = _defaultStrings;
      } else {
        // Load other languages (e.g., Tagalog) from JSON
        String jsonString = await rootBundle
            .loadString('assets/translation/$languageCode.json');

        Map<String, dynamic> jsonMap = json.decode(jsonString);
        _localizedStrings =
            jsonMap.map((key, value) => MapEntry(key, value.toString()));
      }

      // Notify listeners about language change
      _notifyListeners();
    }
  }

  // Get the current language code
  static String getCurrentLanguage() {
    return _currentLanguage;
  }

  // Get the TTS language code based on current app language
  static String getTtsLanguageCode() {
    // Return the appropriate TTS language code based on app language
    return _currentLanguage == 'tagalog' ? 'fil-PH' : 'en-US';
  }

  // Fetch translation for a given key
  static String translate(String key) {
    return _localizedStrings[key] ?? _defaultStrings[key] ?? key;
  }
}
