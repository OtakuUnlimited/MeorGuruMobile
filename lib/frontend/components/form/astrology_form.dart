import 'package:flutter/material.dart';
import '../../../backend/services/api_client.dart';
import 'package:flutter_stripe/flutter_stripe.dart'
    as stripe;
import '../../../backend/services/bookings.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../searchable_country_dropdown.dart';
import '../searchable_state_dropdown.dart';
import '../gotra_dropdown.dart';
import '../models/personal_details.dart';
import 'package:flutter/services.dart';
class AstrologyForm extends StatefulWidget {
  final VoidCallback onPaymentSubmit;
  final Map<String, dynamic> astrologyData;
  final int? userId;
  const AstrologyForm({
  super.key,
  required this.onPaymentSubmit,
  required this.astrologyData,
  this.userId,
}); 

  

  @override
  State<AstrologyForm> createState() => _AstrologyFormState();
}

class _AstrologyFormState extends State<AstrologyForm> {


 final ApiClient _client = ApiClient();


bool _isSubmitting = false;
bool _agreedToTerms = false;

String _orderForCount = '1';

String? _selectedGotra;
String? _selectedCountry = 'Australia';
String? deliveryCountry = 'Australia';
String? deliveryState;

// This must contain the telephone dial code,
// not the selected delivery country.
String _customerCountryCode = '+61';

String? selectedHour;
String? selectedMinute;

List<PersonDetails> people = [
  PersonDetails(),
];

String? selectedGotra;

// ================= Personal Details =================

final TextEditingController fullNameController =
    TextEditingController();

final TextEditingController dobController =
    TextEditingController();

final TextEditingController birthPlaceController =
    TextEditingController();

final TextEditingController birthNameController =
    TextEditingController();

// ================= Family Details =================

final TextEditingController fatherBirthNameController =
    TextEditingController();

final TextEditingController motherBirthNameController =
    TextEditingController();

final TextEditingController notesController =
    TextEditingController();

// ================= Delivery Details =================

final TextEditingController suburbController =
    TextEditingController();

final TextEditingController postCodeController =
    TextEditingController();

final TextEditingController deliveryAddressController =
    TextEditingController();

// ================= Customer Details =================

final TextEditingController customerNameController =
    TextEditingController();

final TextEditingController customerEmailController =
    TextEditingController();

final TextEditingController customerPhoneController =
    TextEditingController();

  

Future<void> _configureStripe(
  String publishableKey,
) async {
  if (publishableKey.isEmpty) {
    return;
  }

  if (stripe.Stripe.publishableKey !=
      publishableKey) {
    stripe.Stripe.publishableKey =
        publishableKey;

    stripe.Stripe.urlScheme =
        'meroguru';

    await stripe.Stripe.instance
        .applySettings();
  }
}

void _showPaymentMessage(
  String message, {
  bool isError = false,
}) {
  if (!mounted) return;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
          ),
        ),
        backgroundColor:
            isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
}

  Future<void> submitBooking() async {
  if (_isSubmitting) return;


  if (!_agreedToTerms) {
    _showPaymentMessage(
      'Please accept the terms and conditions.',
      isError: true,
    );
    return;
  }

  if (deliveryCountry == null ||
      deliveryCountry!.trim().isEmpty) {
    _showPaymentMessage(
      'Please select a delivery country.',
      isError: true,
    );
    return;
  }

  setState(() {
    _isSubmitting = true;
  });

  try {
    final astrologyId = int.tryParse(
      widget.astrologyData['id']
              ?.toString() ??
          '',
    );

    if (astrologyId == null) {
      throw Exception(
        'Invalid astrology service ID.',
      );
    }

    final individuals =
        people.map<Map<String, dynamic>>(
      (person) {
        return {
          'full_name':
              person.fullNameController.text
                  .trim(),
          'gender': person.gender,
          'dob':
              person.dobController.text.trim(),
          'birth_hour': person.birthHour,
          'birth_minute':
              person.birthMinute,
          'birth_country':
              person.birthCountry,
          'birth_place':
              person.birthPlaceController
                  .text
                  .trim(),
          'birth_name':
              person.birthNameController
                  .text
                  .trim(),
        };
      },
    ).toList();

    if (people.isEmpty) {
  _showPaymentMessage(
    'Please add at least one individual.',
    isError: true,
  );
  return;
}

final primaryPerson = people.first;

    final response =
        await createAstrologyBooking(
      astrologyId: astrologyId,
      orderFor: _orderForCount,
      individuals: individuals,
       fullName: primaryPerson
      .fullNameController.text
      .trim(),

      placeOfBirth: primaryPerson
          .birthPlaceController.text
          .trim(),

      dob: primaryPerson
          .dobController.text
          .trim(),

      gender:
          primaryPerson.gender ?? '',

      birthName: primaryPerson
          .birthNameController.text
          .trim(),
      customerName:
          customerNameController.text.trim(),
      customerEmail:
          customerEmailController.text.trim(),
      customerPhone:
          customerPhoneController.text.trim(),
      customerCountryCode:
    _customerCountryCode,
      deliveryCountry:
          deliveryCountry!,
      deliveryState: deliveryState,
      deliverySuburb:
          suburbController.text.trim(),
      deliveryAddress:
          deliveryAddressController.text
              .trim(),
      postCode:
          postCodeController.text.trim(),
      fatherGotra:
          selectedGotra ?? '',
      fatherBirthName:
          fatherBirthNameController.text
              .trim(),
      motherBirthName:
          motherBirthNameController.text
              .trim(),
      note: notesController.text.trim(),
      amount:
          widget.astrologyData['price']
                  ?.toString() ??
              '0',
      payBy: 'stripe',
      terms: _agreedToTerms,
    );

    final bool success =
        response['success'] == true ||
        response['status'] == 200 ||
        response['status']?.toString() ==
            '200';

    if (!success) {
      throw Exception(
        response['message']?.toString() ??
            'Unable to create astrology booking.',
      );
    }

    final bookingId = int.tryParse(
      response['booking_id']
              ?.toString() ??
          '',
    );

    final clientSecret =
        response['client_secret']
                ?.toString() ??
            '';

    final publishableKey =
        response['publishable_key']
                ?.toString() ??
            '';

    if (bookingId == null) {
      throw Exception(
        'The server did not return a booking ID.',
      );
    }

    if (clientSecret.isEmpty) {
      throw Exception(
        'The server did not return a Stripe client secret.',
      );
    }

    await _configureStripe(
      publishableKey,
    );

    await stripe.Stripe.instance
        .initPaymentSheet(
      paymentSheetParameters:
          stripe.SetupPaymentSheetParameters(
        paymentIntentClientSecret:
            clientSecret,
        merchantDisplayName: 'Mero Guru',
        style: ThemeMode.system,
      ),
    );

    await stripe.Stripe.instance
        .presentPaymentSheet();

    if (!mounted) return;

    _showPaymentMessage(
      'Astrology payment submitted successfully.',
    );

    widget.onPaymentSubmit();

      Navigator.pop(context);
  } on stripe.StripeException catch (error) {
    if (!mounted) return;

    final message =
        error.error.code ==
                stripe.FailureCode.Canceled
            ? 'Payment was cancelled.'
            : error.error.localizedMessage ??
                'Stripe payment failed.';

    _showPaymentMessage(
      message,
      isError: true,
    );
  } catch (error, stackTrace) {
    debugPrint(
      'ASTROLOGY PAYMENT ERROR: $error',
    );

    debugPrintStack(
      stackTrace: stackTrace,
    );

    if (!mounted) return;

    _showPaymentMessage(
      error
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst(
            'HttpException: ',
            '',
          ),
      isError: true,
    );
  } finally {
    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });
    }
  }
}

