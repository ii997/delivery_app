import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../constants/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));
    
    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
    
    _animationController.forward();
    
    // Navigate after animation and auth check
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    // Wait for animation to complete
    await _animationController.forward();
    
    // Add a small delay for better UX
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (!mounted) return;
    
    // Use addPostFrameCallback to ensure we're not in the middle of a build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        
        // Navigate based on authentication status
        if (authProvider.authStatus == AuthStatus.authenticated) {
          context.go(authProvider.getHomeRoute());
        } else if (authProvider.authStatus == AuthStatus.unauthenticated) {
          context.go('/login');
        } else {
          // If auth status is still unknown, wait a bit more and try again
          Future.delayed(const Duration(milliseconds: 1000), () {
            if (mounted) {
              _navigateToNextScreen();
            }
          });
        }
      } catch (e) {
        // If there's any error, navigate to login as fallback
        debugPrint('Navigation error: $e');
        context.go('/login');
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      children: [
                        // App Logo/Icon
                        Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.textWhite,
                            borderRadius: BorderRadius.circular(60),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.local_shipping,
                            size: 60,
                            color: AppColors.primaryColor,
                          ),
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // App Name
                        const Text(
                          'Delivery App',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textWhite,
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        // App Tagline
                        const Text(
                          'Fast, Reliable, Everywhere',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textWhite,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 100),
            
            // Loading indicator
            FadeTransition(
              opacity: _fadeAnimation,
              child: const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.textWhite,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}