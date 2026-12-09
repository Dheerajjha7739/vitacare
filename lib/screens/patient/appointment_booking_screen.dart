import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:fluttertoast/fluttertoast.dart';

class AppointmentBookingScreen extends StatefulWidget {
  final Map<String, dynamic> doctor;

  const AppointmentBookingScreen({super.key, required this.doctor});

  @override
  State<AppointmentBookingScreen> createState() => _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState extends State<AppointmentBookingScreen> {
  DateTime selectedDate = DateTime.now();
  String? selectedSlot;

  final List<String> slots = [
    "09:00 AM",
    "10:00 AM",
    "11:00 AM",
    "02:00 PM",
    "03:00 PM",
    "04:00 PM"
  ];

  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void _openCheckout() {
    var options = {
      'key': 'rzp_test_YourRealKeyHere', // ← Replace with your actual Razorpay test key from dashboard
      'amount': (widget.doctor['fee'] * 100).toInt(), // amount in paise (₹500 = 50000)
      'name': 'VistaCare',
      'description': 'Consultation with ${widget.doctor['name']}',
      'prefill': {
        'contact': '8888888888',
        'email': 'patient@example.com'
      },
      'theme': {'color': '#00A86B'},
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Razorpay Error: $e');
      Fluttertoast.showToast(msg: "Failed to open payment");
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    Fluttertoast.showToast(
      msg: "Payment Successful! ID: ${response.paymentId}",
      backgroundColor: Colors.green,
    );
    // TODO: Save appointment to Firestore here (use response.paymentId)
    Navigator.popUntil(context, (route) => route.isFirst); // Go back to home
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    Fluttertoast.showToast(
      msg: "Payment Failed: ${response.message}",
      backgroundColor: Colors.red,
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    Fluttertoast.showToast(
      msg: "Paid via ${response.walletName}",
      backgroundColor: Colors.blue,
    );
  }

  @override
  void dispose() {
    _razorpay.clear(); // Clears all listeners
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Book Appointment")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Dr. ${widget.doctor['name']}",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text("Fee: ₹${widget.doctor['fee']}"),
            const SizedBox(height: 30),

            // Date Picker
            const Text("Select Date", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            CalendarDatePicker(
              initialDate: selectedDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 30)),
              onDateChanged: (date) => setState(() => selectedDate = date),
            ),
            const SizedBox(height: 30),

            // Time Slots
            const Text("Available Slots", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: slots.map((slot) => ChoiceChip(
                label: Text(slot),
                selected: selectedSlot == slot,
                onSelected: (_) => setState(() => selectedSlot = slot),
              )).toList(),
            ),

            const Spacer(),

            // Pay Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedSlot == null ? null : _openCheckout,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  "Pay ₹${widget.doctor['fee']} & Confirm Booking",
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}