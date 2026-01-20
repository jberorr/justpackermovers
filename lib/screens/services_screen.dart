import 'package:flutter/material.dart';
import 'booking_form_screen.dart';

class ServicesScreen extends StatelessWidget {
  final String? selectedService;

  const ServicesScreen({super.key, this.selectedService});

  @override
  Widget build(BuildContext context) {
    final services = [
      {
        'id': 1,
        'name': 'Home Shifting',
        'icon': 'H',
        'color': const Color(0xFFD32F2F),
        'description': 'Professional residential moving with safe packing and transportation',
        'features': ['Professional packing', 'Safe transportation', 'Unloading & unpacking', 'Goods insurance'],
      },
      {
        'id': 2,
        'name': 'Office Relocation',
        'icon': 'O',
        'color': const Color(0xFF1B1B1B),
        'description': 'Corporate office moving solutions with minimal downtime',
        'features': ['Equipment handling', 'Scheduled timing', 'Professional team', 'Secure transportation'],
      },
      {
        'id': 3,
        'name': 'Packing & Moving',
        'icon': 'P',
        'color': const Color(0xFFB71C1C),
        'description': 'Complete packing solutions with premium materials',
        'features': ['Quality materials', 'Expert packing', 'Quick service', 'Affordable rates'],
      },
      {
        'id': 4,
        'name': 'Vehicle Transport',
        'icon': 'V',
        'color': const Color(0xFF424242),
        'description': 'Safe and secure vehicle transportation across cities',
        'features': ['GPS tracking', 'Insurance covered', 'Experienced drivers', 'Door-to-door service'],
      },
    ];

    // Filter selected service if provided
    final displayServices = selectedService != null
        ? services.where((s) => s['name'] == selectedService).toList()
        : services;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1F1F1F)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Our Services',
          style: TextStyle(
            color: Color(0xFF1F1F1F),
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: displayServices.length,
        itemBuilder: (context, index) {
          final service = displayServices[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE53935).withOpacity(0.3), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE53935).withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE53935), Color(0xFFF44336)],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFE53935).withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.card_travel,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              service['name'] as String,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1F1F1F),
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              service['description'] as String,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF666666),
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE53935).withOpacity(0.2), width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Features',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F1F1F),
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...(service['features'] as List).map((feature) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFE53935), Color(0xFFF44336)],
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Icon(Icons.check, color: Colors.white, size: 12),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                feature as String,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF1F1F1F),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BookingFormScreen(
                              serviceId: service['id'] as int,
                              serviceName: service['name'] as String,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE53935),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Book This Service',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
