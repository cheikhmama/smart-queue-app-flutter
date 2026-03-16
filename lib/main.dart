import 'dart:async';
import 'package:flutter/material.dart';

void main() => runApp(const QueueSmartApp());

// ─── APP ROOT ───────────────────────────────────────────────────────────────

class QueueSmartApp extends StatelessWidget {
  const QueueSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QueueSmart',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1D9E75)),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const RootController(),
    );
  }
}

// ─── CONSTANTS ───────────────────────────────────────────────────────────────

const kAccent      = Color(0xFF1D9E75);
const kAccentLight = Color(0xFFE1F5EE);
const kAccentDark  = Color(0xFF085041);
const kAdminBg     = Color(0xFFFAECE7);
const kAdminText   = Color(0xFF993C1D);

// ─── DATA MODELS ─────────────────────────────────────────────────────────────

class AppUser {
  final String name;
  final String email;
  final String password;
  final String role; // 'user' | 'admin'
  bool isNew;

  AppUser({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.isNew = false,
  });
}

class QueueState {
  int serving;
  int lastIssued;
  List<int> history;

  QueueState({
    this.serving = 5,
    this.lastIssued = 9,
    List<int>? history,
  }) : history = history ?? [2, 3, 4, 5];

  int get waiting => (lastIssued - serving).clamp(0, 999);
}

// ─── GLOBAL STATE (simple shared state via InheritedWidget) ──────────────────

class AppState extends InheritedWidget {
  final List<AppUser> accounts;
  final QueueState queue;
  final AppUser? session;
  final int? myTicket;
  final VoidCallback onChanged;

  const AppState({
    super.key,
    required this.accounts,
    required this.queue,
    required this.session,
    required this.myTicket,
    required this.onChanged,
    required super.child,
  });

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppState>()!;

  @override
  bool updateShouldNotify(AppState old) => true;
}

// ─── ROOT STATE HOLDER ────────────────────────────────────────────────────────

class RootController extends StatefulWidget {
  const RootController({super.key});

  @override
  State<RootController> createState() => _RootControllerState();
}

class _RootControllerState extends State<RootController> {
  final List<AppUser> _accounts = [
    AppUser(name: 'Demo User',  email: 'user@demo.com',  password: '1234', role: 'user'),
    AppUser(name: 'Admin',      email: 'admin@demo.com', password: '1234', role: 'admin'),
  ];
  final QueueState _queue = QueueState();
  AppUser? _session;
  int? _myTicket;

  void _refresh() => setState(() {});

  void login(AppUser user) => setState(() { _session = user; _myTicket = null; });

  void logout() => setState(() {
    for (final a in _accounts) {
      a.isNew = false;
    }
    _session = null;
    _myTicket = null;
  });

  void signUp(String name, String email, String password) {
    final user = AppUser(name: name, email: email, password: password, role: 'user', isNew: true);
    setState(() { _accounts.add(user); });
  }

  void takeNumber() {
    setState(() { _queue.lastIssued++; _myTicket = _queue.lastIssued; });
  }

  void nextCustomer() {
    if (_queue.serving < _queue.lastIssued) {
      setState(() { _queue.serving++; _queue.history.add(_queue.serving); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppState(
      accounts: _accounts,
      queue: _queue,
      session: _session,
      myTicket: _myTicket,
      onChanged: _refresh,
      child: _RootNavigator(
        session: _session,
        myTicket: _myTicket,
        onLogin: login,
        onLogout: logout,
        onSignUp: signUp,
        onTakeNumber: takeNumber,
        onNextCustomer: nextCustomer,
        queue: _queue,
        accounts: _accounts,
      ),
    );
  }
}

class _RootNavigator extends StatefulWidget {
  final AppUser? session;
  final int? myTicket;
  final void Function(AppUser) onLogin;
  final VoidCallback onLogout;
  final void Function(String, String, String) onSignUp;
  final VoidCallback onTakeNumber;
  final VoidCallback onNextCustomer;
  final QueueState queue;
  final List<AppUser> accounts;

  const _RootNavigator({
    required this.session,
    required this.myTicket,
    required this.onLogin,
    required this.onLogout,
    required this.onSignUp,
    required this.onTakeNumber,
    required this.onNextCustomer,
    required this.queue,
    required this.accounts,
  });

  @override
  State<_RootNavigator> createState() => _RootNavigatorState();
}

class _RootNavigatorState extends State<_RootNavigator> {
  String _screen = 'splash';
  Timer? _splashTimer;

  void _goto(String screen) => setState(() => _screen = screen);

  @override
  void initState() {
    super.initState();
    _splashTimer = Timer(const Duration(milliseconds: 2200), () {
      if (mounted) {
        _goto('auth');
      }
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(_RootNavigator old) {
    super.didUpdateWidget(old);
    if (old.session == null && widget.session != null) _goto('home');
    if (old.session != null && widget.session == null) _goto('auth');
  }

  @override
  Widget build(BuildContext context) {
    final isAuth = _screen == 'auth' || _screen == 'splash';
    if (isAuth) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        body: Center(
          child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 420),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(20),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(28),
              child: _buildScreen(),
            ),
          ),
        );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _buildScreen(),
        ),
      ),
    );
  }


