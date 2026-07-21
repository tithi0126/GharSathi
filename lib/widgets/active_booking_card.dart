import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/booking_request.dart';
import 'package:animate_do/animate_do.dart';

class ActiveBookingCard extends StatelessWidget {
  final BookingRequest booking;

  const ActiveBookingCard({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final bool isAssigned = booking.status == 'assigned';
    final worker = booking.assignedWorker;

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(context, '/booking-status', arguments: booking.id);
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isAssigned 
                ? [AppColors.primary, AppColors.primaryDark] 
                : [AppColors.primary.withOpacity(0.9), AppColors.primaryDark.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned(
                right: -20,
                top: -20,
                child: Opacity(
                  opacity: 0.1,
                  child: Icon(
                    isAssigned ? Icons.verified_user : Icons.cleaning_services, 
                    size: 80, 
                    color: Colors.white
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isAssigned ? AppColors.success.withOpacity(0.3) : Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isAssigned ? AppColors.success : Colors.amber,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isAssigned ? 'Assigned' : 'In Progress',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '#${booking.id.substring(booking.id.length > 4 ? booking.id.length - 4 : 0)}',
                          style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      booking.serviceType,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, color: Colors.white70, size: 12),
                        const SizedBox(width: 6),
                        Text(
                          'Today, 10:30 AM',
                          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          if (isAssigned && worker != null)
                            CircleAvatar(
                              radius: 14,
                              backgroundImage: NetworkImage(worker['photoUrl']!),
                            )
                          else
                            const CircleAvatar(
                              radius: 14,
                              backgroundColor: Colors.white24,
                              child: Icon(Icons.person, color: Colors.white, size: 16),
                            ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isAssigned ? worker!['name']! : 'Assigning...',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                Text(
                                  isAssigned ? 'Verified Pro • ${worker!['rating']}★' : 'Best pro for you',
                                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios, color: Colors.white.withOpacity(0.5), size: 12),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
