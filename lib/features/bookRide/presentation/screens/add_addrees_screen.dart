import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:quicoo_driver_app/core/constants/app_styles.dart';
import 'package:quicoo_driver_app/core/constants/static_svg.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/place_suggestion_provider.dart';
import 'package:sizer/sizer.dart';
import 'package:quicoo_driver_app/service/local_data/recent_locations_storage.dart';

class AddAddressScreen extends ConsumerStatefulWidget {
  const AddAddressScreen({super.key});

  @override
  ConsumerState<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends ConsumerState<AddAddressScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      ref.read(currentLocationProvider.notifier).state = position;
    } catch (e) {
      
    }
  }

  Future<void> _handleBack() async {
    if (_isNavigating) return;
    _isNavigating = true;
    Navigator.of(context).pop();
  }

  void _selectAddress(PlaceSuggestion place) {
    if (_isNavigating) return;
    _isNavigating = true;
    
    // Save to recent locations
    recentLocationsStorage.addRecentLocation(place);
    
    Navigator.of(context).pop(place);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope( // Replace WillPopScope with PopScope
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        await _handleBack();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: _handleBack,
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text("Add Stop", style: AppStyles.titleLarge),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (value) {
                  if (value.length > 2) {
                    setState(() {});
                  }
                },
                decoration: InputDecoration(
                  isDense: true,
                  hintText: "Where to?",
                  hintStyle: AppStyles.hintStyle,
                ),
              ),
            ),
            Expanded(
              child: ref.watch(
                placeSuggestionProvider(_controller.text),
              ).when(
                data: (suggestions) => ListView.separated(
                  itemCount: suggestions.length,
                  separatorBuilder: (_, __) => const Divider(
                    height: 0.2,
                    thickness: 0.8,
                    color: Color(0xFFE0E0E0),
                    indent: 50,
                    endIndent: 12,
                  ),
                  itemBuilder: (context, index) {
                    final place = suggestions[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      leading: CircleAvatar(
                        radius: 20,
                        backgroundColor: Color(0XFFE9E9E9),
                        child: Padding(
                          padding: const EdgeInsets.all(2.0),
                          child: SvgPicture.asset(AppSvgs.location),
                        ),
                      ),
                      title: Text(
                        place.name,
                        style: const TextStyle(
                          fontFamily: "SF UI Display",
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                      subtitle: Text(
                        place.address,
                        style: const TextStyle(
                          fontFamily: "SF UI Display",
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                      trailing: Text(
                        "${double.parse("${place.distance}") / 1000}Km",
                        style: const TextStyle(
                          fontFamily: "SF UI Display",
                          fontWeight: FontWeight.w500,
                          fontSize: 12,
                          color: Colors.black54,
                        ),
                      ),
                      onTap: () => _selectAddress(place),
                    );
                  },
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) =>
                    const Center(child: Text("Error loading suggestions")),
              ),
            ),
          ],
        ),
      ),
    );
  }
}