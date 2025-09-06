import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/theme.dart';
import '../../../../core/routing/routing.dart';
import '../../../../shared/bloc/bloc.dart';

class GuestSetupScreen extends StatefulWidget {
  const GuestSetupScreen({super.key});

  @override
  State<GuestSetupScreen> createState() => _GuestSetupScreenState();
}

class _GuestSetupScreenState extends State<GuestSetupScreen> {
  final _displayNameController = TextEditingController();
  
  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  void _handleContinueAsGuest() {
    context.read<AuthBloc>().add(const GuestModeRequested());
  }

  void _handleGoToLogin() {
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            context.go(AppRoutes.home);
          } else if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        child: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding: AppSizes.paddingXL,
              child: Column(
                children: [
                  // Back button
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      onPressed: () => context.go(AppRoutes.login),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Parrot illustration
                        Container(
                          width: AppSizes.parrotCharacterSizeLarge,
                          height: AppSizes.parrotCharacterSizeLarge,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.pets,
                            size: AppSizes.iconXXL * 1.5,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: AppSizes.spacingXXL),
                        
                        Text(
                          'Welcome!',
                          style: AppTextStyles.displayLarge.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppSizes.spacingM),
                        
                        Text(
                          'Start your parrot training journey',
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSizes.spacingXXXL),
                        
                        // Guest setup card
                        Container(
                          padding: AppSizes.paddingXL,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(AppSizes.borderRadiusXL),
                            boxShadow: [AppShadows.cardShadow],
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.person_outline,
                                size: AppSizes.iconXL,
                                color: AppColors.primary,
                              ),
                              const SizedBox(height: AppSizes.spacingL),
                              
                              Text(
                                'Guest Mode',
                                style: AppTextStyles.headlineMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: AppSizes.spacingM),
                              
                              Text(
                                'Try the app without creating an account. Your data will be stored locally on this device.',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: AppSizes.spacingXL),
                              
                              // Features list
                              Column(
                                children: [
                                  _buildFeatureItem(
                                    icon: Icons.mic,
                                    title: 'Record Phrases',
                                    description: 'Create custom training phrases',
                                  ),
                                  const SizedBox(height: AppSizes.spacingM),
                                  _buildFeatureItem(
                                    icon: Icons.play_arrow,
                                    title: 'Training Sessions',
                                    description: 'Start interactive training sessions',
                                  ),
                                  const SizedBox(height: AppSizes.spacingM),
                                  _buildFeatureItem(
                                    icon: Icons.analytics,
                                    title: 'Track Progress',
                                    description: 'Monitor your parrot\'s learning',
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSizes.spacingXXL),
                              
                              BlocBuilder<AuthBloc, AuthState>(
                                builder: (context, state) {
                                  final isLoading = state is AuthLoading;
                                  return SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: isLoading ? null : _handleContinueAsGuest,
                                      child: isLoading
                                          ? const SizedBox(
                                              height: 20,
                                              width: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor: AlwaysStoppedAnimation<Color>(
                                                  Colors.white,
                                                ),
                                              ),
                                            )
                                          : const Text('Continue as Guest'),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSizes.spacingXL),
                        
                        // Login option
                        TextButton(
                          onPressed: _handleGoToLogin,
                          child: Text(
                            'Already have an account? Sign In',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                              decorationColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Footer note
                  Container(
                    padding: AppSizes.paddingM,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppSizes.borderRadiusM),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Colors.white,
                          size: AppSizes.iconS,
                        ),
                        const SizedBox(width: AppSizes.spacingM),
                        Expanded(
                          child: Text(
                            'Guest mode data is not backed up. Create an account to sync across devices.',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppSizes.borderRadiusM),
          ),
          child: Icon(
            icon,
            size: AppSizes.iconM,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: AppSizes.spacingL),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                description,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}