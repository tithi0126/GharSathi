import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../models/booking_request.dart';
import '../utils/mock_data.dart';
import '../theme/app_theme.dart';

class BookingStatusScreen extends StatefulWidget {
  final String bookingId;

  const BookingStatusScreen({super.key, required this.bookingId});

  @override
  State<BookingStatusScreen> createState() => _BookingStatusScreenState();
}

class _BookingStatusScreenState extends State<BookingStatusScreen> {
  late BookingRequest _booking;
  bool _isSimulatingAssignment = false;

  @override
  void initState() {
    super.initState();
    _booking = MockData.bookings.firstWhere((b) => b.id == widget.bookingId);
  }

  void _simulateAssignment() async {
    setState(() => _isSimulatingAssignment = true);
    await Future.delayed(const Duration(seconds: 3));
    setState(() {
      _booking = _booking.copyWith(
        status: 'assigned',
        assignedWorker: {
          'name': 'Seema Didi',
          'photoUrl': 'https://i.pravatar.cc/150?u=seema',
          'experience': '5 years',
          'rating': '4.9',
        },
      );
      
      // Update global mock data so changes reflect on Dashboard and Bookings tab
      final index = MockData.bookings.indexWhere((b) => b.id == _booking.id);
      if (index != -1) {
        MockData.bookings[index] = _booking;
      }
      
      _isSimulatingAssignment = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildStatusTimeline(),
            const SizedBox(height: 20),
            
            if (_booking.status == 'pending') 
              _buildPendingSection()
            else if (_booking.status == 'assigned')
              _buildWorkerSection()
            else
              const SizedBox.shrink(),
              
            const SizedBox(height: 24),
            _buildBookingDetails(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTimeline() {
    return Container(
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Row(
        children: [
          _buildStatusStep('Pending', true, _booking.status == 'pending'),
          _buildStatusConnector(true),
          _buildStatusStep('Assigned', _booking.status != 'pending', _booking.status == 'assigned'),
          _buildStatusConnector(_booking.status == 'assigned' || _booking.status == 'completed'),
          _buildStatusStep('Completed', _booking.status == 'completed', _booking.status == 'completed'),
        ],
      ),
    );
  }

  Widget _buildStatusStep(String label, bool isDone, bool isActive) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : (isDone ? AppColors.success : AppColors.border),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isDone ? Icons.check : Icons.circle,
            size: 16,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusConnector(bool isDone) {
    return Expanded(
      child: Container(
        height: 2,
        color: isDone ? AppColors.primary : AppColors.border,
        margin: const EdgeInsets.only(bottom: 20),
      ),
    );
  }

  Widget _buildPendingSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: FadeInDown(
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.secondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              const Icon(Icons.hourglass_empty, color: AppColors.secondary, size: 48),
              const SizedBox(height: 16),
              const Text(
                'Searching for Best Professional',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 8),
              const Text(
                'Our admin is reviewing your request to assign the perfect professional for your home.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              if (!_isSimulatingAssignment)
                ElevatedButton(
                  onPressed: _simulateAssignment,
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary),
                  child: const Text('Simulate Admin Assignment (Demo)'),
                )
              else
                const CircularProgressIndicator(color: AppColors.secondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorkerSection() {
    final worker = _booking.assignedWorker!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: FadeInUp(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5)),
            ],
          ),
          child: Column(
            children: [
              const Text(
                'Professional Assigned',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.success),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: NetworkImage(worker['photoUrl']!),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          worker['name']!,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                        ),
                        Text(
                          '${worker['experience']} Experience',
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              worker['rating']!,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 12),
                            const Icon(Icons.verified, color: AppColors.primary, size: 16),
                            const SizedBox(width: 4),
                            const Text('Verified', style: TextStyle(color: AppColors.primary, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context, 
                    '/professional-profile',
                    arguments: worker,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  foregroundColor: AppColors.primary,
                ),
                child: const Text('View Full Profile'),
              ),
              const SizedBox(height: 12),
              const Text(
                'Contact details will be shared on the day of service.',
                style: TextStyle(fontSize: 11, color: AppColors.textSecondary, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookingDetails() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Booking Details',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _buildDetailRow('Service Type', _booking.serviceType),
                const Divider(height: 24),
                ..._booking.answers.entries.map((e) => Column(
                  children: [
                    _buildDetailRow(e.key.replaceAll('_', ' ').toUpperCase(), e.value.toString()),
                    const Divider(height: 24),
                  ],
                )).toList(),
                _buildDetailRow('Estimated Price', '₹${_booking.estimatedPrice.toStringAsFixed(0)}', isBold: true),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary)),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            fontSize: isBold ? 16 : 14,
            color: isBold ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
