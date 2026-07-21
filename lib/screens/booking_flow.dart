import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:confetti/confetti.dart';
import '../theme/app_theme.dart';
import '../models/booking_request.dart';
import '../utils/mock_data.dart';

class BookingFlow extends StatefulWidget {
  final List<Map<String, dynamic>> services;

  const BookingFlow({super.key, required this.services});

  @override
  State<BookingFlow> createState() => _BookingFlowState();
}

class _BookingFlowState extends State<BookingFlow> {
  final PageController _pageController = PageController();
  final Map<String, Map<String, dynamic>> _selectedOptions = {};
  int _currentPage = 0;
  late double _totalPrice;
  double _oldPrice = 0;
  late ConfettiController _confettiController;
  
  // Flattened list of questions across all selected services
  final List<Map<String, dynamic>> _allQuestions = [];

  @override
  void initState() {
    super.initState();
    _totalPrice = 0;
    for (var service in widget.services) {
      _totalPrice += (service['basePrice'] as num).toDouble();
      final questions = service['questions'] as List;
      for (var q in questions) {
        // Add service context to the question
        _allQuestions.add({
          ...q,
          'serviceTitle': service['title'],
          'serviceId': service['id'],
        });
      }
    }
    _oldPrice = _totalPrice;
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _pageController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _calculateTotalPrice() {
    _oldPrice = _totalPrice;
    double price = 0;
    for (var service in widget.services) {
      price += (service['basePrice'] as num).toDouble();
    }
    _selectedOptions.forEach((key, option) {
      price += (option['price'] as num).toDouble();
    });
    setState(() {
      _totalPrice = price;
    });
  }

  void _nextPage() {
    if (_currentPage < _allQuestions.length) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.elasticOut,
      );
    }
  }

  void _confirmBooking() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Spin(
              infinite: true,
              child: const Icon(Icons.cleaning_services, color: AppColors.primary, size: 50),
            ),
            const SizedBox(height: 20),
            const Text('Creating your package...', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );

    await Future.delayed(const Duration(seconds: 2));
    
    // Create multiple booking requests or one combined
    final booking = BookingRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      serviceType: widget.services.map((s) => s['title']).join(', '),
      answers: _selectedOptions.map((key, value) => MapEntry(key, value['label'])),
      status: 'pending',
      dateTime: DateTime.now(),
      estimatedPrice: _totalPrice,
    );

    MockData.addBooking(booking);
    
    if (mounted) {
      Navigator.pop(context); // Close loading dialog
      Navigator.pushReplacementNamed(
        context, 
        '/booking-success', 
        arguments: _totalPrice,
      );
    }
  }

  void _showSuccessDialog() {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Success',
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) => const SizedBox(),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: anim1.value,
          child: FadeTransition(
            opacity: anim1,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BounceInDown(child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 90)),
                  const SizedBox(height: 24),
                  ZoomIn(child: Text('Combined Booking Success!', textAlign: TextAlign.center, style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24))),
                  const SizedBox(height: 12),
                  const Text('We are assigning the best professionals for your selected services.', textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: const Text('Back to Home'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalSteps = _allQuestions.length + 1;

    return Scaffold(
      appBar: AppBar(
        title: FadeInDown(child: const Text('Complete Your Booking')),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              LinearProgressIndicator(
                value: (_currentPage + 1) / totalSteps,
                backgroundColor: AppColors.border,
                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
              
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (page) => setState(() => _currentPage = page),
                  itemCount: totalSteps,
                  itemBuilder: (context, index) {
                    if (index < _allQuestions.length) {
                      return _buildQuestionPage(_allQuestions[index]);
                    } else {
                      return _buildQuotationPage();
                    }
                  },
                ),
              ),
            ],
          ),
          
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [AppColors.primary, AppColors.secondary, Colors.white],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        child: Row(
          children: [
            if (_currentPage > 0)
              Expanded(
                child: FadeInLeft(
                  child: OutlinedButton(
                    onPressed: () {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.elasticOut,
                      );
                    },
                    child: const Text('Back'),
                  ),
                ),
              ),
            if (_currentPage > 0) const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: FadeInRight(
                child: ElevatedButton(
                  onPressed: () {
                    if (_currentPage < _allQuestions.length) {
                      final q = _allQuestions[_currentPage];
                      if (_selectedOptions['${q['serviceId']}_${q['id']}'] == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please select an option')),
                        );
                        return;
                      }
                      _nextPage();
                    } else {
                      _confirmBooking();
                    }
                  },
                  child: Text(_currentPage < _allQuestions.length ? 'Next Step' : 'Confirm All Bookings'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionPage(Map<String, dynamic> question) {
    final options = question['options'] as List;
    final selectionKey = '${question['serviceId']}_${question['id']}';

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: Text(
              question['serviceTitle'].toUpperCase(),
              style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
          const SizedBox(height: 12),
          FadeInLeft(
            duration: const Duration(milliseconds: 600),
            child: Text(
              question['question'],
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24, letterSpacing: -0.5),
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView.builder(
              itemCount: options.length,
              itemBuilder: (context, i) {
                final option = options[i];
                final isSelected = _selectedOptions[selectionKey]?['label'] == option['label'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FadeInRight(
                    delay: Duration(milliseconds: 100 * i),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedOptions[selectionKey] = option;
                        });
                        _calculateTotalPrice();
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary.withOpacity(0.08) : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: isSelected ? AppColors.primary : AppColors.border, width: isSelected ? 2.5 : 1),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected ? Icons.check_circle : Icons.circle_outlined,
                              color: isSelected ? AppColors.primary : AppColors.textMuted,
                            ),
                            const SizedBox(width: 16),
                            Expanded(child: Text(option['label'], style: TextStyle(fontSize: 16, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500))),
                            if (option['price'] > 0)
                              Text('+₹${option['price']}', style: const TextStyle(color: AppColors.success, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          _buildAnimatedPricePreview(),
        ],
      ),
    );
  }

  Widget _buildAnimatedPricePreview() {
    return FadeInUp(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark], begin: Alignment.topLeft, end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Total Package Price', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w500)),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: _oldPrice, end: _totalPrice),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutExpo,
              builder: (context, value, child) {
                return Text('₹${value.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 28, color: Colors.white));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuotationPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: ElasticIn(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.15), shape: BoxShape.circle),
                child: const Icon(Icons.auto_awesome_motion_rounded, color: AppColors.secondary, size: 60),
              ),
            ),
          ),
          const SizedBox(height: 32),
          const Center(child: Text('Service Package Summary', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold))),
          const SizedBox(height: 40),
          
          ...widget.services.map((service) {
            final serviceBasePrice = (service['basePrice'] as num).toDouble();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(service['title'], style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 18)),
                const SizedBox(height: 12),
                _buildSummaryItem('Base Price', '₹${serviceBasePrice.toStringAsFixed(0)}'),
                ..._selectedOptions.entries.where((e) => e.key.startsWith('${service['id']}_')).map((e) {
                  if (e.value['price'] == 0) return const SizedBox.shrink();
                  return _buildSummaryItem(e.value['label'], '+₹${e.value['price']}');
                }).toList(),
                const Divider(height: 32),
              ],
            );
          }).toList(),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Grand Total', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: _totalPrice),
                duration: const Duration(milliseconds: 1200),
                curve: Curves.fastOutSlowIn,
                builder: (context, value, child) {
                  return Text('₹${value.toStringAsFixed(0)}', style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold, color: AppColors.primary));
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
