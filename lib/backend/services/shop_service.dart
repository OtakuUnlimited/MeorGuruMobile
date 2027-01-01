import 'api_client.dart';
import 'auth_service.dart';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';
class ShopService {
  final ApiClient _client = ApiClient();

  /// Categories
  Future<List<Map<String, dynamic>>> getCategories({
    String search = '',
  }) async {
    final response = await _client.get(
      'get-categories?search=$search',
    );
    return List<Map<String, dynamic>>.from(
      response['data'],
    );
  }

  Future<Uint8List> downloadOrderReceipt(
  int orderId,
) async {
  await _ensureLoggedIn();

  return _client.downloadBytes(
    getOrderReceiptEndpoint(orderId),
    requireAuth: true,
  );
}

  /// Products
  Future<List<Map<String, dynamic>>> getProducts({
  String search = '',
  String? category,
  int page = 1,
}) async {
  final parameters = <String, String>{
    'page': page.toString(),
    'search': search,
  };

  if (category != null && category.isNotEmpty) {
    parameters['category'] = category;
  }

  final url = Uri(
    path: 'get-items',
    queryParameters: parameters,
  ).toString();

  final response = await _client.get(url);

  dynamic rawProducts;

  if (response is List) {
    rawProducts = response;
  } else if (response is Map) {
    rawProducts =
        response['data'] ??
        response['items'] ??
        response['products'];

    // Handles a nested paginator response.
    if (rawProducts is Map) {
      rawProducts = rawProducts['data'];
    }
  }

  if (rawProducts is! List) {
    debugPrint(
      'PRODUCT ERROR: No product list found in response',
    );

    return [];
  }

  return rawProducts
      .map<Map<String, dynamic>>(
        (item) => Map<String, dynamic>.from(
          item as Map,
        ),
      )
      .toList();
}
  /// Popular Products
  Future<List<Map<String, dynamic>>> getPopularProducts({
    int page = 1,
  }) async {
    final response = await _client.get(
      'get-popular-items?page=$page',
    );

    return List<Map<String, dynamic>>.from(
      response['data'],
    );
  }

  /// Featured Products
  Future<List<Map<String, dynamic>>> getFeaturedProducts({
    int page = 1,
  }) async {
    final response = await _client.get(
      'get-featured-items?page=$page',
    );

    return List<Map<String, dynamic>>.from(
      response['data'],
    );
  }

  /// Product Detail
  Future<Map<String, dynamic>> getProductDetail(
    String slug,
  ) async {
    final response = await _client.get(
      'get-product-detail/$slug',
    );
    

    return Map<String, dynamic>.from(
      response['data'],
    );
  }


  //cart service

  // ============================================================
// CART AUTHENTICATION
// ============================================================

Future<void> _ensureLoggedIn() async {
  final token = await AuthService.getToken();

  if (token == null || token.trim().isEmpty) {
    throw Exception(
      'Please log in to use the cart.',
    );
  }
}

// ============================================================
// GET CART
// ============================================================

Future<dynamic> getCart({
  String? couponCode,
}) async {
  await _ensureLoggedIn();

  String url = 'checkout';

  if (couponCode != null &&
      couponCode.trim().isNotEmpty) {
    final encodedCoupon = Uri.encodeQueryComponent(
      couponCode.trim(),
    );

    url += '?coupon_code=$encodedCoupon';
  }

  return _client.get(
    url,
    requireAuth: true,
  );
}

// ============================================================
// ADD TO CART
// ============================================================

Future<dynamic> addToCart({
  required int itemId,
  int quantity = 1,
}) async {
  await _ensureLoggedIn();

  return _client.post(
    'add-to-cart',
    {
      'item_id': itemId,
      'quantity': quantity,
    },
    requireAuth: true,
  );
}

// ============================================================
// UPDATE CART ITEM
// ============================================================

Future<dynamic> updateCartItem({
  required int itemId,
  required int quantity,
}) async {
  await _ensureLoggedIn();

  return _client.put(
    'update-cart-item',
    {
      'item_id': itemId,
      'quantity': quantity,
    },
    requireAuth: true,
  );
}

// ============================================================
// REMOVE CART ITEM
// ============================================================

Future<dynamic> removeCartItem(
  int itemId,
) async {
  await _ensureLoggedIn();

  return _client.delete(
    'delete-cart-item',
    {
      'item_id': itemId,
    },
    requireAuth: true,
  );
}

// ============================================================
// CLEAR CART
// ============================================================

Future<dynamic> clearCart() async {
  await _ensureLoggedIn();

  return _client.delete(
    'clear-cart',
    {},
    requireAuth: true,
  );
}


Future<Map<String, dynamic>> createCheckout({
  required String receiverName,
  required String receiverEmail,
  required String receiverPhone,
  required String address,
  required String country,
  String? state,
  required String suburb,
  required String postCode,
  String? couponCode,
}) async {
  final body = <String, dynamic>{
    'receiver_name': receiverName.trim(),
    'receiver_email': receiverEmail.trim(),
    'receiver_phone': receiverPhone.trim(),
    'address': address.trim(),
    'country': country.trim(),
    'state': state?.trim(),
    'suburb': suburb.trim(),
    'post_code': postCode.trim(),
  };

  if (couponCode != null &&
      couponCode.trim().isNotEmpty) {
    body['coupon_code'] = couponCode.trim();
  }

  final response = await _client.post(
    'ecommerce/checkout',
    body,
    requireAuth: true,
  );

  if (response is! Map) {
    throw Exception(
      'Invalid checkout response.',
    );
  }

  return Map<String, dynamic>.from(
    response,
  );
}

// ============================================================
// USER ORDERS
// ============================================================

Future<Map<String, dynamic>> getUserOrders({
  String? status,
}) async {
  await _ensureLoggedIn();

  final parameters = <String, String>{};

  if (status != null &&
      status.trim().isNotEmpty &&
      status.toLowerCase() != 'all') {
    parameters['status'] = status.trim();
  }

  

  final endpoint = Uri(
    path: 'user/orders',
    queryParameters:
        parameters.isEmpty ? null : parameters,
  ).toString();

  final response = await _client.get(
    endpoint,
    requireAuth: true,
  );


  if (response is! Map) {
    throw Exception(
      'Invalid orders response.',
    );
  }

  return Map<String, dynamic>.from(
    response,
  );
}

// ============================================================
// SINGLE USER ORDER
// ============================================================

Future<Map<String, dynamic>> getUserOrder(
  int orderId,
) async {
  await _ensureLoggedIn();

  final response = await _client.get(
    'user/orders/$orderId',
    requireAuth: true,
  );


  if (response is! Map) {
    throw Exception(
      'Invalid order details response.',
    );
  }

  return Map<String, dynamic>.from(
    response,
  );
}

// ============================================================
// ORDER RECEIPT ENDPOINT
// ============================================================

String getOrderReceiptEndpoint(
  int orderId,
) {
  return 'user/orders/$orderId/receipt';
}




}