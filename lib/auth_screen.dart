import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'auth_service.dart';
import 'theme/app_theme.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();

  bool _isLogin = true;
  String _email = '';
  String _password = '';
  String _name = '';
  String _role = 'Student';
  bool _isLoading = false;
  bool _obscurePassword = true;

  late AnimationController _animController;
  late Animation<double> _fadeIn;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      setState(() => _isLoading = true);

      try {
        if (_isLogin) {
          final user =
              await _authService.signInWithEmailAndPassword(_email, _password);
          if (user != null && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Login Successful!'),
                  backgroundColor: AppTheme.successGreen),
            );
          }
        } else {
          final user = await _authService.signUpWithEmailAndPassword(
              _email, _password, _name, _role);
          if (user != null && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('Account Created Successfully! Logging in...'),
                  backgroundColor: AppTheme.successGreen),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Authentication failed: ${e.toString()}'),
                backgroundColor: AppTheme.errorRed),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  // ─── Glassmorphic Input Field ─────────────────────────────────
  Widget _buildGlassField({
    required String label,
    required IconData icon,
    bool isPassword = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    void Function(String?)? onSaved,
  }) {
    return TextFormField(
      style: GoogleFonts.outfit(color: Colors.white, fontSize: 14),
      obscureText: isPassword ? _obscurePassword : false,
      keyboardType: keyboardType,
      validator: validator,
      onSaved: onSaved,
      decoration: InputDecoration(
        labelText: label,
        labelStyle:
            GoogleFonts.outfit(color: Colors.white70, fontSize: 13),
        floatingLabelStyle:
            GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, color: Colors.white70, size: 20),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: Colors.white54,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              )
            : null,
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.inputRadius),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.inputRadius),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.inputRadius),
          borderSide: const BorderSide(color: Colors.white, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.inputRadius),
          borderSide: BorderSide(color: Colors.red.shade200),
        ),
        errorStyle: GoogleFonts.outfit(color: Colors.red.shade200, fontSize: 11),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 600;
          final cardWidth = isWide ? 420.0 : constraints.maxWidth * 0.9;

          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.primaryGradientStart, AppTheme.backgroundSpace, AppTheme.primaryGradientEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                // ─── Decorative circles ──────────────
                Positioned(
                  top: -60,
                  right: -60,
                  child: Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.06),
                    ),
                  ),
                ),
                Positioned(
                  bottom: -80,
                  left: -40,
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.04),
                    ),
                  ),
                ),
                Positioned(
                  top: constraints.maxHeight * 0.35,
                  left: -30,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.05),
                    ),
                  ),
                ),
                // ─── Main content ────────────────────
                Center(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(
                      vertical: isWide ? 40 : 24,
                    ),
                    child: FadeTransition(
                      opacity: _fadeIn,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // ─── App branding ────────────
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.12),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.2)),
                            ),
                            child: Icon(
                              _isLogin
                                  ? Icons.auto_awesome_rounded
                                  : Icons.person_add_rounded,
                              size: 40,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Smart Attendance',
                            style: GoogleFonts.outfit(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isLogin
                                ? 'Welcome back! Sign in to continue'
                                : 'Create your account to get started',
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // ─── Frosted Glass Card ──────
                          SizedBox(
                            width: cardWidth,
                            child: ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppTheme.cardRadius),
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                                child: Container(
                                  padding: const EdgeInsets.all(28),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(
                                        AppTheme.cardRadius),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.2),
                                    ),
                                  ),
                                  child: Form(
                                    key: _formKey,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _isLogin ? 'Sign In' : 'Sign Up',
                                          style: GoogleFonts.outfit(
                                            fontSize: 22,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(height: 24),

                                        // ─── Name field (signup only)
                                        if (!_isLogin) ...[
                                          _buildGlassField(
                                            label: 'Full Name',
                                            icon: Icons.person_outline_rounded,
                                            validator: (value) =>
                                                value == null || value.isEmpty
                                                    ? 'Please enter your name'
                                                    : null,
                                            onSaved: (value) =>
                                                _name = value!,
                                          ),
                                          const SizedBox(height: 16),
                                        ],

                                        // ─── Email
                                        _buildGlassField(
                                          label: 'Email Address',
                                          icon: Icons.email_outlined,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          validator: (value) => value == null ||
                                                  !value.contains('@')
                                              ? 'Enter a valid email'
                                              : null,
                                          onSaved: (value) => _email = value!,
                                        ),
                                        const SizedBox(height: 16),

                                        // ─── Password
                                        _buildGlassField(
                                          label: 'Password',
                                          icon: Icons.lock_outline_rounded,
                                          isPassword: true,
                                          validator: (value) => value == null ||
                                                  value.length < 6
                                              ? 'Min 6 characters'
                                              : null,
                                          onSaved: (value) =>
                                              _password = value!,
                                        ),
                                        const SizedBox(height: 16),

                                        // ─── Role dropdown (signup only)
                                        if (!_isLogin) ...[
                                          DropdownButtonFormField<String>(
                                            dropdownColor: AppTheme.surfaceSpace
                                                .withOpacity(0.95),
                                            style: GoogleFonts.outfit(
                                                color: Colors.white,
                                                fontSize: 14),
                                            decoration: InputDecoration(
                                              labelText: 'Role',
                                              labelStyle: GoogleFonts.outfit(
                                                  color: Colors.white70,
                                                  fontSize: 13),
                                              prefixIcon: const Icon(
                                                  Icons.badge_outlined,
                                                  color: Colors.white70,
                                                  size: 20),
                                              filled: true,
                                              fillColor: Colors.white
                                                  .withOpacity(0.08),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        AppTheme.inputRadius),
                                                borderSide: BorderSide(
                                                    color: Colors.white
                                                        .withOpacity(0.2)),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        AppTheme.inputRadius),
                                                borderSide: BorderSide(
                                                    color: Colors.white
                                                        .withOpacity(0.2)),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        AppTheme.inputRadius),
                                                borderSide: const BorderSide(
                                                    color: Colors.white,
                                                    width: 1.5),
                                              ),
                                            ),
                                            iconEnabledColor: Colors.white70,
                                            initialValue: _role,
                                            items: ['Student', 'Teacher']
                                                .map((role) =>
                                                    DropdownMenuItem(
                                                      value: role,
                                                      child: Text(role),
                                                    ))
                                                .toList(),
                                            onChanged: (value) =>
                                                setState(() => _role = value!),
                                          ),
                                          const SizedBox(height: 8),
                                        ],

                                        const SizedBox(height: 8),

                                        // ─── Submit Button
                                        _isLoading
                                            ? const Padding(
                                                padding: EdgeInsets.all(12),
                                                child:
                                                    CircularProgressIndicator(
                                                  color: Colors.white,
                                                  strokeWidth: 2.5,
                                                ),
                                              )
                                            : SizedBox(
                                                width: double.infinity,
                                                height: 52,
                                                child: DecoratedBox(
                                                  decoration: BoxDecoration(
                                                    color: AppTheme.accentCyan,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            AppTheme
                                                                .buttonRadius),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: AppTheme.accentCyan
                                                            .withOpacity(0.4),
                                                        blurRadius: 12,
                                                        offset: const Offset(
                                                            0, 4),
                                                      ),
                                                    ],
                                                  ),
                                                  child: ElevatedButton(
                                                    onPressed: _submit,
                                                    style: ElevatedButton
                                                        .styleFrom(
                                                      backgroundColor:
                                                          Colors.transparent,
                                                      shadowColor:
                                                          Colors.transparent,
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                    AppTheme
                                                                        .buttonRadius),
                                                      ),
                                                    ),
                                                    child: Text(
                                                      _isLogin
                                                          ? 'Sign In'
                                                          : 'Create Account',
                                                      style:
                                                          GoogleFonts.outfit(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: AppTheme.backgroundSpace,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // ─── Toggle login / signup ───
                          const SizedBox(height: 20),
                          TextButton(
                            onPressed: () =>
                                setState(() => _isLogin = !_isLogin),
                            child: Text.rich(
                              TextSpan(
                                text: _isLogin
                                    ? "Don't have an account? "
                                    : 'Already have an account? ',
                                style: GoogleFonts.outfit(
                                    color: Colors.white60, fontSize: 13),
                                children: [
                                  TextSpan(
                                    text: _isLogin ? 'Sign Up' : 'Sign In',
                                    style: GoogleFonts.outfit(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
