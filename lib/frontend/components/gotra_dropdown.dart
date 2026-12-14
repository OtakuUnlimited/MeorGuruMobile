import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';

class GotraDropdown extends StatefulWidget {
  final String? initialValue;
  final bool enabled;
  final String label;
  final ValueChanged<String?> onChanged;

  const GotraDropdown({
    super.key,
    this.initialValue,
    this.enabled = true,
    this.label = '',
    required this.onChanged,
  });

  @override
  State<GotraDropdown> createState() =>
      _GotraDropdownState();
}

class _GotraDropdownState
    extends State<GotraDropdown> {
  String? selectedGotra;

  final List<Map<String, String>> gotras = [
    {'value': 'angira', 'label': 'Angira'},
    {'value': 'atri', 'label': 'Atri'},
    {'value': 'aatreya', 'label': 'Aatreya'},
    {'value': 'bharadwaj', 'label': 'Bharadwaj'},
    {'value': 'dhananjaya', 'label': 'Dhananjaya'},
    {'value': 'garg', 'label': 'Garg'},
    {'value': 'gautam', 'label': 'Gautam'},
    {
      'value': 'ghrita-kaushik',
      'label': 'Ghrita Kaushik',
    },
    {'value': 'kapil', 'label': 'Kapil'},
    {'value': 'kashyap', 'label': 'Kashyap'},
    {'value': 'kaudinya', 'label': 'Kaudinya'},
    {'value': 'kausalya', 'label': 'Kausalya'},
    {'value': 'kaushik', 'label': 'Kaushik'},
    {'value': 'kundin', 'label': 'Kundin'},
    {'value': 'mandabya', 'label': 'Mandabya'},
    {'value': 'maudgalya', 'label': 'Maudgalya'},
    {'value': 'parashar', 'label': 'Parashar'},
    {'value': 'ravi', 'label': 'Ravi'},
    {'value': 'sankhyayan', 'label': 'Sankhyayan'},
    {'value': 'shandilya', 'label': 'Shandilya'},
    {'value': 'upamanyu', 'label': 'Upamanyu'},
    {
      'value': 'bishwamitra',
      'label': 'Bishwamitra',
    },
    {'value': 'batsa', 'label': 'Batsa'},
    {'value': 'basistha', 'label': 'Basistha'},
    {'value': 'other', 'label': 'Other'},
  ];

  @override
  void initState() {
    super.initState();
    selectedGotra = widget.initialValue;
  }

  @override
  void didUpdateWidget(
    covariant GotraDropdown oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialValue !=
        widget.initialValue) {
      setState(() {
        selectedGotra =
            widget.initialValue;
      });
    }
  }

  String _getGotraLabel(
    String? value,
  ) {
    if (value == null ||
        value.isEmpty) {
      return '';
    }

    final gotra = gotras.firstWhere(
      (item) => item['value'] == value,
      orElse: () => {
        'value': value,
        'label': value,
      },
    );

    return gotra['label'] ?? value;
  }

  @override
  Widget build(BuildContext context) {
    return DropdownSearch<String>(
      enabled: widget.enabled,
      selectedItem: selectedGotra,

      items: (
        filter,
        infiniteScrollProps,
      ) {
        final normalizedFilter =
            filter.trim().toLowerCase();

        return gotras
            .where(
              (gotra) {
                final label =
                    gotra['label']
                            ?.toLowerCase() ??
                        '';

                return label.contains(
                  normalizedFilter,
                );
              },
            )
            .map(
              (gotra) =>
                  gotra['value']!,
            )
            .toList();
      },

      popupProps: PopupProps.menu(
        showSearchBox: true,
        fit: FlexFit.loose,

        // Do not put const before TextFieldProps
        // because BorderRadius.circular is used.
        searchFieldProps: TextFieldProps(
          decoration: InputDecoration(
            hintText: 'Search Gotra',
            prefixIcon: const Icon(
              Icons.search,
            ),
            filled: true,
            fillColor:
                const Color(0xFFF8F9FA),
            contentPadding:
                const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(8),
              borderSide:
                  BorderSide.none,
            ),
            enabledBorder:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(8),
              borderSide:
                  BorderSide.none,
            ),
            focusedBorder:
                OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(8),
              borderSide:
                  const BorderSide(
                color: Color(0xFFFA6400),
                width: 1,
              ),
            ),
          ),
        ),
      ),

      dropdownBuilder: (
        context,
        value,
      ) {
        final label =
            _getGotraLabel(value);

        if (label.isEmpty) {
          return Text(
            'Select Gotra',
            style: TextStyle(
              color:
                  Colors.grey.shade400,
              fontSize: 13,
            ),
          );
        }

        return Text(
          label,
          overflow:
              TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
          ),
        );
      },

      itemAsString: (value) {
        return _getGotraLabel(value);
      },

      decoratorProps:
          DropDownDecoratorProps(
        decoration: InputDecoration(
          labelText:
              widget.label.trim().isEmpty
                  ? null
                  : widget.label,
          hintText: '',
          hintStyle: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 13,
          ),
          filled: true,
          fillColor:
              const Color(0xFFF8F9FA),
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
          enabledBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          disabledBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          focusedBorder:
              OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(8),
            borderSide:
                const BorderSide(
              color: Color(0xFFFA6400),
              width: 1,
            ),
          ),
        ),
      ),

      onChanged: widget.enabled
          ? (value) {
              setState(() {
                selectedGotra = value;
              });

              widget.onChanged(value);
            }
          : null,
    );
  }
}