import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:hypercut/services/subscription_service.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  bool _isLoading = false;
  String? _errorMessage;
  List<Package> _packages = [];

  @override
  void initState() {
    super.initState();
    _loadOfferings();
  }

  void _loadOfferings() {
    setState(() {
      _packages = SubscriptionService().offerings;
    });

    if (_packages.isEmpty) {
      // Create mockup packages driven by RevenueCat structure to guarantee dynamic purchase states
      _packages = [
        Package(
          "weekly_pro",
          PackageType.weekly,
          StoreProduct(
            "weekly_pro_id",
            "Weekly Creator Pass",
            "Unlock unlimited cloud recommendations & HD on-device outputs.",
            4.99,
            "\$4.99",
            "USD",
          ),
          const PresentedOfferingContext(
            "pro_offering",
            null,
            null,
          ),
        ),
        Package(
          "monthly_pro",
          PackageType.monthly,
          StoreProduct(
            "monthly_pro_id",
            "Monthly Pro Star",
            "Complete freedom. Unlimited offline cuts & hybrid AI extracts.",
            14.99,
            "\$14.99",
            "USD",
          ),
          const PresentedOfferingContext(
            "pro_offering",
            null,
            null,
          ),
        ),
      ];
    }
  }

  Future<void> _handlePurchase(Package package) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final success = await SubscriptionService().purchasePackage(package);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("🚀 WELCOME TO PRO CREATOR LEVEL! Unlimited pipeline unlocked."),
            backgroundColor: Color(0xFF00FF66),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().contains("UserCancelledException") 
              ? "Purchase cancelled by user." 
              : "Purchase failed: $e";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleRestore() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final success = await SubscriptionService().restorePurchases();
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("✨ Subscription details restored successfully!"),
              backgroundColor: Color(0xFF00FF66),
            ),
          );
          context.pop();
        } else {
          setState(() {
            _errorMessage = "No active subscription matches your store credentials.";
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Restore failed: $e";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF07080B),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white, size: 28),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Glitchy Logo design
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFF00FF66), width: 2),
                    color: const Color(0xFF0D0E15),
                  ),
                  child: const Text(
                    "⚡ HYPERCUT PRO ⚡",
                    style: TextStyle(
                      fontFamily: 'Montserrat',
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      color: Color(0xFF00FF66),
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Go Pro. No Cloud Limits.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Run speech-to-text offline locally & cut talking heads infinitely.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 32),

              // Feature comparisons
              _buildFeatureComparisonRow("Unlimited Local 9:16 Exports", true),
              _buildFeatureComparisonRow("On-Device Whisper STT Inference", true),
              _buildFeatureComparisonRow("Hybrid Gemini AI Highlight Extractor", true),
              _buildFeatureComparisonRow("HD & Ultra-Smooth Render Output", true),
              _buildFeatureComparisonRow("Instant Multi-Platform Direct Share", true),
              _buildFeatureComparisonRow("No restrictive credit usage or bills", true),

              const SizedBox(height: 36),
              
              if (_errorMessage != null) ...[
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
              ],

              const Text(
                "SELECT YOUR CREATOR PASS:",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white54,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),

              // Packages Selector list
              ..._packages.map((pkg) {
                final isWeekly = pkg.packageType == PackageType.weekly;
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D0E15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isWeekly ? const Color(0xFF8A2BE2) : const Color(0xFF00FF66),
                      width: 2,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _isLoading ? null : () => _handlePurchase(pkg),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          Icon(
                            isWeekly ? Icons.bolt : Icons.workspace_premium,
                            color: isWeekly ? const Color(0xFF8A2BE2) : const Color(0xFF00FF66),
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pkg.storeProduct.title,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  pkg.storeProduct.description,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            pkg.storeProduct.priceString,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: isWeekly ? const Color(0xFF8A2BE2) : const Color(0xFF00FF66),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 16),

              if (_isLoading)
                const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00FF66)),
                  ),
                )
              else
                ElevatedButton(
                  onPressed: () {
                    // Purchase standard monthly by default if clicked giant button
                    final monthlyPkg = _packages.firstWhere(
                      (p) => p.packageType == PackageType.monthly,
                      orElse: () => _packages.first,
                    );
                    _handlePurchase(monthlyPkg);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00FF66),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: const BeveledRectangleBorder(),
                    elevation: 8,
                  ),
                  child: const Text(
                    "UNLOCK UNLIMITED PRO NOW",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      letterSpacing: 1,
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              // Legal information & Restores
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: _handleRestore,
                    child: const Text(
                      "Restore Purchase",
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ),
                  const Text("|", style: TextStyle(color: Colors.white24)),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      "Privacy Policy",
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ),
                  const Text("|", style: TextStyle(color: Colors.white24)),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      "Terms of Use",
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureComparisonRow(String text, bool isPro) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(
            isPro ? Icons.check_circle : Icons.cancel,
            color: isPro ? const Color(0xFF00FF66) : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
