
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:nutrivision/features/food_analysis/presentation/cubit/barcode_lookup_cubit.dart';
import 'package:nutrivision/l10n/app_localizations.dart';

class BarcodeScannerScreen extends StatefulWidget {
  const BarcodeScannerScreen({
    super.key,
  });

  @override
  State<BarcodeScannerScreen> createState() =>
      _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState
    extends State<BarcodeScannerScreen> {
  final MobileScannerController _controller =
  MobileScannerController(
    facing: CameraFacing.back,

    detectionSpeed: DetectionSpeed.noDuplicates,

    formats: const [
      BarcodeFormat.ean8,
      BarcodeFormat.ean13,
      BarcodeFormat.upcA,
      BarcodeFormat.itf14,
    ],

    returnImage: false,
  );

  bool _hasScanned = false;
  bool _cameraActionInProgress = false;

  Future<void> _onDetect(
      BarcodeCapture capture,
      ) async {
    if (!mounted || _hasScanned) return;

    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue?.trim();

      if (value == null || value.isEmpty) {
        continue;
      }

      // Validate barcode format and checksum.
      if (!BarcodeLookupCubit.isValidBarcode(value)) {
        continue;
      }

      // Prevent duplicate scanner callbacks.
      _hasScanned = true;

      try {
        await _controller.stop();
      } catch (_) {
        // The camera may already be stopped.
      }

      if (!mounted) return;

      if (ModalRoute.of(context)?.isCurrent != true) {
        return;
      }

      // Return the barcode to the lookup screen.
      Navigator.of(context).pop(value);

      return;
    }
  }

