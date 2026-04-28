import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
class LocationPermissionDialog extends StatelessWidget {
  final VoidCallback onEnable;

  const LocationPermissionDialog({super.key, required this.onEnable});

  static Future<void> show(
      BuildContext context, {
        required VoidCallback onEnable,
      }) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => LocationPermissionDialog(onEnable: onEnable),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        elevation: 8,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 36, 28, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _CrossedLocationIcon(),

              const SizedBox(height: 22),

              const Text(
                'Location permission not enabled',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                  height: 1.3,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Please enable location permission for a better experience',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF777777),
                  height: 1.55,
                ),
              ),

              const SizedBox(height: 24),

              Divider(color: Colors.grey.shade200, height: 1, thickness: 1),

              const SizedBox(height: 18),

              GestureDetector(
                onTap: onEnable,
                behavior: HitTestBehavior.opaque,
                child: const Text(
                  'Enable device location',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4CAF50),
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CrossedLocationIcon extends StatelessWidget {
  const _CrossedLocationIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Icon(
            Icons.location_on_outlined,
            size: 74,
            color: Color(0xFF1A1A1A),
          ),
          Transform.rotate(
            angle: -0.55, // ≈ −31°
            child: Container(
              width: 6,
              height: 78,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GeofenceBreachDialog extends StatelessWidget {
  const GeofenceBreachDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const GeofenceBreachDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        elevation: 8,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 36, 28, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red.shade50,
                ),
                child: Icon(
                  Icons.location_off_rounded,
                  size: 44,
                  color: Colors.red.shade600,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Location Boundary Exceeded',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'You have moved more than 100 metres from your registered '
                    'location. Access is restricted to the authorised area.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF777777),
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => SystemNavigator.pop(),
                  icon: const Icon(Icons.exit_to_app_rounded, size: 20),
                  label: const Text(
                    'Get Back',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              // ─────────────────────────────────────────────────────────────
            ],
          ),
        ),
      ),
    );
  }
}