import 'package:flutter/material.dart';
import 'date_time_selection_screen.dart';

class GoodsSelectionScreen extends StatefulWidget {
  final Map<String, String> bookingData;

  const GoodsSelectionScreen({
    super.key,
    required this.bookingData,
  });

  @override
  State<GoodsSelectionScreen> createState() => _GoodsSelectionScreenState();
}

class _GoodsSelectionScreenState extends State<GoodsSelectionScreen> {
  final List<Map<String, dynamic>> goods = [
    {'name': 'Sofa', 'icon': '🛋️', 'selected': false, 'quantity': 0},
    {'name': 'Bed', 'icon': '🛏️', 'selected': false, 'quantity': 0},
    {'name': 'Table', 'icon': '🪑', 'selected': false, 'quantity': 0},
    {'name': 'Chair', 'icon': '🪑', 'selected': false, 'quantity': 0},
    {'name': 'Refrigerator', 'icon': '🧊', 'selected': false, 'quantity': 0},
    {'name': 'Washing Machine', 'icon': '🌀', 'selected': false, 'quantity': 0},
    {'name': 'TV', 'icon': '📺', 'selected': false, 'quantity': 0},
    {'name': 'Boxes', 'icon': '📦', 'selected': false, 'quantity': 0},
  ];

  String customItem = '';

  void _proceedToDateSelection() {
    final selectedGoods = goods.where((g) => g['selected']).toList();
    if (selectedGoods.isEmpty && customItem.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one item')),
      );
      return;
    }

    final goodsList = selectedGoods.map((g) {
      return '${g['name']}${g['quantity'] > 0 ? ' (${g['quantity']})' : ''}';
    }).toList();

    if (customItem.isNotEmpty) {
      goodsList.add('Other: $customItem');
    }

    final updatedBookingData = {...widget.bookingData, 'goods': goodsList.join(', ')};

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DateTimeSelectionScreen(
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
          'Select Goods',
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
            const Text(
              'Select items to be shifted',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap items to select, long press to adjust quantity',
              style: TextStyle(fontSize: 13, color: Color(0xFF666666)),
            ),
            const SizedBox(height: 24),

            // Goods Grid
            GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: goods.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      goods[index]['selected'] = !goods[index]['selected'];
                      if (!goods[index]['selected']) {
                        goods[index]['quantity'] = 0;
                      } else if (goods[index]['quantity'] == 0) {
                        goods[index]['quantity'] = 1;
                      }
                    });
                  },
                  onLongPress: () {
                    _showQuantityDialog(index);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: goods[index]['selected'] ? const Color(0xFFFFF5F5) : const Color(0xFFFFFFFF),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: goods[index]['selected'] ? const Color(0xFFE53935).withOpacity(0.5) : const Color(0xFFE53935).withOpacity(0.2),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: goods[index]['selected'] ? const Color(0xFFE53935).withOpacity(0.15) : Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            goods[index]['icon'],
                            style: const TextStyle(fontSize: 40),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            goods[index]['name'],
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F1F1F),
                              letterSpacing: 0.2,
                            ),
                          ),
                          if (goods[index]['selected'] && goods[index]['quantity'] > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFE53935), Color(0xFFF44336)],
                                  ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Qty: ${goods[index]['quantity']}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          if (goods[index]['selected'])
                            const Padding(
                              padding: EdgeInsets.only(top: 6),
                              child: Icon(
                                Icons.check_circle,
                                color: Color(0xFFE53935),
                                size: 18,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 32),

            // Custom Item
            const Text(
              'Other Items (Optional)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F1F1F),
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: (value) {
                setState(() {
                  customItem = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Enter custom items...',
                hintStyle: const TextStyle(color: Color(0xFF999999)),
                prefixIcon: const Icon(Icons.add_box, color: Color(0xFFE53935)),
                filled: true,
                fillColor: const Color(0xFFF5F5F5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE53935), width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: const Color(0xFFE53935).withOpacity(0.3), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE53935), width: 2),
                ),
              ),
              maxLines: 2,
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
                      onPressed: _proceedToDateSelection,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text(
                        'Next',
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

  void _showQuantityDialog(int index) {
    showDialog(
      context: context,
      builder: (context) {
        int tempQty = goods[index]['quantity'];
        return AlertDialog(
          title: Text('${goods[index]['name']} - Quantity'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    onPressed: () {
                      if (tempQty > 1) tempQty--;
                      setState(() {});
                    },
                    icon: const Icon(Icons.remove_circle),
                  ),
                  Text(tempQty.toString(), style: const TextStyle(fontSize: 20)),
                  IconButton(
                    onPressed: () {
                      tempQty++;
                      setState(() {});
                    },
                    icon: const Icon(Icons.add_circle),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  goods[index]['quantity'] = tempQty;
                  goods[index]['selected'] = tempQty > 0;
                });
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
