import 'dart:convert';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum StateDropdownDesign {
  outlined,
  underlined,
}

class SearchableStateDropdown
    extends StatefulWidget {
  final String? country;
  final String? initialState;
  final bool enabled;
  final String label;
  final ValueChanged<String?> onChanged;

  // Select the appearance needed by each form.
  final StateDropdownDesign design;

  const SearchableStateDropdown({
    super.key,
    required this.country,
    this.initialState,
    this.enabled = true,
    this.label = 'State*',
    this.design = StateDropdownDesign.outlined,
    required this.onChanged,
  });

  @override
  State<SearchableStateDropdown> createState() =>
      _SearchableStateDropdownState();
}

class _SearchableStateDropdownState
    extends State<SearchableStateDropdown> {
  List<dynamic> countries = [];
  List<String> states = [];

  String? selectedState;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadStates();
  }

  @override
  void didUpdateWidget(
    covariant SearchableStateDropdown oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.country != widget.country) {
      loadStates();
      return;
    }

    if (oldWidget.initialState !=
        widget.initialState) {
      setState(() {
        selectedState =
            states.contains(widget.initialState)
                ? widget.initialState
                : null;
      });
    }
  }

  Future<void> loadStates() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final response = await rootBundle.loadString(
        'lib/assets/json/state.json',
      );

      final decoded = jsonDecode(response);

      if (decoded is! List) {
        throw const FormatException(
          'Invalid state JSON format',
        );
      }

      countries = decoded;
      states = [];

      if (widget.country != null) {
        Map<String, dynamic>? selectedCountry;

        for (final item in countries) {
          if (item is Map) {
            final country =
                Map<String, dynamic>.from(item);

            if (country['name']?.toString() ==
                widget.country) {
              selectedCountry = country;
              break;
            }
          }
        }

        final rawStates =
            selectedCountry?['states'];

        if (rawStates is List) {
          states = rawStates
              .whereType<Map>()
              .map(
                (state) =>
                    state['name']?.toString() ?? '',
              )
              .where(
                (state) => state.isNotEmpty,
              )
              .toList();
        }
      }

      selectedState =
          states.contains(widget.initialState)
              ? widget.initialState
              : null;
    } catch (error, stackTrace) {
      debugPrint(
        'LOAD STATES ERROR: $error',
      );
      debugPrintStack(
        stackTrace: stackTrace,
      );

      countries = [];
      states = [];
      selectedState = null;
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  InputDecoration _outlinedDecoration() {
    return InputDecoration(
      labelText: widget.label,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(
          color: Colors.grey.shade300,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(
          color: Color(0xFFFA6400),
          width: 1.5,
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(
          color: Colors.grey.shade200,
        ),
      ),
    );
  }

  InputDecoration _underlinedDecoration() {
    return InputDecoration(
      labelText: widget.label,
      filled: false,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 2,
        vertical: 12,
      ),
      border: const UnderlineInputBorder(
        borderSide: BorderSide(
          color: Color(0xFFBDBDBD),
        ),
      ),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(
          color: Color(0xFFBDBDBD),
          width: 1,
        ),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(
          color: Color(0xFFFA6400),
          width: 2,
        ),
      ),
      disabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(
          color: Color(0xFFE0E0E0),
          width: 1,
        ),
      ),
    );
  }

  InputDecoration get _decoration {
    switch (widget.design) {
      case StateDropdownDesign.underlined:
        return _underlinedDecoration();

      case StateDropdownDesign.outlined:
        return _outlinedDecoration();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const SizedBox(
        height: 56,
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFFFA6400),
            ),
          ),
        ),
      );
    }

    return DropdownSearch<String>(
      enabled: widget.enabled,
      selectedItem: selectedState,

      items: (
        String filter,
        LoadProps? loadProps,
      ) {
        final search = filter.trim().toLowerCase();

        if (search.isEmpty) {
          return states;
        }

        return states.where((state) {
          return state
              .toLowerCase()
              .contains(search);
        }).toList();
      },

      popupProps: PopupProps.menu(
        showSearchBox: true,
        searchDelay: Duration.zero,
        fit: FlexFit.loose,
        emptyBuilder: (context, searchEntry) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'No state found',
              ),
            ),
          );
        },
        searchFieldProps: const TextFieldProps(
          decoration: InputDecoration(
            hintText: 'Search state',
            prefixIcon: Icon(
              Icons.search,
            ),
            border: OutlineInputBorder(),
          ),
        ),
      ),

      decoratorProps: DropDownDecoratorProps(
        decoration: InputDecoration(
          labelText: widget.label.isEmpty
              ? null
              : widget.label,
          hintText: 'Select state',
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
        ),
      ),

      onChanged: widget.enabled
          ? (value) {
              setState(() {
                selectedState = value;
              });

              widget.onChanged(value);
            }
          : null,
    );
  }
}