@override
void dispose() {
  fullNameController.dispose();
  dobController.dispose();
  birthPlaceController.dispose();
  birthNameController.dispose();

  fatherBirthNameController.dispose();
  motherBirthNameController.dispose();
  notesController.dispose();

  suburbController.dispose();
  postCodeController.dispose();
  deliveryAddressController.dispose();

  customerNameController.dispose();
  customerEmailController.dispose();
  customerPhoneController.dispose();

  super.dispose();
}
@override
void initState() {
  super.initState();
}


    

  @override
  Widget build(BuildContext context) {
    final String price =
    widget.astrologyData['price']?.toString() ?? '0';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ================= ORDER DETAILS =================
          _buildSectionHeader('Order Details:'),
          _buildFieldLabel('Order or Service For:'),
          _buildDropdownField(
            value: _orderForCount,
            items: ['1', '2', '3', '4','5','6','7','8','9','10'],
            onChanged: (val) => setState(() => _orderForCount = val!),
          ),
          const SizedBox(height: 20),

          // ================= PERSONAL DETAILS =================
          _buildSectionHeader("Personal Details"),

          const SizedBox(height:15),

          Column(
            children: List.generate(
              people.length,
              (index) => _buildPersonCard(index),
            ),
          ),

          const SizedBox(height:20),

          // ================= FAMILY DETAILS =================
          _buildSectionHeader('Family Details:'),
          _buildFieldLabel('Father\'s Gotra:'),
          GotraDropdown(
            initialValue: selectedGotra,
            onChanged: (value) {
              setState(() {
                selectedGotra = value;
              });
            },
          ),
          _buildFieldLabel('Father\'s Birth Name:'),
          _buildTextField( controller: fatherBirthNameController,hintText: 'Father\'s Birth Name',),
          _buildFieldLabel('Mother\'s Birth Name:'),
          _buildTextField( controller: motherBirthNameController,hintText: 'Mother\'s Birth Name',),
          _buildFieldLabel('Additional Notes:', isRequired: false),
          _buildTextField(maxLines: 3, hintText: 'Please include additional information, your wish to add'),
          const SizedBox(height: 20),

          // ================= DELIVERY INFORMATION =================
          _buildSectionHeader('Delivery Information:'),
            _buildFieldLabel('Country:'),
            Column(

            children: [
               SearchableCountryDropdown(
              label: "",
              initialCountry: deliveryCountry,
              onChanged: (country) {
                setState(() {
                  _selectedCountry = country;
                  deliveryCountry = country;
                  

                    if (country != "Australia") {
                        deliveryState = null;
                    }
                });
              },
              
            ),
            if (deliveryCountry == "Australia")
            const SizedBox(height: 16),

                  if (deliveryCountry == "Australia")
                  
                      SearchableStateDropdown(
                        country: 'Australia',
                        label: '',
                        initialState: deliveryState,
                        onChanged: (state) {
                          setState(() {
                            deliveryState = state;
                          });
                        },
                      ),

              ],

          ),
          _buildFieldLabel('Suburb:'),
          _buildTextField( controller: suburbController, hintText: 'Suburb',),
          _buildFieldLabel('Post Code:'),

          _buildTextField(
            controller: postCodeController,
            hintText: 'Post code',
            keyboardType: TextInputType.number,
            maxLength: 5,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(5),
            ],
          ),
          _buildFieldLabel('Delivery Address:'),
          _buildTextField( controller: deliveryAddressController,hintText: 'Delivery Address',),
          const SizedBox(height: 20),

          // ================= YOUR DETAILS =================
          _buildSectionHeader('Your Details:'),
          _buildFieldLabel('Full Name:'),
          _buildTextField(
            controller: customerNameController,
            hintText: 'John Doe',
          ),
          _buildFieldLabel('Email Address:'),
          _buildTextField(
            controller: customerEmailController,
            hintText: 'JohnDoe@gmail.com',
          ),
          _buildFieldLabel('Phone Number:'),

         IntlPhoneField(
              initialCountryCode: 'AU',
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: 'Phone Number',
                filled: true,
                fillColor: const Color(0xFFF8F9FA),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
              onCountryChanged: (country) {
                setState(() {
                  _customerCountryCode =
                      '+${country.dialCode}';
                });

                debugPrint(
                  'PHONE COUNTRY CODE: $_customerCountryCode',
                );
              },
              onChanged: (phone) {
                // Store only the local number here because
                // country code is sent separately.
                customerPhoneController.text =
                    phone.number;

                _customerCountryCode =
                    phone.countryCode;

                debugPrint(
                  'PHONE NUMBER: ${phone.number}',
                );

                debugPrint(
                  'PHONE COUNTRY CODE: ${phone.countryCode}',
                );

                debugPrint(
                  'COMPLETE PHONE: ${phone.completeNumber}',
                );
              },
            ),
          const SizedBox(height: 16),

          // Terms & Agreement Row Block
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _agreedToTerms,
                  activeColor: const Color(0xFFFA6400),
                  onChanged: (val) => setState(() => _agreedToTerms = val!),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.3),
                    children: [
                      TextSpan(text: 'I agree to the MeroGuru '),
                      TextSpan(text: 'Terms and Conditions ', style: TextStyle(color: Color(0xFFFA6400), fontWeight: FontWeight.w500)),
                      TextSpan(text: 'and '),
                      TextSpan(text: 'Privacy Policy', style: TextStyle(color: Color(0xFFFA6400), fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Pricing Summary Section Row layout
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Payment Amount',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                '\$$price',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Final Action Core CTA Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFA6400), // Exact orange brand color match
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: !_agreedToTerms || _isSubmitting
              ? null
             : submitBooking,  
              child: _isSubmitting
                ? const CircularProgressIndicator(
                    color: Colors.white,
                  )
                : const Text(
                    'Debit or Credit Card',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Design Token Section Divider Builder ---
  Widget _buildSectionHeader(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 4),
        const Divider(color: Colors.black87, thickness: 1.2, height: 12),
        const SizedBox(height: 8),
      ],
    );
  }

  // --- Input Matrix Field Labels with Red Astreisks ---
  Widget _buildFieldLabel(String label, {bool isRequired = true}) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: RichText(
        text: TextSpan(
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
          children: [
            TextSpan(text: label),
            if (isRequired) const TextSpan(text: '*', style: TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }

  // --- Text Field Core Config Builder ---
  Widget _buildTextField({
  TextEditingController? controller,
  String? hintText,
  Widget? suffixIcon,
  int maxLines = 1,
  int? maxLength,
  TextInputType? keyboardType,
  List<TextInputFormatter>?
      inputFormatters,
}) {
  return Container(
    margin: const EdgeInsets.only(
      bottom: 4,
    ),
    child: TextField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: const TextStyle(
        fontSize: 14,
        color: Colors.black87,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        counterText: '',
        hintStyle: TextStyle(
          color: Colors.grey.shade400,
          fontSize: 13,
        ),
        fillColor:
            const Color(0xFFF8F9FA),
        filled: true,
        suffixIcon: suffixIcon,
        contentPadding:
            const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    ),
  );
}

  // --- Dropdown Selector Frame Config Builder ---
  Widget _buildDropdownField({
  required String? value,
  String? hint,
  required List<String> items,
  required ValueChanged<String?>
      onChanged,
}) {
  return DropdownButtonFormField<String>(
    initialValue: items.contains(value)
        ? value
        : null,
    isExpanded: true,
    icon: const Icon(
      Icons.keyboard_arrow_down,
      color: Colors.black54,
    ),
    decoration: _fieldDecoration(
      hintText: hint,
    ),
    hint: hint == null
        ? null
        : Text(
            hint,
            style: TextStyle(
              color: Colors.grey.shade400,
              fontSize: 13,
            ),
          ),
    items: items.map((item) {
      return DropdownMenuItem<String>(
        value: item,
        child: Text(
          item,
          overflow:
              TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
      );
    }).toList(),
    onChanged: onChanged,
  );
}

  InputDecoration _fieldDecoration({
  String? hintText,
}) {
  return InputDecoration(
    hintText: hintText,
    counterText: '',
    hintStyle: TextStyle(
      color: Colors.grey.shade400,
      fontSize: 13,
    ),
    filled: true,
    fillColor: const Color(0xFFF8F9FA),
    contentPadding:
        const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 14,
    ),
    border: OutlineInputBorder(
      borderRadius:
          BorderRadius.circular(8),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius:
          BorderRadius.circular(8),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius:
          BorderRadius.circular(8),
      borderSide: const BorderSide(
        color: Color(0xFFFA6400),
        width: 1,
      ),
    ),
  );
}

  Widget _buildPersonCard(int index) {

  final person = people[index];

  return Card(
    elevation: 0,
    color: Colors.transparent,
    margin: const EdgeInsets.only(bottom: 25),

    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,

          children: [

            Text(
              "Individual ${index + 1}",
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),

            Row(

              children: [

                if(index==people.length-1)

                  ElevatedButton(

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFC62828),
                    ),

                    onPressed: () {

                      setState(() {

                        people.add(PersonDetails());

                      });

                    },

                    child: const Text(
                      "+ Add",
                      style: TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),

                if(people.length>1)

                  IconButton(

                    onPressed: () {

                      setState(() {

                        people[index].dispose();

                        people.removeAt(index);

                      });

                    },

                    icon: const Icon(
                      Icons.delete,
                      color: Colors.red,
                    ),

                  )

              ],

            )

          ],

        ),

        const SizedBox(height:15),

        _buildFieldLabel("Full Name:"),

        _buildTextField(
          controller: person.fullNameController,
          hintText: "John Doe",
        ),

        _buildFieldLabel("Gender:"),

        _buildDropdownField(

          value: person.gender,

          hint: "Select Gender",

          items: const [
            "Male",
            "Female",
          ],

          onChanged: (value){

            setState(() {

              person.gender=value;

            });

          },

        ),

        Row(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            Expanded(

              flex:5,

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  _buildFieldLabel("Date of Birth:"),

                  TextField(

                    controller: person.dobController,

                    readOnly: true,

                    decoration: InputDecoration(

                      suffixIcon: const Icon(Icons.calendar_today),

                      filled: true,

                      fillColor: const Color(0xFFF8F9FA),

                      border: OutlineInputBorder(

                        borderRadius: BorderRadius.circular(8),

                        borderSide: BorderSide.none,

                      ),

                    ),

                    onTap: () async {

                      final date=await showDatePicker(

                        context: context,

                        initialDate: DateTime.now(),

                        firstDate: DateTime(1900),

                        lastDate: DateTime.now(),

                      );

                      if(date!=null){

                        person.dobController.text=

                            "${date.day.toString().padLeft(2,'0')}-"

                            "${date.month.toString().padLeft(2,'0')}-"

                            "${date.year}";

                      }

                    },

                  )

                ],

              ),

            ),

            const SizedBox(width:12),

            Expanded(

              flex:6,

              child: Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                 _buildFieldLabel(
                    'Time of Birth:',
                  ),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            _buildDropdownField(
                              value: person.birthHour,
                              hint: 'Hour',
                              items: List.generate(
                                24,
                                (index) => index
                                    .toString()
                                    .padLeft(2, '0'),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  person.birthHour = value;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 6),
                            _buildDropdownField(
                              value: person.birthMinute,
                              hint: 'Min',
                              items: List.generate(
                                60,
                                (index) => index
                                    .toString()
                                    .padLeft(2, '0'),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  person.birthMinute =
                                      value;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),

        _buildFieldLabel("Country of Birth:"),

        SearchableCountryDropdown(
          label: '',
          initialCountry: deliveryCountry,
          onChanged: (country) {
            setState(() {
              deliveryCountry =
                  country ?? 'Australia';

              if (deliveryCountry !=
                  'Australia') {
                deliveryState = null;
              }
            });
          },
        ),

        _buildFieldLabel("Place/City of Birth:"),

        _buildTextField(

          controller: person.birthPlaceController,

        ),

        _buildFieldLabel("Birth Name:"),

        _buildTextField(

          controller: person.birthNameController,

        ),

      ],

    ),

  );

}
}