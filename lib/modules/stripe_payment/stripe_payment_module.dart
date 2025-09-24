import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

class StripePaymentModule extends StatefulWidget {
  final String publishableKey;
  final String backendUrl; // Endpoint to create payment intent
  final double amount;
  final String currency;
  final void Function(Map<String, dynamic>)? onPaymentSuccess; // <-- fix type here
  final void Function(Object)? onPaymentError;

  const StripePaymentModule({
    Key? key,
    required this.publishableKey,
    required this.backendUrl,
    required this.amount,
    this.currency = 'usd',
    this.onPaymentSuccess,
    this.onPaymentError,
  }) : super(key: key);

  @override
  State<StripePaymentModule> createState() => _StripePaymentModuleState();
}

class _StripePaymentModuleState extends State<StripePaymentModule> {
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    Stripe.publishableKey = widget.publishableKey;
  }

  Future<void> _payWithCard() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // 1. Create payment intent on backend
      final paymentIntent = await _createPaymentIntent(widget.amount, widget.currency);

      // 2. Confirm payment with Stripe
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntent['clientSecret'],
          merchantDisplayName: 'Quicoo',
        ),
      );
      await Stripe.instance.presentPaymentSheet();

      setState(() => _loading = false);
      widget.onPaymentSuccess?.call(paymentIntent);
    } catch (e) {
      setState(() {
        _loading = false;
        _error = e.toString();
      });
      widget.onPaymentError?.call(e);
    }
  }

  Future<Map<String, dynamic>> _createPaymentIntent(double amount, String currency) async {
    // Replace with your backend call
    final response = await Uri.parse('${widget.backendUrl}/create-payment-intent').resolveUri(
      Uri(queryParameters: {
        'amount': (amount * 100).toInt().toString(), // Stripe expects cents
        'currency': currency,
      }),
    );
    // Simulate backend response for demo
    // You must implement this endpoint in your backend
    throw UnimplementedError('Implement backend payment intent creation');
    // return {'clientSecret': 'sk_test_...'};
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: BackButton(color: Colors.black),
        title: const Text(
          'Payment options',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quicoo Wallet
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.account_balance_wallet_outlined, size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Quicoo Wallet', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                              Text('Low Balance: \$0.0', style: TextStyle(color: Colors.grey, fontSize: 13)),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          ),
                          onPressed: () {},
                          child: const Text('+ Add Money', style: TextStyle(color: Colors.limeAccent, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  // Other Payment Methods
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Other Payment method', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                        const SizedBox(height: 10),
                        _paymentMethodTile('Google Pay', 'assets/bookRide/gpay.png'),
                        _paymentMethodTile('Apple Pay', 'assets/bookRide/apay.png'),
                        _paymentMethodTile('Visa ....8188', 'assets/bookRide/visa.png', selected: true),
                        _paymentMethodTile('Master....6206', 'assets/bookRide/master.png'),
                        const Divider(height: 24),
                        ListTile(
                          leading: const Icon(Icons.add_circle_outline, color: Colors.black),
                          title: const Text('Add Payment Method', style: TextStyle(fontWeight: FontWeight.w500)),
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                  // Promo Code
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Add Promo Code', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            leading: const Icon(Icons.add_circle_outline, color: Colors.black),
                            title: const Text('Add Promo Code', style: TextStyle(fontWeight: FontWeight.w500)),
                            onTap: () {},
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Business Profile
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Add your Business Profile', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                        const SizedBox(height: 10),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                leading: const Icon(Icons.business_center, color: Colors.lime),
                                title: const Text('Quicoo', style: TextStyle(fontWeight: FontWeight.w500)),
                                subtitle: const Text('Add a delegate to your profile', style: TextStyle(color: Colors.grey)),
                                onTap: () {},
                              ),
                              const Divider(height: 0),
                              ListTile(
                                leading: const Icon(Icons.business, color: Colors.black54),
                                title: const Text('Add Business Profile', style: TextStyle(fontWeight: FontWeight.w500)),
                                subtitle: const Text('Sort your rides for easier experiencing', style: TextStyle(color: Colors.grey)),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {},
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Pay Button
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ElevatedButton(
                      onPressed: _payWithCard,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Pay Now",
                        style: TextStyle(
                          fontFamily: "SF UI Display",
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Colors.limeAccent,
                        ),
                      ),
                    ),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(_error!, style: const TextStyle(color: Colors.red)),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _paymentMethodTile(String title, String asset, {bool selected = false}) {
    return ListTile(
      leading: Image.asset(asset, width: 32, height: 32),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: selected
          ? const CircleAvatar(
              backgroundColor: Colors.black,
              radius: 14,
              child: Icon(Icons.check, color: Colors.limeAccent, size: 18),
            )
          : null,
      onTap: () {},
    );
  }
}