  Widget _buildScreen() {
    switch (_screen) {
      case 'splash':
        return const SplashScreen();
      case 'auth':
        return AuthScreen(
          accounts: widget.accounts,
          onLogin: widget.onLogin,
          onSignUp: widget.onSignUp,
        );
      case 'home':
        return HomeScreen(
          session: widget.session!,
          queue: widget.queue,
          onLogout: widget.onLogout,
          onTakeNumber: () { widget.onTakeNumber(); _goto('ticket'); },
          onGoAdmin: () => _goto('admin'),
          onGoTicket: widget.myTicket != null ? () => _goto('ticket') : null,
          myTicket: widget.myTicket,
        );
      case 'ticket':
        return TicketScreen(
          session: widget.session!,
          queue: widget.queue,
          myTicket: widget.myTicket!,
          onBack: () => _goto('home'),
        );
      case 'admin':
        return AdminScreen(
          queue: widget.queue,
          accounts: widget.accounts,
          onNextCustomer: widget.onNextCustomer,
          onBack: () => _goto('home'),
        );
      default:
        return const SplashScreen();
    }
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 1 — SPLASH
// ═══════════════════════════════════════════════════════════════════════════════

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))
      ..forward();
    _progress = Tween<double>(begin: 0, end: 1).animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kAccent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72, height: 72,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(51),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 16),
            const Text('QueueSmart',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w500,
                color: Colors.white, letterSpacing: -0.5)),
            const SizedBox(height: 6),
            Text('Efficient. Fair. Fast.',
              style: TextStyle(fontSize: 14, color: Colors.white.withAlpha(191))),
            const SizedBox(height: 24),
            SizedBox(
              width: 120,
              child: AnimatedBuilder(
                animation: _progress,
                builder: (_, __) => LinearProgressIndicator(
                  value: _progress.value,
                  backgroundColor: Colors.white.withAlpha(77),
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                  minHeight: 3,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 2 — AUTH (Login + Sign Up)
// ═══════════════════════════════════════════════════════════════════════════════

class AuthScreen extends StatefulWidget {
  final List<AppUser> accounts;
  final void Function(AppUser) onLogin;
  final void Function(String, String, String) onSignUp;

  const AuthScreen({super.key, required this.accounts, required this.onLogin, required this.onSignUp});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _showSignUp = false;

  // Login fields
  final _emailCtrl    = TextEditingController();
  final _pwCtrl       = TextEditingController();
  bool _pwVisible     = false;
  String? _loginError;

  // Sign-up fields
  final _suNameCtrl   = TextEditingController();
  final _suEmailCtrl  = TextEditingController();
  final _suPwCtrl     = TextEditingController();
  bool _suPwVisible   = false;
  String? _signUpError;
  bool _signUpSuccess = false;

  void _doLogin() {
    final e = _emailCtrl.text.trim().toLowerCase();
    final p = _pwCtrl.text;
    final user = widget.accounts.firstWhere(
      (a) => a.email == e && a.password == p,
      orElse: () => AppUser(name: '', email: '', password: '', role: ''),
    );
    if (user.name.isEmpty) {
      setState(() => _loginError = 'Invalid email or password.');
      return;
    }
    setState(() => _loginError = null);
    widget.onLogin(user);
  }

  void _doSignUp() {
    final n = _suNameCtrl.text.trim();
    final e = _suEmailCtrl.text.trim().toLowerCase();
    final p = _suPwCtrl.text;
    setState(() { _signUpError = null; _signUpSuccess = false; });

    if (n.isEmpty || e.isEmpty) {
      setState(() => _signUpError = 'Please fill all fields.');
      return;
    }
    if (p.length < 4) {
      setState(() => _signUpError = 'Password must be at least 4 characters.');
      return;
    }
    if (widget.accounts.any((a) => a.email == e)) {
      setState(() => _signUpError = 'Email already registered.');
      return;
    }
    setState(() => _signUpSuccess = true);
    Future.delayed(const Duration(milliseconds: 1400), () {
      widget.onSignUp(n, e, p);
      if (mounted) {
        setState(() {
          _showSignUp = false;
          _signUpSuccess = false;
          _signUpError = null;
          // Pre-fill email on login page
          _emailCtrl.text = e;
          _pwCtrl.clear();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return _showSignUp ? _buildSignUp() : _buildLogin();
  }

  Widget _buildLogin() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Centered logo
        const SizedBox(height: 16),
        Column(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 10),
            const Text('QueueSmart',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500)),
          ],
        ),
        const SizedBox(height: 24),

        // Error
        if (_loginError != null) ...[
          _ErrorBox(message: _loginError!),
          const SizedBox(height: 10),
        ],

        // Email
        const _FieldLabel('Email'),
        const SizedBox(height: 4),
        _InputField(controller: _emailCtrl, hint: 'you@example.com', keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 10),

        // Password
        const _FieldLabel('Password'),
        const SizedBox(height: 4),
        _PasswordField(
          controller: _pwCtrl,
          hint: '••••••••',
          visible: _pwVisible,
          onToggle: () => setState(() => _pwVisible = !_pwVisible),
        ),
        const SizedBox(height: 12),

        // Login button
        _PrimaryButton(label: 'Login', onTap: _doLogin),

        const SizedBox(height: 24),

        // Divider
        Row(children: [
          const Expanded(child: Divider()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text('no account yet?',
              style: TextStyle(fontSize: 11, color: Colors.grey[500])),
          ),
          const Expanded(child: Divider()),
        ]),
        const SizedBox(height: 12),

        // Sign-up box
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('New here? Create a free account',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              const SizedBox(height: 10),
              _OutlineButton(label: 'Sign up →', onTap: () => setState(() => _showSignUp = true)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSignUp() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Back link
        GestureDetector(
          onTap: () => setState(() { _showSignUp = false; _signUpError = null; _signUpSuccess = false; }),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.arrow_back, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text('Back to login', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text('Create account', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500)),
        const SizedBox(height: 2),
        Text('Join QueueSmart today', style: TextStyle(fontSize: 13, color: Colors.grey[600])),
        const SizedBox(height: 16),

        if (_signUpError != null) ...[_ErrorBox(message: _signUpError!), const SizedBox(height: 10)],
        if (_signUpSuccess) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: kAccentLight, borderRadius: BorderRadius.circular(8)),
            child: const Text('Account created! Logging you in…',
              style: TextStyle(fontSize: 12, color: kAccentDark)),
          ),
          const SizedBox(height: 10),
        ],

        const _FieldLabel('Name'),
        const SizedBox(height: 4),
        _InputField(controller: _suNameCtrl, hint: 'Your name'),
        const SizedBox(height: 10),

        const _FieldLabel('Email'),
        const SizedBox(height: 4),
        _InputField(controller: _suEmailCtrl, hint: 'you@example.com', keyboardType: TextInputType.emailAddress),
        const SizedBox(height: 10),

        const _FieldLabel('Password'),
        const SizedBox(height: 4),
        _PasswordField(
          controller: _suPwCtrl,
          hint: 'Min 4 characters',
          visible: _suPwVisible,
          onToggle: () => setState(() => _suPwVisible = !_suPwVisible),
        ),
        const SizedBox(height: 12),

        _PrimaryButton(label: 'Create account', onTap: _doSignUp),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 3 — HOME
// ═══════════════════════════════════════════════════════════════════════════════

class HomeScreen extends StatelessWidget {
  final AppUser session;
  final QueueState queue;
  final VoidCallback onLogout;
  final VoidCallback onTakeNumber;
  final VoidCallback onGoAdmin;
  final VoidCallback? onGoTicket;
  final int? myTicket;

  const HomeScreen({
    super.key,
    required this.session,
    required this.queue,
    required this.onLogout,
    required this.onTakeNumber,
    required this.onGoAdmin,
    this.onGoTicket,
    this.myTicket,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = session.role == 'admin';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top bar
        Row(
          children: [
            const Text('QueueSmart', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
            const SizedBox(width: 8),
            _Badge(label: isAdmin ? 'Admin' : 'User',
              bg: kAccent, fg: Colors.white),
            const Spacer(),
            _AvatarCircle(letter: session.name[0].toUpperCase(),
              bg: kAccentLight, fg: kAccentDark),
          ],
        ),
        const Divider(height: 24),

        // Stats
        Row(
          children: [
            Expanded(child: _StatCard(label: 'Now serving', value: '${queue.serving}', accent: true)),
            const SizedBox(width: 10),
            Expanded(child: _StatCard(label: 'Waiting', value: '${queue.waiting}')),
          ],
        ),
        const SizedBox(height: 12),

        // Queue dots visual
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Queue snapshot',
                style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6, runSpacing: 6,
                children: List.generate(queue.lastIssued.clamp(0, 20), (i) {
                  final num = i + 1;
                  final served = num <= queue.serving;
                  return Container(
                    width: 18, height: 18,
                    decoration: BoxDecoration(
                      color: served ? kAccent : const Color(0xFFFAC775),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
            ],
          ),
        ),

        const Spacer(),

        // Take number / view ticket
        if (myTicket != null)
          _PrimaryButton(label: 'View my ticket (#$myTicket)', onTap: onGoTicket!)
        else
          _PrimaryButton(label: 'Take a number', onTap: onTakeNumber),

        if (isAdmin) ...[
          const SizedBox(height: 8),
          _SecondaryButton(label: 'Admin panel →', onTap: onGoAdmin),
        ],

        const SizedBox(height: 8),
        TextButton(
          onPressed: onLogout,
          child: Text('Logout', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 4 — TICKET
// ═══════════════════════════════════════════════════════════════════════════════

class TicketScreen extends StatelessWidget {
  final AppUser session;
  final QueueState queue;
  final int myTicket;
  final VoidCallback onBack;

  const TicketScreen({
    super.key,
    required this.session,
    required this.queue,
    required this.myTicket,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final ahead = (myTicket - queue.serving - 1).clamp(0, 999);
    final wait  = (ahead * 3).clamp(1, 999);
    final isNext = myTicket == queue.serving + 1;
    final isNow  = myTicket <= queue.serving;

    String statusText;
    if (isNow) {
      statusText = 'Your turn now! Please proceed.';
    } else if (isNext) {
      statusText = 'You are next!';
    } else {
      statusText = 'Waiting in queue…';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top bar
        Row(
          children: [
            const Text('Your ticket', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
            const Spacer(),
            _AvatarCircle(letter: session.name[0].toUpperCase(), bg: kAccentLight, fg: kAccentDark),
          ],
        ),
        const Divider(height: 24),

        // Ticket card
        Container(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: [
              Text('Your number', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              const SizedBox(height: 8),
              Text('$myTicket',
                style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w500,
                  color: kAccent, letterSpacing: -2, height: 1)),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Column(
                    children: [
                      Text('$ahead',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                      Text('Ahead of you',
                        style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                    ],
                  )),
                  Container(width: 1, height: 40, color: Colors.grey[200]),
                  Expanded(child: Column(
                    children: [
                      Text('$wait',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                      Text('Est. wait (min)',
                        style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                    ],
                  )),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Status row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: kAccentLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              _PulsingDot(),
              const SizedBox(width: 10),
              Text(statusText,
                style: const TextStyle(fontSize: 13, color: kAccentDark)),
            ],
          ),
        ),

        const Spacer(),
        _SecondaryButton(label: '← Back to home', onTap: onBack),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 5 — ADMIN
// ═══════════════════════════════════════════════════════════════════════════════

class AdminScreen extends StatelessWidget {
  final QueueState queue;
  final List<AppUser> accounts;
  final VoidCallback onNextCustomer;
  final VoidCallback onBack;

  const AdminScreen({
    super.key,
    required this.queue,
    required this.accounts,
    required this.onNextCustomer,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final recent = queue.history.reversed.take(6).toList();
    final allUsers = [
      ...accounts.where((a) => a.role == 'admin'),
      ...accounts.where((a) => a.role == 'user'),
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top bar
          Row(
            children: [
              const Text('Admin panel', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
              const Spacer(),
              Container(
                width: 32, height: 32,
                decoration: const BoxDecoration(color: kAdminBg, shape: BoxShape.circle),
                child: const Center(
                  child: Text('A', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: kAdminText)),
                ),
              ),
            ],
          ),
          const Divider(height: 20),

          // Serving number
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text('Currently serving', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                const SizedBox(height: 4),
                Text('${queue.serving}',
                  style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w500,
                    color: kAccent, letterSpacing: -2, height: 1)),
              ],
            ),
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(child: _StatCard(label: 'In queue',     value: '${queue.waiting}')),
              const SizedBox(width: 10),
              Expanded(child: _StatCard(label: 'Last issued', value: '${queue.lastIssued}')),
            ],
          ),
          const SizedBox(height: 12),

          // Next customer button
          _PrimaryButton(label: 'Next customer →', onTap: onNextCustomer),
          const SizedBox(height: 12),

          // History
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Recently served', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: recent.asMap().entries.map((e) {
                    final isLatest = e.key == 0;
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: isLatest ? kAccentLight : Colors.grey[100],
                        borderRadius: BorderRadius.circular(20),
                        border: isLatest ? null : Border.all(color: Colors.grey.shade200),
                      ),
                      child: Text('#${e.value}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isLatest ? kAccentDark : Colors.grey[600],
                        )),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // User list
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Registered users', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: kAccentLight, borderRadius: BorderRadius.circular(20)),
                      child: Text('${allUsers.length} users',
                        style: const TextStyle(fontSize: 11, color: kAccentDark)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...allUsers.map((u) => _UserRow(user: u)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          _SecondaryButton(label: '← Back to home', onTap: onBack),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SHARED WIDGETS
// ═══════════════════════════════════════════════════════════════════════════════

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) => Text(text,
    style: TextStyle(fontSize: 12, color: Colors.grey[600]));
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;

  const _InputField({required this.controller, required this.hint, this.keyboardType});

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: keyboardType,
    style: const TextStyle(fontSize: 14),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 0.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: kAccent, width: 1),
      ),
    ),
  );
}

class _PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool visible;
  final VoidCallback onToggle;

  const _PasswordField({
    required this.controller,
    required this.hint,
    required this.visible,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    obscureText: !visible,
    style: const TextStyle(fontSize: 14),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      suffixIcon: IconButton(
        icon: Icon(visible ? Icons.visibility : Icons.visibility_off,
          size: 18, color: Colors.grey[400]),
        onPressed: onToggle,
        splashRadius: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 0.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: kAccent, width: 1),
      ),
    ),
  );
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PrimaryButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: kAccent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        elevation: 0,
      ),
      child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
    ),
  );
}

class _OutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _OutlineButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: kAccent,
        side: const BorderSide(color: kAccent, width: 0.5),
        padding: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
    ),
  );
}

class _SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SecondaryButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.black87,
        side: BorderSide(color: Colors.grey.shade300, width: 0.5),
        padding: const EdgeInsets.symmetric(vertical: 11),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        backgroundColor: Colors.grey[50],
      ),
      child: Text(label, style: const TextStyle(fontSize: 14)),
    ),
  );
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final bool accent;

  const _StatCard({required this.label, required this.value, this.accent = false});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.grey[50],
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
        const SizedBox(height: 4),
        Text(value,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w500,
            color: accent ? kAccent : Colors.black87,
          )),
      ],
    ),
  );
}

