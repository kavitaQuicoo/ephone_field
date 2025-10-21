import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:quicoo_driver_app/features/profile/providers/country_provider.dart';
import 'package:quicoo_driver_app/models/country_data_model.dart';

// A static mapping of countryCode -> dialCode
const Map<String, int> countryDialCodes = {
  'AU': 61,
  'IN': 91,
  'AE': 971,
  'US': 1,
  // add more as needed
};

class CustomPhoneField extends ConsumerStatefulWidget {
  final TextEditingController controller;
  final CountryModel initialCountry;
  final bool isVerified;
  final bool showCountryCode;

  const CustomPhoneField({
    required this.controller,
    required this.initialCountry,
    this.isVerified = false,
    this.showCountryCode = true,
    Key? key,
  }) : super(key: key);

  @override
  ConsumerState<CustomPhoneField> createState() => _CustomPhoneFieldState();
}

// Static mapping: countryCode -> max phone number length
const Map<String, int> countryMaxLengths = {
  'AU': 9, // local phone numbers without country code
  'IN': 10,
  'AE': 9,
  'US': 10,
};

class _CustomPhoneFieldState extends ConsumerState<CustomPhoneField> {
  late CountryModel selectedCountry;
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    selectedCountry = widget.initialCountry;
    widget.controller.addListener(_validatePhone);
  }

  void _validatePhone() {
    final input = widget.controller.text.trim();
    final maxLength = countryMaxLengths[selectedCountry.countryCode] ?? 15;

    setState(() {
      _isValid =
          input.isNotEmpty &&
          input.length >= 6 &&
          input.length <= maxLength &&
          RegExp(r'^\d+$').hasMatch(input);
    });
  }

  void _openCountryPicker() {
    final countries = ref.watch(countryProvider)?.data?.countries ?? [];
    if (countries.isEmpty) return;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return ListView(
          children: countries
              .where((c) => countryDialCodes.containsKey(c.countryCode))
              .map((c) {
                final dialCode = countryDialCodes[c.countryCode] ?? 0;
                return ListTile(
                  leading: Image.network(c.countryFlag, width: 32),
                  title: Text(c.countryName),
                  trailing: Text('+$dialCode'),
                  onTap: () {
                    setState(() {
                      selectedCountry = c;
                      widget.controller
                          .clear(); // clear number on country change
                    });
                    Navigator.pop(context);
                  },
                );
              })
              .toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dialCode = countryDialCodes[selectedCountry.countryCode] ?? 0;
    final maxLength = countryMaxLengths[selectedCountry.countryCode] ?? 15;

    return TextFormField(
      controller: widget.controller,
      keyboardType: TextInputType.phone,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(maxLength),
      ],
      decoration: InputDecoration(
        hintStyle: const TextStyle(
          color: Color(0xFF9E9E9E),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        labelStyle: const TextStyle(
          color: Color(0xFF9E9E9E),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        // Use RichText for mandatory red *
        label: RichText(
          text: TextSpan(
            text: 'Phone Number ',
            style: const TextStyle(
              color: Color(0xFF9E9E9E),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            children: const [
              TextSpan(
                text: '*',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        prefixIcon: widget.showCountryCode
            ? GestureDetector(
                onTap: _openCountryPicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.network(selectedCountry.countryFlag, width: 24),
                      const SizedBox(width: 4),
                      Text('+$dialCode'),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              )
            : null,
        suffixIcon: widget.isVerified
            ? const Icon(Icons.check_circle, color: Colors.blue)
            : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(40)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Phone number required';
        if (!RegExp(r'^\d+$').hasMatch(value)) return 'Only digits allowed';
        if (value.length < 6) return 'Too short';
        if (value.length > maxLength) return 'Too long';
        return null;
      },
    );
    ;
  }

  @override
  void dispose() {
    widget.controller.removeListener(_validatePhone);
    super.dispose();
  }
}
