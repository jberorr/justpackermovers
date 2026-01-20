import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  void _launchPhone(String number) async {
    try {
      final cleanNumber = number.replaceAll(RegExp(r'[^0-9+]'), '');
      final Uri phoneUri = Uri(scheme: 'tel', path: cleanNumber);
      print('Calling: $cleanNumber');
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        print('Could not launch call with URI: $phoneUri');
      }
    } catch (e) {
      print('Phone call error: $e');
    }
  }

  void _launchEmail(String email) async {
    try {
      final Uri emailUri = Uri(scheme: 'mailto', path: email);
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        print('Could not launch email');
      }
    } catch (e) {
      print('Email error: $e');
    }
  }

  void _launchWhatsApp(String number) async {
    try {
      final Uri whatsappUri = Uri.parse('https://wa.me/$number');
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
      } else {
        print('Could not launch WhatsApp');
      }
    } catch (e) {
      print('WhatsApp error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        title: const Text(
          'Support & Help',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F1F1F),
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1F1F1F)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Contact Information',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              _buildContactCard(
                'Email',
                'info@justpackermover.com',
                Icons.email_outlined,
                () => _launchEmail('info@justpackermover.com'),
              ),
              const SizedBox(height: 12),
              _buildContactCard(
                'Phone',
                '+91-9717706278',
                Icons.call_outlined,
                () => _launchPhone('+919717706278'),
              ),
              const SizedBox(height: 12),
              _buildContactCard(
                'Toll Free',
                '011-41401768',
                Icons.phone_outlined,
                () => _launchPhone('01141401768'),
              ),
              const SizedBox(height: 12),
              _buildContactCard(
                'WhatsApp',
                '+91-9717706278',
                Icons.chat_outlined,
                () => _launchWhatsApp('919717706278'),
              ),
              const SizedBox(height: 28),
              const Text(
                'Office Locations',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              _buildLocationCard(
                'Main Office - Delhi',
                'D-372A, Ground Floor, South Ganesh Nagar, Panday Nagar Complex, East Delhi, Delhi 110092',
              ),
              const SizedBox(height: 12),
              _buildLocationCard(
                'Service Branch - Delhi',
                '130G, Ground Floor, Garhi, East Of Kailash, Mam Raj Mohalla, New Delhi, Delhi 110065',
              ),
              const SizedBox(height: 12),
              _buildLocationCard(
                'Branch - Noida',
                'Shop No-2, 1st Floor, Adarsh Market, Noida Sector 5, Noida, Uttar Pradesh 201301',
              ),
              const SizedBox(height: 28),
              const Text(
                'Hours of Operation',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D2545),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monday - Friday: 9:00 AM - 6:00 PM',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Saturday: 10:00 AM - 4:00 PM',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Sunday: Closed',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard(
    String label,
    String value,
    IconData icon,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE53935).withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFE53935).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFFE53935), size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      color: Color(0xFF999999),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Color(0xFF1F1F1F),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward, color: Color(0xFFE53935), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard(String title, String address) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFE53935),
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            address,
            style: const TextStyle(
              color: Color(0xFF1F1F1F),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
