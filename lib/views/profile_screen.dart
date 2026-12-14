
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/auth_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const Color accent = Color(0xFF247C91);
  static const Color textColor = Color(0xFF183B4A);
  static const Color secondaryColor = Color(0xFF526D78);

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthProvider>().logout();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white,
        ),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF3FAFC),
      appBar: AppBar(
        title: const Text(
          'My Profile',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: textColor,
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFEAF6FF),
              Color(0xFFD5EDF3),
              Color(0xFFF3FAFC),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User information
                _buildCard(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: const Color(0xFFD9EFF3),
                        child: const Icon(
                          Icons.person_outline,
                          size: 32,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.displayName ?? 'FunLife User',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              user?.email ?? 'No email available',
                              style: const TextStyle(
                                fontSize: 12,
                                color: secondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                _buildSectionTitle('Connection Status'),
                const SizedBox(height: 12),

                // Network connection status
                _buildCard(
                  child: const ConnectionStatus(),
                ),

                const SizedBox(height: 24),

                _buildSectionTitle('Data Synchronisation'),
                const SizedBox(height: 12),

                _buildCard(
                  child: const Row(
                    children: [
                      Icon(
                        Icons.cloud_sync_outlined,
                        color: accent,
                        size: 27,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Firestore Offline Support',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: textColor,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Your previously loaded activities '
                              'and favorites can be accessed '
                              'using Firestore local cache.',
                              style: TextStyle(
                                fontSize: 12,
                                color: secondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Logout
                _buildSectionTitle('Account'),
                const SizedBox(height: 12),

                _buildCard(
                  child: InkWell(
                    onTap: () async {
                      final shouldLogout = await showDialog<bool>(
                        context: context,
                        builder: (dialogContext) {
                          return AlertDialog(
                            title: const Text('Logout'),
                            content: const Text(
                              'Are you sure you want to logout?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(
                                    dialogContext,
                                    false,
                                  );
                                },
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(
                                    dialogContext,
                                    true,
                                  );
                                },
                                child: const Text(
                                  'Logout',
                                  style: TextStyle(
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );

                      if (shouldLogout == true &&
                          context.mounted) {
                        await _logout(context);
                      }
                    },
                    child: const Row(
                      children: [
                        Icon(
                          Icons.logout,
                          color: Colors.redAccent,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Logout',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.redAccent,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: secondaryColor,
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
    );
  }
}

// Connection status widget
class ConnectionStatus extends StatefulWidget {
  const ConnectionStatus({super.key});

  @override
  State<ConnectionStatus> createState() =>
      _ConnectionStatusState();
}

class _ConnectionStatusState extends State<ConnectionStatus> {
  final Connectivity _connectivity = Connectivity();

  StreamSubscription<List<ConnectivityResult>>?
      _connectivitySubscription;

  bool _isChecking = true;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();

    // Check the current network connection.
    _checkConnection();

    // Listen for network changes.
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen(
      (results) {
        _checkConnection(results);
      },
    );
  }

  Future<void> _checkConnection([
    List<ConnectivityResult>? results,
  ]) async {
    try {
      final connectionResults =
          results ?? await _connectivity.checkConnectivity();

      final isConnected = connectionResults.any(
        (result) => result != ConnectivityResult.none,
      );

      if (!mounted) return;

      setState(() {
        _isConnected = isConnected;
        _isChecking = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isConnected = false;
        _isChecking = false;
      });
    }
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (_isChecking)
          const SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: ProfileScreen.accent,
            ),
          )
        else
          Icon(
            _isConnected ? Icons.wifi : Icons.wifi_off,
            color: _isConnected ? Colors.green : Colors.orange,
            size: 26,
          ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isChecking
                    ? 'Checking connection...'
                    : _isConnected
                        ? 'Network Available'
                        : 'Offline',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ProfileScreen.textColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _isChecking
                    ? 'Checking network connection.'
                    : _isConnected
                        ? 'A network connection is detected.'
                        : 'No network connection detected.',
                style: const TextStyle(
                  fontSize: 12,
                  color: ProfileScreen.secondaryColor,
                ),
              ),
            ],
          ),
        ),

        if (!_isChecking)
          Icon(
            _isConnected
                ? Icons.check_circle
                : Icons.info_outline,
            color: _isConnected ? Colors.green : Colors.orange,
          ),
      ],
    );
  }
}
