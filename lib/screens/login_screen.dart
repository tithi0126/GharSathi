import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Required for input formatters
import 'package:lottie/lottie.dart';
import 'package:animate_do/animate_do.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  bool _isOtpSent = false;
  bool _isLoading = false;
  bool _isVerified = false;
  
  late AnimationController _broomController;
  late Animation<Offset> _broomAnimation;
  
  // Dust particles data
  final List<Point<double>> _dustParticles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _broomController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    
    _broomAnimation = Tween<Offset>(
      begin: const Offset(0, -2.0), // Off-screen top
      end: const Offset(0, 2.0),   // Off-screen bottom
    ).animate(CurvedAnimation(
      parent: _broomController,
      curve: Curves.easeInOutSine,
    ));

    // Listen to animation to update dust particles
    _broomController.addListener(() {
      setState(() {});
    });

    _generateDust();
  }

  void _generateDust() {
    _dustParticles.clear();
    for (int i = 0; i < 40; i++) {
      _dustParticles.add(Point(
        _random.nextDouble(), // x (0.0 to 1.0)
        _random.nextDouble(), // y (0.0 to 1.0)
      ));
    }
  }

  @override
  void dispose() {
    _broomController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _sendOtp() async {
    if (_phoneController.text.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter exactly 10 digits')),
      );
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _isLoading = false;
      _isOtpSent = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('OTP sent to your mobile (Demo: 123456)')),
    );
  }

  void _verifyOtp() async {
    if (_otpController.text != '123456') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid OTP. Use 123456')),
      );
      return;
    }

    setState(() {
      _isVerified = true;
    });

    // Start broom animation
    await _broomController.forward();
    
    await Future.delayed(const Duration(milliseconds: 200));
    
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Login UI
          if (!_isVerified)
            SingleChildScrollView(
              child: Container(
                height: MediaQuery.of(context).size.height,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 80),
                    Center(
                      child: FadeInDown(
                        child: Lottie.network(
                          'https://assets1.lottiefiles.com/private_files/lf30_m6j5ig3a.json',
                          height: 250,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.cleaning_services, size: 100, color: AppColors.primary);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    FadeInLeft(
                      delay: const Duration(milliseconds: 300),
                      child: Text('Welcome back', style: Theme.of(context).textTheme.displayLarge),
                    ),
                    const SizedBox(height: 8),
                    FadeInLeft(
                      delay: const Duration(milliseconds: 400),
                      child: Text('Login to continue to Ghar Sathi', style: Theme.of(context).textTheme.bodyLarge),
                    ),
                    const SizedBox(height: 40),
                    if (!_isOtpSent) ...[
                      FadeInUp(
                        child: TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(
                            hintText: 'Mobile Number',
                            counterText: "",
                            prefixText: "+91 ",
                            prefixIcon: Icon(Icons.phone_android, color: AppColors.textMuted),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FadeInUp(
                        delay: const Duration(milliseconds: 200),
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _sendOtp,
                          child: _isLoading 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Send OTP'),
                        ),
                      ),
                    ] else ...[
                      FadeInUp(
                        child: TextField(
                          controller: _otpController,
                          keyboardType: TextInputType.number,
                          maxLength: 6,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 24, letterSpacing: 8, fontWeight: FontWeight.bold, color: AppColors.primary),
                          decoration: const InputDecoration(hintText: '000000', counterText: ''),
                        ),
                      ),
                      const SizedBox(height: 24),
                      FadeInUp(
                        delay: const Duration(milliseconds: 200),
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _verifyOtp,
                          child: _isLoading 
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Verify & Login'),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: TextButton(
                          onPressed: () => setState(() => _isOtpSent = false),
                          child: const Text('Change Number', style: TextStyle(color: AppColors.primary)),
                        ),
                      ),
                    ],
                    const Spacer(),
                  ],
                ),
              ),
            ),
          
          // Verification Sweep UI
          if (_isVerified)
            Container(
              color: AppColors.background,
              child: Stack(
                children: [
                  // Dust Particles
                  ..._dustParticles.where((p) {
                    double broomY = _broomController.value;
                    return p.y > broomY; 
                  }).map((p) => Positioned(
                    left: p.x * MediaQuery.of(context).size.width,
                    top: p.y * MediaQuery.of(context).size.height,
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(color: Colors.brown.withOpacity(0.3), shape: BoxShape.circle),
                    ),
                  )),

                  Center(
                    child: Opacity(
                      opacity: _broomController.value.clamp(0.0, 1.0),
                      child: Text(
                        'CLEANED!',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(color: AppColors.primary.withOpacity(0.05), fontSize: 60),
                      ),
                    ),
                  ),

                  // Sweeping Broom
                  Align(
                    alignment: Alignment.center,
                    child: SlideTransition(
                      position: _broomAnimation,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.rotate(
                            angle: pi,
                            child: const Icon(Icons.cleaning_services_rounded, size: 150, color: AppColors.primary),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 200,
                            height: 6,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