  Future<void> _runCameraAction(
      Future<void> Function() action,
      ) async {
    if (_hasScanned || _cameraActionInProgress) {
      return;
    }

    setState(() {
      _cameraActionInProgress = true;
    });

    try {
      await action();
    } catch (_) {
      if (!mounted) return;

      final l10n = AppLocalizations.of(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.cameraActionFailed),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _cameraActionInProgress = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _hasScanned = true;

    unawaited(_controller.dispose());

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    const accentColor = Color(0xFF4FE5AB);

    return Scaffold(
      backgroundColor: const Color(0xFF101411),

      appBar: AppBar(
        backgroundColor: const Color(0xFF101411),
        foregroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,

        title: Text(
          l10n.scanBarcode,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),

      body: SafeArea(
        top: false,

        child: Column(
          children: [
            // Camera preview.
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  20, 12, 20, 0,
                ),

                child: ClipRRect(
                  borderRadius:
                  BorderRadius.circular(24),

                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final scanWindow =
                      Rect.fromCenter(
                        center: Offset(
                          constraints.maxWidth / 2,
                          constraints.maxHeight / 2,
                        ),

                        width:
                        constraints.maxWidth * 0.82,

                        height:
                        (constraints.maxHeight * 0.42)
                            .clamp(1.0, 170.0)
                            .toDouble(),
                      );

                      return Stack(
                        fit: StackFit.expand,

                        children: [
                          MobileScanner(
                            controller: _controller,

                            fit: BoxFit.cover,

                            scanWindow: scanWindow,

                            onDetect: (capture) {
                              unawaited(
                                _onDetect(capture),
                              );
                            },

                            errorBuilder:
                                (context, error) {
                              return ColoredBox(
                                color:
                                const Color(0xFF242B26),

                                child: Center(
                                  child: Padding(
                                    padding:
                                    const EdgeInsets.all(
                                      24,
                                    ),

                                    child: Column(
                                      mainAxisSize:
                                      MainAxisSize.min,

                                      children: [
                                        const Icon(
                                          Icons
                                              .no_photography_outlined,

                                          size: 54,
                                          color: Colors.white70,
                                        ),

                                        const SizedBox(
                                          height: 16,
                                        ),

                                        Text(
                                          l10n.cameraUnavailable,

                                          textAlign:
                                          TextAlign.center,

                                          style:
                                          const TextStyle(
                                            color:
                                            Colors.white,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                          // Scanner overlay.
                          ValueListenableBuilder<
                              MobileScannerState>(
                            valueListenable:
                            _controller,

                            builder:
                                (context, state, child) {
                              if (!state.isRunning ||
                                  state.error != null) {
                                return const SizedBox.shrink();
                              }

                              return IgnorePointer(
                                child: CustomPaint(
                                  painter:
                                  _BarcodeOverlayPainter(
                                    scanWindow:
                                    scanWindow,

                                    borderColor:
                                    accentColor,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
              ),

              child: Text(
                l10n.barcodeScannerInstruction,

                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            const SizedBox(height: 8),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
              ),

              child: Text(
                l10n.barcodeScannerSubtitle,

                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Camera controls.
            ValueListenableBuilder<MobileScannerState>(
              valueListenable: _controller,

              builder: (context, state, child) {
                final torchAvailable =
                    state.torchState ==
                        TorchState.on ||
                        state.torchState ==
                            TorchState.off;

                final controlsEnabled =
                    state.isRunning &&
                        !_cameraActionInProgress &&
                        !_hasScanned;

                return Row(
                  mainAxisAlignment:
                  MainAxisAlignment.center,

                  children: [
                    _CameraControlButton(
                      icon: state.torchState ==
                          TorchState.on
                          ? Icons.flash_on_rounded
                          : Icons.flash_off_rounded,

                      label: l10n.toggleFlash,

                      active: state.torchState ==
                          TorchState.on,

                      onPressed: controlsEnabled &&
                          torchAvailable
                          ? () => _runCameraAction(
                        _controller.toggleTorch,
                      )
                          : null,
                    ),

                    const SizedBox(width: 28),

                    _CameraControlButton(
                      icon:
                      Icons.flip_camera_android_rounded,

                      label: l10n.switchCamera,

                      onPressed: controlsEnabled
                          ? () => _runCameraAction(
                            () => _controller
                            .switchCamera(),
                      )
                          : null,
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 20),

            // Return to manual barcode input.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                20, 0, 20, 20,
              ),

              child: SizedBox(
                width: double.infinity,
                height: 50,

                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },

                  icon: const Icon(
                    Icons.keyboard_alt_outlined,
                  ),

                  label: Text(
                    l10n.enterBarcodeManually,
                  ),

                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,

                    side: const BorderSide(
                      color: Colors.white38,
                    ),

                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onPressed;

  const _CameraControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IconButton(
          tooltip: label,
          onPressed: onPressed,

          style: IconButton.styleFrom(
            backgroundColor: active
                ? const Color(0xFF167D5A)
                : const Color(0xFF303632),

            foregroundColor: Colors.white,

            disabledForegroundColor:
            Colors.white30,

            minimumSize: const Size(52, 52),
          ),

          icon: Icon(
            icon,
            size: 26,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          label,

          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _BarcodeOverlayPainter extends CustomPainter {
  final Rect scanWindow;
  final Color borderColor;

  const _BarcodeOverlayPainter({
    required this.scanWindow,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final outerPath = Path()
      ..addRect(
        Offset.zero & size,
      );

    final innerPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          scanWindow,
          const Radius.circular(18),
        ),
      );

    final overlayPath = Path.combine(
      PathOperation.difference,
      outerPath,
      innerPath,
    );

    canvas.drawPath(
      overlayPath,
      Paint()
        ..color = Colors.black.withValues(
          alpha: 0.55,
        ),
    );

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final left = scanWindow.left;
    final top = scanWindow.top;
    final right = scanWindow.right;
    final bottom = scanWindow.bottom;

    const cornerLength = 26.0;

    final corners = Path()
    // Top left.
      ..moveTo(left, top + cornerLength)
      ..lineTo(left, top)
      ..lineTo(left + cornerLength, top)

    // Top right.
      ..moveTo(right - cornerLength, top)
      ..lineTo(right, top)
      ..lineTo(right, top + cornerLength)

    // Bottom left.
      ..moveTo(left, bottom - cornerLength)
      ..lineTo(left, bottom)
      ..lineTo(left + cornerLength, bottom)

    // Bottom right.
      ..moveTo(right - cornerLength, bottom)
      ..lineTo(right, bottom)
      ..lineTo(right, bottom - cornerLength);

    canvas.drawPath(
      corners,
      borderPaint,
    );

    final scanLinePaint = Paint()
      ..color = borderColor
      ..strokeWidth = 1.5;

    canvas.drawLine(
      Offset(
        left + 8,
        scanWindow.center.dy,
      ),

      Offset(
        right - 8,
        scanWindow.center.dy,
      ),

      scanLinePaint,
    );
  }

  @override
  bool shouldRepaint(
      covariant _BarcodeOverlayPainter oldDelegate,
      ) {
    return oldDelegate.scanWindow != scanWindow ||
        oldDelegate.borderColor != borderColor;
  }
}