class _Badge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _Badge({required this.label, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: fg)),
  );
}

class _AvatarCircle extends StatelessWidget {
  final String letter;
  final Color bg;
  final Color fg;

  const _AvatarCircle({required this.letter, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) => Container(
    width: 32, height: 32,
    decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
    child: Center(
      child: Text(letter,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: fg)),
    ),
  );
}

class _ErrorBox extends StatelessWidget {
  final String message;
  const _ErrorBox({required this.message});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFFCEBEB),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(message, style: const TextStyle(fontSize: 12, color: Color(0xFFE24B4A))),
  );
}

class _UserRow extends StatelessWidget {
  final AppUser user;
  const _UserRow({required this.user});

  @override
  Widget build(BuildContext context) {
    final isAdmin = user.role == 'admin';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
              color: isAdmin ? kAdminBg : kAccentLight,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(user.name[0].toUpperCase(),
                style: TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w500,
                  color: isAdmin ? kAdminText : kAccentDark,
                )),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(user.name,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis),
                    ),
                    if (user.isNew) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(20)),
                        child: const Text('new', style: TextStyle(fontSize: 9, color: Colors.white)),
                      ),
                    ],
                  ],
                ),
                Text(user.email,
                  style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                  overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: isAdmin ? kAdminBg : Colors.grey[100],
              borderRadius: BorderRadius.circular(20),
              border: isAdmin ? null : Border.all(color: Colors.grey.shade200),
            ),
            child: Text(user.role,
              style: TextStyle(
                fontSize: 10,
                color: isAdmin ? kAdminText : Colors.grey[600],
              )),
          ),
        ],
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 1.0, end: 0.3).animate(_ctrl);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _anim,
    builder: (_, __) => Opacity(
      opacity: _anim.value,
      child: Container(
        width: 8, height: 8,
        decoration: const BoxDecoration(color: kAccent, shape: BoxShape.circle),
      ),
    ),
  );
}
