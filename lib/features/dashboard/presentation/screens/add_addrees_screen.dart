import 'package:flutter/material.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _allDummyPlaces = [
    "191 East Pkwy, South City",
    "Adelaide Casino",
    "Circular Quay, Sydney",
    "Adelaide Oval, North Adelaide",
    "Semaphore Beach, Esplanade",
    "Rundle Mall, Adelaide",
    "Thebarton Theatre, Torrensville",
  ];
  List<String> _filteredPlaces = [];

  @override
  void initState() {
    super.initState();
    _filteredPlaces = _allDummyPlaces;
  }

  void _filterPlaces(String input) {
    setState(() {
      if (input.isEmpty) {
        _filteredPlaces = _allDummyPlaces;
      } else {
        _filteredPlaces = _allDummyPlaces
            .where((place) => place.toLowerCase().contains(input.toLowerCase()))
            .toList();
      }
    });
  }

  void _selectAddress(String address) {
    Navigator.pop(context, address);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Add Address",
          style: TextStyle(
            fontFamily: "SF UI Display",
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Colors.black,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              onChanged: _filterPlaces,
              decoration: InputDecoration(
                isDense: true,
                hintText: "Where To?",
                hintStyle: const TextStyle(
                  fontFamily: "SF UI Display",
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  height: 1.4,
                  color: Colors.grey,
                ),
                prefixIcon: Icon(Icons.search),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.grey),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: const BorderSide(color: Colors.black, width: 1.2),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: _filteredPlaces.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                return ListTile(
                  leading: const Icon(Icons.location_on, color: Colors.green),
                  title: Text(_filteredPlaces[index]),
                  onTap: () => _selectAddress(_filteredPlaces[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
