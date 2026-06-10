import 'dart:convert'; // For JSON encoding/decoding
import 'package:http/http.dart' as http; // HTTP package for API calls
import '../models/picsum_image.dart';

// Service Class - Handles all API communication
// This separates business logic from UI (MVC Architecture)

class GalleryService {
  // API Base URL - The server endpoint we're connecting to
  static const String _baseUrl = 'https://picsum.photos/v2/list';

  /* 
   * WHAT IS AN API?
   * API (Application Programming Interface) is a set of rules that allows 
   * different software applications to communicate with each other.
   * 
   * In our case:
   * - Client: Flutter App (running on user's device)
   * - Server: Picsum Photos API (running on a remote server)
   * - Communication: HTTP requests/responses
   */

  /* 
   * WHAT IS SERVER CONNECTION?
   * Server connection is when your app communicates with a remote computer (server)
   * over the internet to:
   * - Fetch data (GET request)
   * - Send data (POST request)
   * - Update data (PUT request)
   * - Delete data (DELETE request)
   * 
   * Benefits:
   * - Data is stored centrally
   * - Multiple users can access same data
   * - App stays updated with latest information
   */

  /* 
   * HOW FLUTTER COMMUNICATES WITH SERVER?
   * 
   * Step 1: Flutter app sends HTTP request to server
   *         Example: GET https://picsum.photos/v2/list?page=1&limit=20
   * 
   * Step 2: Server processes the request
   * 
   * Step 3: Server sends back HTTP response with data (usually JSON format)
   *         Example: [{"id":"0","author":"John","download_url":"..."},...]
   * 
   * Step 4: Flutter app receives response and parses JSON
   * 
   * Step 5: Parsed data is displayed in UI
   */

  /* 
   * WHY HTTP PACKAGE IS USED?
   * 
   * The 'http' package provides easy-to-use functions for:
   * - Making HTTP requests (GET, POST, PUT, DELETE)
   * - Handling responses
   * - Managing headers and request bodies
   * - Error handling
   * 
   * Alternative packages: dio, chopper
   * But 'http' is officially maintained by Dart team and is simple to use
   */

  /// Fetches images from the Picsum API
  /// 
  /// Parameters:
  /// - page: Which page of results to fetch (pagination)
  /// - limit: How many images per page (max 20)
  /// 
  /// Returns: List of PicsumImage objects
  /// Throws: Exception if API call fails
  static Future<List<PicsumImage>> fetchImages({
    int page = 1,
    int limit = 20,
  }) async {
    try {
      // Step 1: Construct the complete API URL with query parameters
      final url = Uri.parse('$_baseUrl?page=$page&limit=$limit');

      print('📡 Making API call to: $url');

      // Step 2: Make HTTP GET request to the server
      // http.get() sends a request and waits for response (asynchronous)
      final response = await http.get(url);

      print('📥 Response Status Code: ${response.statusCode}');

      // Step 3: Check if request was successful
      // Status Code 200 means "OK" - request succeeded
      // Other codes: 404 (Not Found), 500 (Server Error), etc.
      if (response.statusCode == 200) {
        // Step 4: Decode JSON response body
        // response.body is a String, we convert it to List
        final List<dynamic> jsonData = json.decode(response.body);

        print('✅ Successfully fetched ${jsonData.length} images');

        // Step 5: Convert each JSON object to PicsumImage object
        // map() transforms each item in the list
        final List<PicsumImage> images = jsonData
            .map((json) => PicsumImage.fromJson(json))
            .toList();

        return images;
      } else {
        // API returned an error status code
        throw Exception(
          'Failed to load images. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      // Handle any errors (network issues, parsing errors, etc.)
      print('❌ Error fetching images: $e');
      throw Exception('Error fetching images: $e');
    }
  }

  /// Fetches a single image by ID
  /// Demonstrates how to fetch specific data from API
  static Future<PicsumImage> fetchImageById(String id) async {
    try {
      final url = Uri.parse('https://picsum.photos/id/$id/info');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return PicsumImage.fromJson(jsonData);
      } else {
        throw Exception('Failed to load image with id: $id');
      }
    } catch (e) {
      print('❌ Error fetching image: $e');
      throw Exception('Error fetching image: $e');
    }
  }
}
