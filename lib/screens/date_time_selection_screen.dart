import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'confirmation_screen.dart';

class DateTimeSelectionScreen extends StatefulWidget {
  final Map<String, String> bookingData;

  const DateTimeSelectionScreen({
    super.key,
    required this.bookingData,
  });

  @override
  State<DateTimeSelectionScreen> createState() => _DateTimeSelectionScreenState();
}

class _DateTimeSelectionScreenState extends State<DateTimeSelectionScreen> {
  DateTime? shiftingDate;
  String? shiftingTime;
  DateTime? visitingDate;
  String? visitingTime;

  final timeSlots = ['08:00 AM', '10:00 AM', '12:00 PM', '02:00 PM', '04:00 PM', '06:00 PM'];

  Future<void> _selectDate(BuildContext context, bool isShifting) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(Duration(days: isShifting ? 0 : 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isShifting) {
          shiftingDate = picked;
        } else {
          visitingDate = picked;
        }
      });
    }
  }

  void _proceedToConfirmation() {
    if (shiftingDate == null || shiftingTime == null || visitingDate == null || visitingTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select all date and time options')),
      );
      return;
    }

    final updatedBookingData = {
      ...widget.bookingData,
      'shiftingDate': DateFormat('dd MMM yyyy').format(shiftingDate!),
      'shiftingTime': shiftingTime ?? '',
      'visitingDate': DateFormat('dd MMM yyyy').format(visitingDate!),
      'visitingTime': visitingTime ?? '',
    };

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConfirmationScreen(
          bookingData: updatedBookingData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFFFFFF),
        elevation: 0,
        title: const Text(
          'Date & Time Selection',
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
            // Shifting Date & Time
            const Text(
              'Shifting Date & Time',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 16),

            // Shifting Date
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE53935).withOpacity(0.3), width: 1),
              ),
              child: ListTile(
                leading: const Icon(Icons.calendar_today, color: Color(0xFFE53935)),
                title: const Text(
                  'Shifting Date',
                  style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
                ),
                subtitle: Text(
                  shiftingDate == null
                      ? 'Select date'
                      : DateFormat('dd MMM yyyy').format(shiftingDate!),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F1F1F),
                  ),
                ),
                onTap: () => _selectDate(context, true),
              ),
            ),
            const SizedBox(height: 20),

            // Shifting Time
            const Text(
              'Preferred Time Slot',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F1F1F),
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: timeSlots.map((time) {
                final isSelected = shiftingTime == time;
                return Container(
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [Color(0xFFE53935), Color(0xFFF44336)],
                          )
                        : null,
                    color: isSelected ? null : const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(10),
                    border: isSelected
                        ? null
                        : Border.all(color: const Color(0xFFE53935).withOpacity(0.3), width: 1),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          shiftingTime = isSelected ? null : time;
                        });
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Text(
                          time,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : const Color(0xFF1F1F1F),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 36),

            // Visiting/Survey Date & Time
            const Text(
              'Survey/Visiting Date & Time',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'For inspection and quotation',
              style: TextStyle(fontSize: 13, color: Color(0xFF666666)),
            ),
            const SizedBox(height: 16),

            // Visiting Date
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE53935).withOpacity(0.3), width: 1),
              ),
              child: ListTile(
                leading: const Icon(Icons.calendar_today, color: Color(0xFFE53935)),
                title: const Text(
                  'Visiting Date',
                  style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
                ),
                subtitle: Text(
                  visitingDate == null
                      ? 'Select date'
                      : DateFormat('dd MMM yyyy').format(visitingDate!),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F1F1F),
                  ),
                ),
                onTap: () => _selectDate(context, false),
              ),
            ),
            const SizedBox(height: 20),

            // Visiting Time
            const Text(
              'Preferred Time Slot',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F1F1F),
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: timeSlots.map((time) {
                final isSelected = visitingTime == time;
                return Container(
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [Color(0xFFE53935), Color(0xFFF44336)],
                          )
                        : null,
                    color: isSelected ? null : const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(10),
                    border: isSelected
                        ? null
                        : Border.all(color: const Color(0xFFE53935).withOpacity(0.3), width: 1),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          visitingTime = isSelected ? null : time;
                        });
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Text(
                          time,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected ? Colors.white : const Color(0xFF1F1F1F),
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 32),

            // Summary
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFFFFF5F5),
                border: Border.all(color: const Color(0xFFE53935).withOpacity(0.2), width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Summary',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F1F1F),
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (shiftingDate != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.local_shipping, color: Color(0xFFE53935), size: 18),
                            const SizedBox(width: 8),
                            Text(
                              'Shifting: ${DateFormat('dd MMM yyyy').format(shiftingDate!)} at $shiftingTime',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF1F1F1F),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (visitingDate != null)
                      Row(
                        children: [
                          const Icon(Icons.checklist, color: Color(0xFFE53935), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Visiting: ${DateFormat('dd MMM yyyy').format(visitingDate!)} at $visitingTime',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF1F1F1F),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Navigation Buttons
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE53935), width: 2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.arrow_back, color: Color(0xFFE53935)),
                      label: const Text(
                        'Back',
                        style: TextStyle(
                          color: Color(0xFFE53935),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    height: 52,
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
                      onPressed: _proceedToConfirmation,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text(
                        'Review Booking',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
