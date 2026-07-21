import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flip_card/flip_card.dart';
import '../theme/app_theme.dart';
import '../utils/mock_data.dart';
import '../widgets/service_card.dart';
import '../widgets/active_booking_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  late AnimationController _rotationController;
  final Set<String> _selectedServiceIds = {};
  int _currentNavIndex = 0;
  String _searchQuery = "";
  String _selectedCategory = "All";

  final List<String> _categories = ["All", "Cleaning", "Cooking", "Care", "Maintenance"];

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  void _toggleService(String serviceId) {
    setState(() {
      if (_selectedServiceIds.contains(serviceId)) {
        _selectedServiceIds.remove(serviceId);
      } else {
        _selectedServiceIds.add(serviceId);
      }
    });
    HapticFeedback.selectionClick();
  }

  void _proceedToBooking() {
    if (_selectedServiceIds.isEmpty) return;
    HapticFeedback.mediumImpact();
    final selectedServices = MockData.services.where((s) => _selectedServiceIds.contains(s['id'])).toList();
    Navigator.pushNamed(context, '/booking-flow', arguments: selectedServices).then((_) {
      setState(() {
        _selectedServiceIds.clear();
      });
    });
  }

  List<Map<String, dynamic>> get _filteredServices {
    return MockData.services.where((service) {
      final matchesSearch = service['title'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == "All" || service['id'].toString().toLowerCase().contains(_selectedCategory.toLowerCase());
      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBody() {
    switch (_currentNavIndex) {
      case 0:
        return _buildHomeScreen();
      case 1:
        return _buildBookingsScreen();
      case 2:
        return _buildInboxScreen();
      case 3:
        return _buildProfileScreen();
      default:
        return _buildHomeScreen();
    }
  }

  Widget _buildHomeScreen() {
    return Stack(
      children: [
        Positioned(
          top: -100,
          right: -100,
          child: RotationTransition(
            turns: _rotationController,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.primary.withOpacity(0.05), Colors.transparent],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async => setState(() {}),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        _buildSearchBar(),
                        const SizedBox(height: 20),
                        _buildCategoryFilter(),
                        const SizedBox(height: 24),
                        
                        CarouselSlider(
                          options: CarouselOptions(
                            height: 130.0,
                            autoPlay: true,
                            enlargeCenterPage: true,
                            viewportFraction: 0.92,
                            autoPlayInterval: const Duration(seconds: 5),
                          ),
                          items: MockData.stats.map((stat) => _buildStatCard(stat)).toList(),
                        ),

                        const SizedBox(height: 24),
                        _buildSectionHeader('Your Active Bookings', onViewAll: () => setState(() => _currentNavIndex = 1)),
                        const SizedBox(height: 12),
                        _buildActiveBookingsList(),

                        const SizedBox(height: 32),
                        _buildReferralCard(),

                        const SizedBox(height: 32),
                        _buildSectionHeader('Book More Services', showClear: _selectedServiceIds.isNotEmpty),
                        const SizedBox(height: 16),
                        _buildServiceGrid(),

                        const SizedBox(height: 32),
                        _buildSectionHeader('Ghar Sathi Standards'), // Replaced "Top Professionals"
                        const SizedBox(height: 16),
                        _buildStandardsSection(), // New Section

                        const SizedBox(height: 32),
                        _buildSectionHeader('Why Ghar Sathi?'),
                        const SizedBox(height: 16),
                        _buildAdvantageSection(),

                        const SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_selectedServiceIds.isNotEmpty)
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: FadeInUp(
              child: GestureDetector(
                onTap: _proceedToBooking,
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(color: AppColors.primary.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 10)),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                      const SizedBox(width: 12),
                      Text(
                        'Confirm Selection (${_selectedServiceIds.length})',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, color: Colors.white70, size: 18),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildReferralCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.secondary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.secondary.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Earn ₹200 for each friend!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                const Text('Invite your friends and neighbors to Ghar Sathi and get credits.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    minimumSize: const Size(120, 36),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('Invite Now', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          ZoomIn(child: const Icon(Icons.card_giftcard_rounded, size: 60, color: AppColors.secondary)),
        ],
      ),
    );
  }

  Widget _buildStandardsSection() {
    final standards = [
      {'title': 'Verified IDs', 'icon': Icons.assignment_ind_rounded, 'desc': 'Background & ID checks.'},
      {'title': 'Expert Training', 'icon': Icons.model_training_rounded, 'desc': 'SOP-based service.'},
      {'title': '24/7 Support', 'icon': Icons.support_agent_rounded, 'desc': 'Help when you need it.'},
    ];

    return Row(
      children: standards.map((s) => Expanded(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border.withOpacity(0.5)),
          ),
          child: Column(
            children: [
              Icon(s['icon'] as IconData, color: AppColors.primary, size: 28),
              const SizedBox(height: 8),
              Text(s['title'] as String, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const SizedBox(height: 4),
              Text(s['desc'] as String, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
            ],
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildActiveBookingsList() {
    if (MockData.bookings.isEmpty) {
      return _buildEmptyBooking();
    }

    if (MockData.bookings.length == 1) {
      return ElasticInUp(child: ActiveBookingCard(booking: MockData.bookings.last));
    }

    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: MockData.bookings.length,
        itemBuilder: (context, index) {
          final booking = MockData.bookings[MockData.bookings.length - 1 - index];
          return Container(
            width: MediaQuery.of(context).size.width * 0.85,
            margin: const EdgeInsets.only(right: 16),
            child: ActiveBookingCard(booking: booking),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeInLeft(
                child: const Text('Ghar Sathi', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w900, fontSize: 18, letterSpacing: 1)),
              ),
              FadeInLeft(
                delay: const Duration(milliseconds: 200),
                child: Text('Welcome, Rohan 👋', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22)),
              ),
            ],
          ),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              setState(() => _currentNavIndex = 3);
            },
            child: ZoomIn(
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.primary.withOpacity(0.2))),
                child: const CircleAvatar(radius: 22, backgroundColor: Colors.white, child: Icon(Icons.person, color: AppColors.primary)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return FadeInUp(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: TextField(
          onChanged: (value) => setState(() => _searchQuery = value),
          decoration: const InputDecoration(
            hintText: 'Search for cleaning, cooking...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            prefixIcon: Icon(Icons.search, color: AppColors.textMuted),
            suffixIcon: Icon(Icons.tune, color: AppColors.primary),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((cat) {
          final isSelected = _selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ChoiceChip(
              label: Text(cat),
              selected: isSelected,
              onSelected: (selected) {
                HapticFeedback.selectionClick();
                setState(() => _selectedCategory = cat);
              },
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              backgroundColor: Colors.white,
              elevation: isSelected ? 4 : 0,
              pressElevation: 8,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {bool showClear = false, VoidCallback? onViewAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18, letterSpacing: -0.5)),
        if (showClear)
          TextButton(
            onPressed: () => setState(() => _selectedServiceIds.clear()),
            child: const Text('Clear', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
        if (onViewAll != null && MockData.bookings.length > 1)
          TextButton(
            onPressed: onViewAll,
            child: const Text('View All', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
          ),
      ],
    );
  }

  Widget _buildEmptyBooking() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border.withOpacity(0.3), style: BorderStyle.solid),
      ),
      child: Column(
        children: [
          Icon(Icons.calendar_today_outlined, color: AppColors.textMuted.withOpacity(0.5), size: 32),
          const SizedBox(height: 12),
          const Text('No active bookings', style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildServiceGrid() {
    final services = _filteredServices;
    if (services.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Icon(Icons.search_off_rounded, size: 60, color: AppColors.textMuted.withOpacity(0.3)),
              const SizedBox(height: 16),
              const Text('No services found matching your criteria.', style: TextStyle(color: AppColors.textMuted)),
            ],
          ),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 0.82,
      ),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];
        final isSelected = _selectedServiceIds.contains(service['id']);
        return FadeInUp(
          delay: Duration(milliseconds: 100 * index),
          child: ServiceCard(
            service: service, 
            isSelected: isSelected,
            onTap: () => _toggleService(service['id']),
          ),
        );
      },
    );
  }

  Widget _buildAdvantageSection() {
    return Row(
      children: [
        Expanded(child: FlipCard(front: _buildFlipFront('Verified Pros', Icons.verified_user_rounded), back: _buildFlipBack('Expertly vetted professionals.'))),
        const SizedBox(width: 14),
        Expanded(child: FlipCard(front: _buildFlipFront('Fast Response', Icons.bolt), back: _buildFlipBack('Book within seconds.'))),
      ],
    );
  }

  Widget _buildStatCard(Map<String, dynamic> stat) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryDark], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(stat['icon'] as IconData, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              stat['label'] as String, 
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlipFront(String title, IconData icon) {
    return Container(
      height: 100,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border.withOpacity(0.5))),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.secondary, size: 28),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildFlipBack(String text) {
    return Container(
      height: 100,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
      child: Center(child: Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 11))),
    );
  }

  // --- Screens ---

  Widget _buildBookingsScreen() {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text('My Bookings', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24)),
          ),
          Expanded(
            child: MockData.bookings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.history_rounded, size: 80, color: AppColors.textMuted.withOpacity(0.2)),
                        const SizedBox(height: 16),
                        const Text('You haven\'t booked anything yet.', style: TextStyle(color: AppColors.textMuted)),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            setState(() => _currentNavIndex = 0);
                          },
                          style: ElevatedButton.styleFrom(minimumSize: const Size(200, 50)),
                          child: const Text('Explore Services'),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: MockData.bookings.length,
                    itemBuilder: (context, index) {
                      final booking = MockData.bookings[MockData.bookings.length - 1 - index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: FadeInUp(
                          delay: Duration(milliseconds: 100 * index),
                          child: ActiveBookingCard(booking: booking),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildInboxScreen() {
    final notifications = [
      {'title': 'Welcome to Ghar Sathi!', 'desc': 'Find the best help for your home.', 'time': 'Just now'},
      {'title': 'Worker Assigned', 'desc': 'A professional is assigned for your cleaning.', 'time': '2h ago'},
      {'title': 'Special Offer', 'desc': 'Get 20% off on your first Japa Maid booking!', 'time': 'Yesterday'},
    ];

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text('Notifications', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 24)),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final note = notifications[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: const Icon(Icons.notifications_active, color: AppColors.primary, size: 20),
                  ),
                  title: Text(note['title']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(note['desc']!),
                  trailing: Text(note['time']!, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                  onTap: () {
                    HapticFeedback.lightImpact();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Opening: ${note['title']}')));
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileScreen() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 60,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.person, size: 80, color: Colors.white),
            ),
            const SizedBox(height: 16),
            const Text('Rohan Sharma', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const Text('+91 98765 43210', style: TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 32),
            _buildProfileTile(Icons.edit_outlined, 'Edit Profile', () => _showDialog('Edit Profile')),
            _buildProfileTile(Icons.location_on_outlined, 'My Addresses', () => _showDialog('My Addresses')),
            _buildProfileTile(Icons.payment_outlined, 'Payment Methods', () => _showDialog('Payment Methods')),
            _buildProfileTile(Icons.help_outline, 'Support & FAQ', () => _showDialog('Support & FAQ')),
            _buildProfileTile(Icons.logout, 'Logout', _handleLogout, isDanger: true),
          ],
        ),
      ),
    );
  }

  void _showDialog(String title) {
    HapticFeedback.lightImpact();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text('Feature for $title is coming soon in the production version.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }

  void _handleLogout() {
    HapticFeedback.vibrate();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/login');
            }, 
            child: const Text('Logout', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTile(IconData icon, String title, VoidCallback onTap, {bool isDanger = false}) {
    return ListTile(
      leading: Icon(icon, color: isDanger ? AppColors.error : AppColors.primary),
      title: Text(title, style: TextStyle(color: isDanger ? AppColors.error : AppColors.textPrimary)),
      trailing: const Icon(Icons.chevron_right, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildBottomNav() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, Icons.home_rounded, 'Home'),
          _buildNavItem(1, Icons.calendar_month_rounded, 'Bookings'),
          _buildNavItem(2, Icons.notifications_rounded, 'Inbox'),
          _buildNavItem(3, Icons.person_rounded, 'Profile'),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentNavIndex == index;
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _currentNavIndex = index);
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isSelected ? AppColors.primary : AppColors.textMuted, size: 28),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: isSelected ? AppColors.primary : AppColors.textMuted, fontSize: 10, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}
