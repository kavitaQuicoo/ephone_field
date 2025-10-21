import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:quicoo_driver_app/core/api/api_service.dart';
import 'package:quicoo_driver_app/features/auth/auth_local_storage_datasource.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/payment_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/payment_selected_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/profile_provider.dart';
import 'package:quicoo_driver_app/features/bookRide/provider/stripe_payment_methods_provider.dart';
import 'package:quicoo_driver_app/features/profile/providers/user_provider.dart';
import 'package:quicoo_driver_app/features/profile/screen/set_update_profile_screen.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';

class PaymentOptionsScreen extends ConsumerStatefulWidget {
  final String currentPaymentMethod;

  const PaymentOptionsScreen({super.key, required this.currentPaymentMethod});

  @override
  ConsumerState<PaymentOptionsScreen> createState() =>
      _PaymentOptionsScreenState();
}

class _PaymentOptionsScreenState extends ConsumerState<PaymentOptionsScreen> {
  bool _isAddingCard = false;
  bool _isLoading = false;
  CardFieldInputDetails? _cardDetails;
  bool _isMethodInitialized = false;

  Future<void> _saveCard() async {
    if (_cardDetails == null || !_cardDetails!.complete) {
      Fluttertoast.showToast(
        msg: 'Enter valid card details',
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final setupIntentSecret = await _fetchSetupIntentSecret();

      if (setupIntentSecret == null) {
        Fluttertoast.showToast(
          msg: 'Failed to fetch SetupIntent',
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
        return;
      }
      final user = ref.watch(userProfileProvider);
      final name = (user?.firstName ?? "").isNotEmpty ? user!.firstName! : "User";
      final email = (user?.email ?? "").isNotEmpty
          ? user!.email!
          : "unknown@example.com";
      final phone = (user?.phoneNumber ?? "").isNotEmpty
          ? user!.phoneNumber!
          : "";

      final result = await Stripe.instance.confirmSetupIntent(
        paymentIntentClientSecret: setupIntentSecret,
        params: PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(
            billingDetails: BillingDetails(
              name: name,
              email: email,
              phone: phone,
            ),
          ),
        ),
      );

      final status = result.status.toString();
      if (status.toLowerCase() == "succeeded") {
        Fluttertoast.showToast(msg: 'Card saved successfully');
        setState(() => _isAddingCard = false);
        ref.invalidate(stripePaymentMethodsProvider);
      } else {
        Fluttertoast.showToast(
          msg: 'Failed: $status',
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      String errorMsg = "Error: Unknown";
      if (e is StripeException && e.error != null) {
        errorMsg =
            e.error.localizedMessage ?? e.error.message ?? "Error: Unknown";
      } else if (e is Exception) {
        errorMsg = e.toString();

        final match = RegExp(r'localizedMessage: ([^,]+)').firstMatch(errorMsg);
        if (match != null) {
          errorMsg = match.group(1) ?? errorMsg;
        }
      }
      Fluttertoast.showToast(
        msg: errorMsg,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    // Schedule payment method initialization after the build is complete
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializePaymentMethod();
    });
  }

  // Move the logic to a separate method that can be called safely
  void _initializePaymentMethod() {
    if (!_isMethodInitialized) {
      ref
          .read(paymentMethodProvider.notifier)
          .selectMethod(widget.currentPaymentMethod, "", "");
      _isMethodInitialized = true;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Do not modify providers here - removed provider calls
  }

  @override
  void didUpdateWidget(PaymentOptionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Schedule provider update after the build is complete
    if (oldWidget.currentPaymentMethod != widget.currentPaymentMethod) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _isMethodInitialized = false;
        _initializePaymentMethod();
      });
    }
  }

  // Fetch SetupIntent secret from backend
  Future<String?> _fetchSetupIntentSecret() async {
    final authStorage = GetIt.I<IAuthLocalStorageService>();
    var accessToken = authStorage.getAccessToken();
    try {
      final url = Uri.parse(
        '${APIService.instance.baseUrl}/users/profile?includeSetupIntent=Yes',
      );
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data']?['setupIntentSecret'];
      } else {
        debugPrint('Failed to fetch SetupIntent: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        // Optionally show a more specific error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('SetupIntent fetch failed: ${response.statusCode}'),
          ),
        );
        return null;
      }
    } catch (e) {
      debugPrint('Error fetching SetupIntent: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentState = ref.watch(paymentMethodProvider);
    final stripePaymentMethodsAsync = ref.watch(stripePaymentMethodsProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Payment options",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Colors.black,
            fontFamily: "SF UI Display",
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 🔹 Wallet
          // Container(
          //   padding: const EdgeInsets.all(18),
          //   margin: const EdgeInsets.only(bottom: 18),
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     borderRadius: BorderRadius.circular(16),
          //     boxShadow: [
          //       BoxShadow(
          //         color: Colors.black.withOpacity(0.04),
          //         blurRadius: 12,
          //         offset: const Offset(0, 2),
          //       ),
          //     ],
          //   ),
          //   child: Row(
          //     children: [
          //       Container(
          //         decoration: BoxDecoration(
          //           color: Colors.grey.shade100,
          //           borderRadius: BorderRadius.circular(8),
          //         ),
          //         padding: const EdgeInsets.all(8),
          //         child: SvgPicture.asset(AppSvgs.wallet, height: 28),
          //       ),
          //       const SizedBox(width: 16),
          //       Expanded(
          //         child: Column(
          //           crossAxisAlignment: CrossAxisAlignment.start,
          //           children: const [
          //             Text(
          //               "Quicoo Wallet",
          //               style: TextStyle(
          //                 fontSize: 17,
          //                 color: Colors.black,
          //                 fontFamily: "SF UI Display",
          //                 fontWeight: FontWeight.w600,
          //               ),
          //             ),
          //             SizedBox(height: 4),
          //             Text(
          //               "Low Balance: \$0.0",
          //               style: TextStyle(
          //                 fontSize: 13,
          //                 color: Color(0xFF6A6A6A),
          //                 fontFamily: "SF UI Display",
          //                 fontWeight: FontWeight.w500,
          //               ),
          //             ),
          //           ],
          //         ),
          //       ),
          //       ElevatedButton.icon(
          //         onPressed: () {},
          //         style: ElevatedButton.styleFrom(
          //           backgroundColor: Colors.black,
          //           shape: RoundedRectangleBorder(
          //             borderRadius: BorderRadius.circular(24),
          //           ),
          //           padding: const EdgeInsets.symmetric(
          //             horizontal: 18,
          //             vertical: 10,
          //           ),
          //         ),
          //         icon: const Icon(
          //           Icons.add,
          //           color: Colors.limeAccent,
          //           size: 20,
          //         ),
          //         label: const Text(
          //           "Add Money",
          //           style: TextStyle(
          //             fontSize: 15,
          //             color: Colors.limeAccent,
          //             fontFamily: "SF UI Display",
          //             fontWeight: FontWeight.w600,
          //           ),
          //         ),
          //       ),
          //     ],
          //   ),
          // ),

          // // 🔹 Other Payment Methods
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Payment Methods",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black,
                  fontFamily: "SF UI Display",
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              // Show loading/error states
              stripePaymentMethodsAsync.when(
                data: (methods) {
                  if (methods.isEmpty) {
                    // Only show Add Payment Method button
                    return !_isAddingCard
                        ? GestureDetector(
                            onTap: () => setState(() => _isAddingCard = true),
                            child: Container(
                              margin: EdgeInsets.only(bottom: 20),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(
                                  12,
                                ), // 👈 Rounded border radius
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                ), // 👈 Optional border
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(8),
                                    child: const Icon(
                                      Icons.add,
                                      color: Colors.black54,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  const Text(
                                    "Add Payment Method",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.symmetric(
                              horizontal: 0,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  constraints: const BoxConstraints(
                                    minHeight: 230, // thoda control
                                    maxHeight: 250,
                                  ),
                                  child: CardFormField(
                                    style: CardFormStyle(
                                      backgroundColor: Colors.white,
                                      borderColor: Colors.grey.shade300,
                                      borderWidth: 1,
                                      borderRadius: 8,
                                      textColor: Colors.black,
                                      placeholderColor: Colors.grey,
                                      textErrorColor: Colors.red,
                                      cursorColor: Colors.black,
                                    ),
                                    enablePostalCode: true,
                                    autofocus: true,
                                    onCardChanged: (details) {
                                      _cardDetails = details;
                                      setState(() {});
                                    },
                                  ),
                                ),

                                if (_isLoading)
                                  const Center(
                                    child: CircularProgressIndicator(),
                                  ),

                                if (!_isLoading)
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton(
                                        onPressed: _isLoading
                                            ? null
                                            : () => setState(
                                                () => _isAddingCard = false,
                                              ),
                                        child: const Text(
                                          "Cancel",
                                          style: TextStyle(color: Colors.grey),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              Colors.black, // Black background
                                          foregroundColor: Colors
                                              .greenAccent, // Neon green text
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 20,
                                            vertical: 12,
                                          ),
                                        ),
                                        onPressed: _isLoading
                                            ? null
                                            : _saveCard,
                                        child: const Text("Save Card"),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          );
                  }
                  // Show payment methods
                  return Column(
                    children: [
                      for (int i = 0; i < methods.length; i++)
                        _paymentMethodTile(
                          "${methods[i].brand.toUpperCase().substring(0, 4)} ....${methods[i].last4}",
                          methods[i].brand == 'visa'
                              ? "assets/svg/visa.svg"
                              : methods[i].brand == 'mastercard'
                              ? "assets/svg/master.svg"
                              : "assets/svg/visa.svg",
                          "${methods[i].id}", // unique id by combining id and index
                          methods[i].type,
                          methods[i].brand.toUpperCase(),

                          methods[i].last4,
                          methods[i].brand,
                          paymentState,
                        ),

                      // Add Payment Method button
                      !_isAddingCard
                          ? GestureDetector(
                              onTap: () => setState(() => _isAddingCard = true),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 20),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(
                                    12,
                                  ), // 👈 Rounded border radius
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                  ), // 👈 Optional border
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade200,
                                        shape: BoxShape.circle,
                                      ),
                                      padding: const EdgeInsets.all(8),
                                      child: const Icon(
                                        Icons.add,
                                        color: Colors.black54,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    const Text(
                                      "Add Payment Method",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Container(
                              padding: const EdgeInsets.all(16),
                              margin: const EdgeInsets.symmetric(
                                horizontal: 0,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Container(
                                    constraints: const BoxConstraints(
                                      minHeight: 230, // thoda control
                                      maxHeight: 250,
                                    ),
                                    child: CardFormField(
                                      style: CardFormStyle(
                                        backgroundColor: Colors.white,
                                        borderColor: Colors.grey.shade300,
                                        borderWidth: 1,
                                        borderRadius: 8,
                                        textColor: Colors.black,
                                        placeholderColor: Colors.grey,
                                        textErrorColor: Colors.red,
                                        cursorColor: Colors.black,
                                      ),
                                      enablePostalCode: true,
                                      autofocus: true,
                                      onCardChanged: (details) {
                                        _cardDetails = details;
                                        setState(() {});
                                      },
                                    ),
                                  ),

                                  if (_isLoading)
                                    const Center(
                                      child: CircularProgressIndicator(),
                                    ),

                                  if (!_isLoading)
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        TextButton(
                                          onPressed: _isLoading
                                              ? null
                                              : () => setState(
                                                  () => _isAddingCard = false,
                                                ),
                                          child: const Text(
                                            "Cancel",
                                            style: TextStyle(
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors
                                                .black, // Black background
                                            foregroundColor: Colors
                                                .greenAccent, // Neon green text
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 20,
                                              vertical: 12,
                                            ),
                                          ),
                                          onPressed: _isLoading
                                              ? null
                                              : _saveCard,
                                          child: const Text("Save Card"),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Text('Error loading payment methods'),
              ),
            ],
          ),

          // Padding(
          //   padding: const EdgeInsets.symmetric(vertical: 12),
          //   child: Text(
          //     "Add Promo Code",
          //     style: TextStyle(
          //       color: Colors.black,
          //       fontFamily:
          //           "SF UI Display", // ✅ Make sure added in pubspec.yaml
          //       fontWeight: FontWeight.w600, // 600 = Semibold
          //       fontSize: 16,
          //       height: 1.0, // line-height: 100%
          //       letterSpacing: 0, // letter-spacing: 0%
          //     ),
          //   ),
          // ),

          // // 🔹 Add Promo Code
          // Container(
          //   padding: const EdgeInsets.all(18),
          //   margin: const EdgeInsets.only(bottom: 8, top: 10),
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     borderRadius: BorderRadius.circular(16),
          //     boxShadow: [
          //       BoxShadow(
          //         color: Colors.black.withOpacity(0.04),
          //         blurRadius: 12,
          //         offset: const Offset(0, 2),
          //       ),
          //     ],
          //   ),
          //   child: Row(
          //     children: [
          //       Container(
          //         decoration: BoxDecoration(
          //           color: Colors.grey.shade200,
          //           shape: BoxShape.circle,
          //         ),
          //         padding: const EdgeInsets.all(8),
          //         child: const Icon(Icons.add, color: Colors.black54, size: 22),
          //       ),
          //       const SizedBox(width: 14),
          //       const Text(
          //         "Add Promo Code",
          //         style: TextStyle(
          //           fontWeight: FontWeight.w600,
          //           fontSize: 15,
          //           fontFamily: "SF UI Display",
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              "Add your Business Profile",
              style: TextStyle(
                color: Colors.black,
                fontFamily:
                    "SF UI Display", // ✅ Make sure added in pubspec.yaml
                fontWeight: FontWeight.w600, // 600 = Semibold
                fontSize: 16,
                height: 1.0, // line-height: 100%
                letterSpacing: 0, // letter-spacing: 0%
              ),
            ),
          ),

          // 🔹 Add your Business Profile
          Container(
            padding: const EdgeInsets.all(18),
            margin: const EdgeInsets.only(bottom: 18, top: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.limeAccent.shade100,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(8),
                      child: const Icon(
                        Icons.business_center,
                        color: Colors.black,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Quicoo",
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.black,
                              fontFamily: "SF UI Display",
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Add a delegate to your profile",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 28),
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(8),
                      child: const Icon(
                        Icons.work_outline,
                        color: Colors.black54,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Add Business Profile",
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.black,
                              fontFamily: "SF UI Display",
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Sort your rides for easier experiencing",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.black38),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Payment Method Tile
  Widget _paymentMethodTile(
    String title,
    String asset,
    String id,
    String type,
    String method,
    String? paymentLast4,
    String? paymentBrand,

    PaymentMethodState paymentState,
  ) {
    final isSelected = paymentState.selectedMethod == title;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            final user = ref.watch(userProfileProvider);
            ref
                .read(paymentMethodProvider.notifier)
                .selectMethod(title, id, type);

            ref.read(selectedPaymentProvider.notifier).state = SelectedPayment(
              label: title,
              id: id,
              type: type,
            );

            await ref
                .read(paymentUpdateProvider.notifier)
                .updatePaymentOption(
                  userGuid: user?.userGuid,
                  paymentMethod: title,
                  stripePaymentMethodId: id,
                  stripePaymentMethodType: type,
                  paymentLast4: paymentLast4,
                  paymentBrand: paymentBrand,
                );

            if (mounted) {
              // Pop with multiple values
              Navigator.pop(context, {"title": title, "method": method});
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                SvgPicture.asset(asset, height: 26),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      color: Colors.black,
                      fontFamily: "SF UI Display",
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check_circle, color: Colors.black, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
