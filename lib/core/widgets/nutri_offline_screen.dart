import 'package:material_ui/material_ui.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/di/injection_container.dart';
import 'package:nutrivision/core/network/network_info.dart';
import 'package:nutrivision/core/theme/app_theme_colors.dart';

class NutriOfflineScreen extends StatefulWidget {
  final Future<bool> Function()? checkConnection;

  const NutriOfflineScreen({super.key, this.checkConnection});

  @override
  State<NutriOfflineScreen> createState() => _NutriOfflineScreenState();
}

class _NutriOfflineScreenState extends State<NutriOfflineScreen> {
  bool _retrying = false;

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    final connected =
        await (widget.checkConnection?.call() ?? sl<NetworkInfo>().isConnected);
    if (!mounted) return;
    setState(() => _retrying = false);
    if (connected) {
      Navigator.maybePop(context);
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Still offline. Please try again.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.nutriBackground,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 88,
                  height: 88,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.nutriIconTint,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Text('📡', style: TextStyle(fontSize: 42)),
                ),
                const SizedBox(height: 17),
                Text(
                  "You're offline",
                  style: TextStyle(
                    color: context.nutriTextPrimary,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 11),
                Text(
                  'Check your connection and try again.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: context.nutriTextSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 13),
                ElevatedButton(
                  onPressed: _retrying ? null : _retry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(76, 45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: _retrying
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Retry',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                const SizedBox(height: 9),
                TextButton(
                  onPressed: () => Navigator.maybePop(context),
                  child: const Text(
                    'Go Back',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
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
