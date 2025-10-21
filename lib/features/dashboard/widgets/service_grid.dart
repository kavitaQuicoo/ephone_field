import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quicoo_driver_app/core/navigation/routes.dart';
import 'package:quicoo_driver_app/features/dashboard/modal/service_modal.dart';
import 'package:quicoo_driver_app/features/dashboard/screens/comming_soon_screen.dart';
import 'package:quicoo_driver_app/features/dashboard/widgets/service_item.dart';

class ServiceGrid extends StatelessWidget {
  final List<ServiceListModel> services;

  const ServiceGrid({super.key, required this.services});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 0.99, // was 0.75
        mainAxisSpacing: 4,
        crossAxisSpacing: 2,
      ),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];

        return ServiceItem(
          title: service.title,
          mainIconPath: service.iconPath,

          onTap: () {
       if (service.route != null) {
              context.push(service.route!.withLeadingSlash());
            } else {
              // Navigate to common Coming Soon screen
              context.push(
                AppRoutes.comingSoon,
                extra: service.title,
              );
            }

            service.onTap?.call();
          },
        );
      },
    );
  }
}
