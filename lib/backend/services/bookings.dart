import 'package:flutter/foundation.dart';

import 'api_client.dart';
import 'auth_service.dart';

final ApiClient _client = ApiClient();

Future<bool> _hasAuthenticationToken() async {
  final token = await AuthService.getToken();

  return token != null &&
      token.trim().isNotEmpty;
}


Future<int?> _getAuthenticatedUserId() async {
  final hasToken =
      await _hasAuthenticationToken();

  if (!hasToken) {
    return null;
  }

  try {
    final dynamic response =
        await AuthService().getProfile();

    debugPrint(
      'BOOKING USER PROFILE RESPONSE: $response',
    );

    dynamic userData = response;

    if (response is Map) {
      userData =
          response['data'] ??
          response['user'] ??
          response;
    }

    // Handles responses such as:
    // data: [{id: 123, ...}]
    if (userData is List &&
        userData.isNotEmpty) {
      userData = userData.first;
    }

    if (userData is Map) {
      return int.tryParse(
        userData['id']?.toString() ?? '',
      );
    }
  } catch (error, stackTrace) {
    debugPrint(
      'BOOKING USER ID ERROR: $error',
    );

    debugPrintStack(
      stackTrace: stackTrace,
    );
  }

  return null;
}

// ============================================================
// ONLINE PUJA BOOKING
// ============================================================

Future<dynamic> createPujaBooking({
  required int pujaId,
  required String bookingFor,
  required String date,
  required String time,
  required String timezone,
  required String firstName,
  required String lastName,
  required String email,
  required String country,
  required String amount,
  required String phone,
required String countryCode,
  String? caste,
  String? gotra,
  String? address,
  String? city,
  String? state,
  String? suburb,
  String? postalCode,
  String? note,
  
}) async {
  final useAuthentication =
    await _hasAuthenticationToken();

  final userId = useAuthentication
    ? await _getAuthenticatedUserId()
    : null;

  final request = <String, dynamic>{
    'puja_id': pujaId,
    'puja_booking_for': bookingFor,
    'date': date,
    'time': time,
    'timezone': timezone,
    'first_name': firstName.trim(),
    'last_name': lastName.trim(),
    'email': email.trim(),
    'country': country,
    'amount': amount,
    'caste': caste,
    'gotra': gotra,
    'address': address,
    'city': city,
    'state': state,
    'suburb': suburb,
    'postal_code': postalCode,
    'note': note,
    'phone': phone.trim(),
    'country_code': countryCode.trim(),
  };

  if (userId != null) {
  request['user_id'] = userId;
}

  debugPrint(
    'PUJA BOOKING REQUEST: $request',
  );

  final response = await _client.post(
    'puja/booking',
    request,
    requireAuth: useAuthentication,
  );

  debugPrint(
    'PUJA BOOKING RESPONSE: $response',
  );

  return response;
}

// ============================================================
// ASTROLOGY BOOKING
// ============================================================

Future<dynamic> createAstrologyBooking({
  required int astrologyId,
  required String orderFor,
  required List<Map<String, dynamic>> individuals,
  required String customerName,
  required String customerEmail,
  required String customerPhone,
  String? customerCountryCode,
  required String deliveryCountry,
  String? deliveryState,
  String? deliverySuburb,
  required String deliveryAddress,
  required String postCode,
  required String fatherGotra,
  required String fatherBirthName,
  required String motherBirthName,
  required bool terms,
  String? amount,
  String? note,
  String? payBy,
  required String fullName,
  required String placeOfBirth,
  required String dob,
  required String gender,
  required String birthName,
}) async {
  final useAuthentication =
    await _hasAuthenticationToken();

final userId = useAuthentication
    ? await _getAuthenticatedUserId()
    : null;

  final request = <String, dynamic>{
    'astrology_id': astrologyId,
    'order_for': orderFor,
    'individuals': individuals,
    'customer_name': customerName.trim(),
    'customer_email': customerEmail.trim(),
    'customer_phone': customerPhone.trim(),
    'customer_country_code':
        customerCountryCode,
    'delivery_country': deliveryCountry,
    'delivery_state': deliveryState,
    'delivery_suburb': deliverySuburb,
    'delivery_address':
        deliveryAddress.trim(),
    'postal_code': postCode.trim(),
    'amount': amount,
    'note': note,
    'father_gotra': fatherGotra.trim(),
    'father_birth_name':
        fatherBirthName.trim(),
    'mother_birth_name':
        motherBirthName.trim(),
    'pay_by': payBy,
    'terms': terms ? '1' : null,
    'full_name': fullName.trim(),
    'place_of_birth': placeOfBirth.trim(),
    'dob': dob.trim(),
    'gender': gender.trim(),
    'birth_name': birthName.trim(),
  };

  if (userId != null) {
  request['user_id'] = userId;
}

  debugPrint(
    'ASTROLOGY BOOKING REQUEST: $request',
  );

  final response = await _client.post(
    'astrology/booking',
    request,
    requireAuth: useAuthentication,
  );

  debugPrint(
    'ASTROLOGY BOOKING RESPONSE: $response',
  );

  return response;
}

// ============================================================
// EVENT BOOKING
// ============================================================

Future<dynamic> storeEventBooking({
  required int eventId,
  required String eventName,
  required String eventDate,
  required String eventStartTime,
  required String eventEndTime,
  required String customerName,
  required String customerEmail,
  required String customerPhone,
  required String eventCountry,
  required double amount,
  required String eventCity,
  required int numberOfGuests,
  String? note,
}) async {
  final useAuthentication =
    await _hasAuthenticationToken();

final userId = useAuthentication
    ? await _getAuthenticatedUserId()
    : null;

  final request = <String, dynamic>{
    'event_id': eventId,
    'event_name': eventName,
    'event_date': eventDate,
    'event_start_time': eventStartTime,
    'event_end_time': eventEndTime,
    'customer_name': customerName.trim(),
    'customer_email': customerEmail.trim(),
    'customer_phone': customerPhone.trim(),
    'event_country': eventCountry,
    'event_city': eventCity.trim(),
    'no_of_guest': numberOfGuests,
    'amount': amount,
    'note': note?.trim(),
  };
  if (userId != null) {
  request['user_id'] = userId;
}

  debugPrint(
    'EVENT BOOKING REQUEST: $request',
  );

  final response = await _client.post(
    'event/booking',
    request,
    requireAuth: useAuthentication,
  );

  debugPrint(
    'EVENT BOOKING RESPONSE: $response',
  );

  return response;
}