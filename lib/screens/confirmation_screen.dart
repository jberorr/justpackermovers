import 'package:flutter/material.dart';
import '../services/database_service.dart';
import 'booking_success_screen.dart';

class ConfirmationScreen extends StatefulWidget {
  final Map<String, String> bookingData;

  const ConfirmationScreen({
    super.key,
    required this.bookingData,
  });

  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  bool _isLoading = false;
  late DatabaseService _dbService;

  @override
  void initState() {
    super.initState();
    _dbService = DatabaseService();
  }

  void _submitBooking(BuildContext context) async {
    setState(() => _isLoading = true);

    try {
      print('=== Starting Booking Submission ===');

      // Get current user ID and service ID
      final userId = _dbService.currentUserId;
      if (userId == null) {
        throw Exception('User not authenticated. Please login first.');
      }

      // Parse service ID (should be available in bookingData)
      final serviceId =
          int.tryParse(widget.bookingData['serviceId'] ?? '1') ?? 1;
      print('User ID: $userId, Service ID: $serviceId');

      // Parse items from booking data
      final itemsStr = widget.bookingData['goods'] ?? '';
      List<Map<String, dynamic>> items = [];
      for (String item in itemsStr.split(', ')) {
        final trimmedItem = item.trim();
        if (trimmedItem.isNotEmpty) {
          items.add({
            'item_name': trimmedItem,
            'quantity': 1,
            'category_id': 1 // Default category
          });
        }
      }
      print('Items parsed: ${items.length} items');

      // Parse addresses
      final List<Map<String, dynamic>> addresses = [
        {
          'address_type': 'from',
          'full_address': widget.bookingData['fromAddress'] ?? '',
          'street_address': widget.bookingData['fromAddress'] ?? '',
          'city': widget.bookingData['fromCity'] ?? 'N/A',
          'state': widget.bookingData['fromState'] ?? 'N/A',
          'postal_code': widget.bookingData['fromPostal'] ?? 'N/A',
          'country': 'India'
        },
        {
          'address_type': 'to',
          'full_address': widget.bookingData['toAddress'] ?? '',
          'street_address': widget.bookingData['toAddress'] ?? '',
          'city': widget.bookingData['toCity'] ?? 'N/A',
          'state': widget.bookingData['toState'] ?? 'N/A',
          'postal_code': widget.bookingData['toPostal'] ?? 'N/A',
          'country': 'India'
        }
      ];

      // Parse scheduling
      final Map<String, dynamic> scheduling = {
        'shifting_date': widget.bookingData['shiftingDate'] ?? '',
        'shifting_time': widget.bookingData['shiftingTime'] ?? '',
        'survey_date': widget.bookingData['visitingDate'] ?? '',
        'survey_time': widget.bookingData['visitingTime'] ?? ''
      };

      print(
          'Booking Data prepared: Items: ${items.length}, Addresses: ${addresses.length}');

      // Call backend API to create booking
      final result = await _dbService.createBooking(
        userId: userId,
        serviceId: serviceId,
        totalAmount: 0.0, // Will be calculated by admin
        fromAddress: widget.bookingData['fromAddress'] ?? '',
        toAddress: widget.bookingData['toAddress'] ?? '',
        items: items,
        addresses: addresses,
        scheduling: scheduling,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        print('✅ Booking created successfully');
        print('Booking ID: ${result['bookingNumber']}');

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => BookingSuccessScreen(
              bookingData: {
                ...widget.bookingData,
                'bookingId': result['bookingNumber'] ??
                    'HSM-${DateTime.now().millisecondsSinceEpoch}',
              },
            ),
          ),
          (route) => false,
        );
      } else {
        throw Exception(result['message'] ?? 'Failed to create booking');
      }
    } catch (e) {
      print('✗ Booking error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final goods = widget.bookingData['goods']?.split(', ') ?? [];

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        title: const Text(
          'Review Booking',
          style: TextStyle(
            color: Color(0xFF1F1F1F),
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1F1F1F)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service Info
            _SectionCard(
              title: 'Service',
              icon: '📋',
              children: [
                _DetailRow(
                    'Service Type', widget.bookingData['serviceName'] ?? 'N/A'),
              ],
            ),

            // Customer Details
            _SectionCard(
              title: 'Customer Details',
              icon: '👤',
              children: [
                _DetailRow(
                    'Full Name', widget.bookingData['fullName'] ?? 'N/A'),
                _DetailRow('Mobile Number',
                    widget.bookingData['mobileNumber'] ?? 'N/A'),
              ],
            ),

            // Location Details
            _SectionCard(
              title: 'Location Details',
              icon: '📍',
              children: [
                _DetailRow(
                    'From Address', widget.bookingData['fromAddress'] ?? 'N/A'),
                _DetailRow(
                    'To Address', widget.bookingData['toAddress'] ?? 'N/A'),
              ],
            ),

            // Goods Details
            _SectionCard(
              title: 'Items to be Shifted',
              icon: '📦',
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: goods
                      .map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFE53935),
                                        Color(0xFFF44336)
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Icon(Icons.check,
                                      size: 16, color: Colors.white),
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(item.trim())),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ],
            ),

            // Date & Time Details
            _SectionCard(
              title: 'Shifting Schedule',
              icon: '📅',
              children: [
                _DetailRow('Shifting Date',
                    widget.bookingData['shiftingDate'] ?? 'N/A'),
                _DetailRow('Shifting Time',
                    widget.bookingData['shiftingTime'] ?? 'N/A'),
              ],
            ),

            _SectionCard(
              title: 'Visiting Schedule',
              icon: '📝',
              children: [
                _DetailRow(
                    'Survey Date', widget.bookingData['visitingDate'] ?? 'N/A'),
                _DetailRow(
                    'Survey Time', widget.bookingData['visitingTime'] ?? 'N/A'),
              ],
            ),

            // Additional Notes
            if ((widget.bookingData['notes'] ?? '').isNotEmpty)
              _SectionCard(
                title: 'Special Notes',
                icon: '📌',
                children: [
                  Text(
                    widget.bookingData['notes'] ?? '',
                    style: const TextStyle(
                        fontSize: 14, height: 1.5, color: Color(0xFF1F1F1F)),
                  ),
                ],
              ),

            const SizedBox(height: 24),

            // Terms & Conditions
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFFFFF5F5),
                border: Border.all(
                    color: const Color(0xFFE53935).withOpacity(0.2), width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFE53935), Color(0xFFF44336)],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child:
                          const Icon(Icons.info, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Please Note:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF1F1F1F),
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Our team will contact you for confirmation and price quotation. Exact charges will be provided after physical inspection.',
                            style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF666666),
                                height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE53935), Color(0xFFF44336)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFE53935).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : () => _submitBooking(context),
                  icon: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.check_circle),
                  label: Text(
                    _isLoading ? 'Processing...' : 'Confirm & Submit Booking',
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Back Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE53935), width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide.none,
                  ),
                  child: const Text(
                    'Edit Booking',
                    style: TextStyle(
                      color: Color(0xFFE53935),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: const Color(0xFFFFFFFF),
        border: Border.all(
            color: const Color(0xFFE53935).withOpacity(0.15), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(icon, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F1F1F),
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF666666),
                fontWeight: FontWeight.w500,
                letterSpacing: 0.1,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F1F1F),
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
