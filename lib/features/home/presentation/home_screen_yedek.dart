/*import 'package:flutter/material.dart';
import '../../parking/presentation/map_explorer/map_explorer_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background image / placeholder
          // Slightly inset the image so it doesn't fully touch the bottom
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 40,
            child: Transform.translate(
              offset: const Offset(0, -230), // move image slightly up
              child: Image.asset(
                'assets/image.png',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),
          ),
          // Dark overlay (reduced so background image is more visible)
          Positioned.fill(
            child: Container(color: const Color.fromRGBO(0, 0, 0, 0.25)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // top icons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.tune, color: Colors.white),
                      ),
                      // logo placeholder
                      Opacity(
                        opacity: 0.9,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Center(
                            child: Text(
                              'P',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Push the search and start/finish blocks down so they
                  // sit closer above the main action button.
                  const Spacer(flex: 3),

                  // Search card
                  Card(
                    color: const Color.fromRGBO(255, 255, 255, 0.90),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12.0,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: Colors.black54),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              style: const TextStyle(color: Colors.black87),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Gitmek istediğiniz adresi giriniz.',
                                hintStyle: TextStyle(color: Colors.black54),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(2),
                            child: Image.asset(
                              'assets/triangle.png',
                              width: 30,
                              height: 25,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),
                  const Divider(color: Colors.white54),

                  // Start / Finish row with central vertical line and arrow
                  Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromRGBO(
                                  255,
                                  255,
                                  255,
                                  0.06,
                                ),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                'BAŞLANGIÇ',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),

                          // central vertical line + arrow indicator (narrow)
                          SizedBox(
                            width: 36,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 1,
                                  height: 20,
                                  color: Colors.white54,
                                ),
                                const Icon(
                                  Icons.arrow_forward,
                                  color: Colors.white70,
                                  size: 16,
                                ),
                                Container(
                                  width: 1,
                                  height: 20,
                                  color: Colors.white54,
                                ),
                              ],
                            ),
                          ),

                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromRGBO(
                                  255,
                                  255,
                                  255,
                                  0.06,
                                ),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                'BİTİŞ',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // bottom divider mirroring the one above (no extra gap)
                      const Divider(color: Colors.white54),
                    ],
                  ),

                  // Reduce vertical gap so the start/finish and divider sit
                  // closer above the big action button.
                  const SizedBox(height: 12),

                  // Big button
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3ACCE1),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                const MapExplorerScreen(autoLoad: true),
                          ),
                        );
                      },
                      child: const Text(
                        'PARK YERİ ARA',
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
*/
