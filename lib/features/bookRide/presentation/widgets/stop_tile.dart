import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:quicoo_driver_app/features/bookRide/presentation/screens/add_addrees_screen.dart';
import 'package:quicoo_driver_app/features/bookRide/models/place_suggestion.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/selected_locations_provider.dart';
import 'package:sizer/sizer.dart';

class StopTile extends ConsumerStatefulWidget {
  final List<TextEditingController> stopControllers;
  final TextEditingController controller;
  final String hintText;
  final String number;
  final Color color;
  final bool showLine;
  final bool showClose;
  final VoidCallback? onRemove;
  final int index;
  final bool canDrag;

  const StopTile({
    super.key,
    required this.controller,
    required this.hintText,
    required this.color,
    this.showLine = false,
    this.showClose = false,
    this.onRemove,
    required this.number,
    required this.index,
    required this.stopControllers,
    this.canDrag = false,
  });

  @override
  _StopTileState createState() => _StopTileState();
}

class _StopTileState extends ConsumerState<StopTile> {
  bool _isNavigating = false;

  Future<void> _handleAddressSelection() async {
    if (_isNavigating) return;
    setState(() => _isNavigating = true);

    try {
      final result = await Navigator.of(context).push<PlaceSuggestion>(
        MaterialPageRoute(builder: (context) => const AddAddressScreen()),
      );

      if (!mounted) return;

      if (result != null) {
        final notifier = ref.read(selectedLocationsProvider.notifier);

        if (widget.index == 0) {
          notifier.setPickup(result);
        } else if (widget.index == widget.stopControllers.length - 1) {
          notifier.setDestination(result);
        } else {
          final stopIndex = widget.index - 1;
          if (stopIndex < widget.stopControllers.length - 2) {
            notifier.updateStop(stopIndex, result);
          } else {
            notifier.addStop(result);
          }
        }
        widget.controller.text = result.name;
      }
    } finally {
      if (mounted) {
        setState(() => _isNavigating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 7.5.h,
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: widget.controller,
              readOnly: true,
              onTap: _handleAddressSelection,
              decoration: InputDecoration(
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 24, right: 8),
                  child: Container(
                    height: 10,
                    width: 10,
                    decoration: BoxDecoration(
                      color: widget.color,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: widget.number.isNotEmpty
                          ? Text(
                              widget.number,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 30,
                  minHeight: 30,
                ),
                hintText: widget.hintText,
                isDense: true,
                suffixIcon: widget.canDrag
                    ? ReorderableDragStartListener(
                        index: widget.index,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: SvgPicture.asset(
                            "assets/svg/dragHandle.svg",
                            width: 20,
                            height: 20,
                          ),
                        ),
                      )
                    : (widget.showClose && widget.onRemove != null
                          ? GestureDetector(
                              onTap: widget.onRemove,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Icon(
                                  Icons.close,
                                  color: Colors.grey.shade600,
                                  size: 20,
                                ),
                              ),
                            )
                          : null),
              ),
            ),
          ),
          if (widget.showClose && widget.onRemove != null)
            GestureDetector(
              onTap: widget.onRemove,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Image.asset(
                  "assets/images/close.png",
                  width: 30,
                  height: 30,
                ),
              ),
            )
          else ...[
            SizedBox(width: 50, height: 50),
          ],
        ],
      ),
    );
  }
}
