import 'package:flutter/material.dart';
import '../models/booking_request.dart';

class MockData {
  static List<BookingRequest> bookings = [];

  static void addBooking(BookingRequest booking) {
    bookings.add(booking);
  }

  static List<Map<String, dynamic>> services = [
    {
      'id': 'cleaning',
      'title': 'Deep Cleaning',
      'icon': Icons.cleaning_services_rounded,
      'basePrice': 599.0,
      'questions': [
        {
          'id': 'size',
          'question': 'How big is your home?',
          'options': [
            {'label': '1 BHK', 'price': 0},
            {'label': '2 BHK', 'price': 400},
            {'label': '3 BHK', 'price': 900},
            {'label': '4+ BHK', 'price': 1500},
          ],
        },
        {
          'id': 'bathrooms',
          'question': 'How many bathrooms?',
          'options': [
            {'label': '1 Bathroom', 'price': 0},
            {'label': '2 Bathrooms', 'price': 200},
            {'label': '3 Bathrooms', 'price': 450},
          ],
        },
        {
          'id': 'pets',
          'question': 'Do you have any pets?',
          'options': [
            {'label': 'No Pets', 'price': 0},
            {'label': 'Yes (Cat/Dog)', 'price': 200},
          ],
        },
        {
          'id': 'balcony',
          'question': 'Include balcony cleaning?',
          'options': [
            {'label': 'No Balcony', 'price': 0},
            {'label': '1 Balcony', 'price': 150},
            {'label': '2+ Balconies', 'price': 300},
          ],
        },
      ],
    },
    {
      'id': 'cooking',
      'title': 'Home Cook',
      'icon': Icons.soup_kitchen_rounded,
      'basePrice': 800.0,
      'questions': [
        {
          'id': 'people',
          'question': 'Cooking for how many people?',
          'options': [
            {'label': '1-2 People', 'price': 0},
            {'label': '3-4 People', 'price': 300},
            {'label': '5+ People', 'price': 700},
          ],
        },
        {
          'id': 'meals',
          'question': 'Which meals do you need prepared?',
          'options': [
            {'label': 'One Meal per Day', 'price': 0},
            {'label': 'Two Meals per Day', 'price': 600},
            {'label': 'Three Meals per Day', 'price': 1100},
          ],
        },
        {
          'id': 'diet',
          'question': 'Food type preference?',
          'options': [
            {'label': 'Pure Vegetarian', 'price': 0},
            {'label': 'Vegetarian & Non-Vegetarian', 'price': 400},
          ],
        },
      ],
    },
    {
      'id': 'babysitter',
      'title': 'Babysitter',
      'icon': Icons.child_care_rounded,
      'basePrice': 1200.0,
      'questions': [
        {
          'id': 'hours',
          'question': 'How many hours per day?',
          'options': [
            {'label': '4 Hours', 'price': 0},
            {'label': '8 Hours', 'price': 800},
            {'label': '12 Hours', 'price': 1500},
          ],
        },
        {
          'id': 'children',
          'question': 'How many children?',
          'options': [
            {'label': '1 Child', 'price': 0},
            {'label': '2 Children', 'price': 500},
            {'label': '3+ Children', 'price': 1000},
          ],
        },
        {
          'id': 'age',
          'question': 'Age of youngest child?',
          'options': [
            {'label': 'Infant (under 1 year)', 'price': 600},
            {'label': 'Toddler (1-3 years)', 'price': 300},
            {'label': 'School age (4+ years)', 'price': 0},
          ],
        },
      ],
    },
    {
      'id': 'japa_maid',
      'title': 'Japa Maid',
      'icon': Icons.pregnant_woman_rounded,
      'basePrice': 15000.0,
      'questions': [
        {
          'id': 'duration',
          'question': 'Service duration?',
          'options': [
            {'label': '1 Month', 'price': 0},
            {'label': '2 Months', 'price': 14000},
          ],
        },
        {
          'id': 'shift',
          'question': 'Select shift option:',
          'options': [
            {'label': 'Day Shift (8-10 Hours)', 'price': 0},
            {'label': 'Live-in / 24 Hours', 'price': 18000},
          ],
        },
        {
          'id': 'experience',
          'question': 'Experience required?',
          'options': [
            {'label': 'Standard (3-5 Years)', 'price': 0},
            {'label': 'Senior (5+ Years & Specialized)', 'price': 5000},
          ],
        },
      ],
    },
    {
      'id': 'caretaker',
      'title': 'Patient Care',
      'icon': Icons.personal_injury_rounded,
      'basePrice': 1100.0,
      'questions': [
        {
          'id': 'shift',
          'question': 'Shift type?',
          'options': [
            {'label': '12h Shift', 'price': 0},
            {'label': '24h Shift', 'price': 1000},
          ],
        },
        {
          'id': 'condition',
          'question': 'Patient mobility/condition?',
          'options': [
            {'label': 'Mobile (Independent)', 'price': 0},
            {'label': 'Assisted Mobility', 'price': 400},
            {'label': 'Fully Bedridden', 'price': 1200},
          ],
        },
        {
          'id': 'nurse',
          'question': 'Do you need a registered nurse?',
          'options': [
            {'label': 'No (General Caregiver)', 'price': 0},
            {'label': 'Yes (Certified Nurse)', 'price': 900},
          ],
        },
      ],
    },
    {
      'id': 'maintenance',
      'title': 'Maintenance',
      'icon': Icons.build_rounded,
      'basePrice': 499.0,
      'questions': [
        {
          'id': 'type',
          'question': 'Maintenance type?',
          'options': [
            {'label': 'Plumbing', 'price': 0},
            {'label': 'Electrical', 'price': 100},
            {'label': 'AC Service', 'price': 500},
          ],
        },
        {
          'id': 'urgency',
          'question': 'Urgency of request?',
          'options': [
            {'label': 'Standard (Within 24 Hours)', 'price': 0},
            {'label': 'Emergency (Within 2 Hours)', 'price': 300},
          ],
        },
        {
          'id': 'materials',
          'question': 'Provide replacement materials?',
          'options': [
            {'label': 'Yes, client will provide', 'price': 0},
            {'label': 'No, technician should bring', 'price': 200},
          ],
        },
      ],
    },
  ];

  static List<Map<String, dynamic>> stats = [
    {'label': '100+ Happy Families', 'icon': Icons.people_rounded},
    {'label': '500+ Verified Workers', 'icon': Icons.verified_rounded},
    {'label': '4.8★ Rating', 'icon': Icons.star_rounded},
  ];
}
