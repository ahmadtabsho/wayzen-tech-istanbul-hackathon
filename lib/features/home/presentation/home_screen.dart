import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import '../../parking/presentation/map_explorer/map_explorer_screen.dart';
import '../../map/presentation/search_destination_screen.dart';
import 'widgets/user_drawer.dart';
import 'widgets/time_picker_bottom_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  bool isDrawerOpen = false;
  SelectedPlace? _selectedDestination;
  DateTime? _startDateTime;
  DateTime? _endDateTime;

  /// Başlangıç zamanını formatlar (HH:mm formatında)
  String _getStartTime() {
    if (_startDateTime != null) {
      final hour = _startDateTime!.hour.toString().padLeft(2, '0');
      final minute = _startDateTime!.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Başlangıç tarihini formatlar (örn: "25 Ağust" veya "Bugün")
  String _getStartDate() {
    if (_startDateTime != null) {
      return _formatDateForDisplay(_startDateTime!);
    }
    return 'Bugün';
  }

  /// Bitiş zamanını formatlar
  String _getEndTime() {
    if (_endDateTime != null) {
      final hour = _endDateTime!.hour.toString().padLeft(2, '0');
      final minute = _endDateTime!.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }
    return '--:--';
  }

  /// Bitiş tarihini formatlar
  String _getEndDate() {
    if (_endDateTime != null) {
      return _formatDateForDisplay(_endDateTime!);
    }
    return '--';
  }

  /// Tarihi görüntüleme formatına çevirir
  String _formatDateForDisplay(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    final tomorrow = today.add(const Duration(days: 1));

    if (dateOnly == today) {
      return 'Bugün';
    } else if (dateOnly == tomorrow) {
      return 'Yarın';
    }

    final months = [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  /// Tarih seçiciyi açar
  void _showTimePicker({required bool isStart}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TimePickerBottomSheet(
        title: isStart ? 'Başlangıç Zamanı' : 'Bitiş Zamanı',
        initialDateTime: isStart ? _startDateTime : _endDateTime,
        onConfirm: (selectedDateTime) {
          setState(() {
            if (isStart) {
              _startDateTime = selectedDateTime;
            } else {
              _endDateTime = selectedDateTime;
            }
          });
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: const UserDrawer(),
      onDrawerChanged: (isOpened) {
        setState(() {
          isDrawerOpen = isOpened;
        });
      },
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
                      // Ayarlar butonu (sol taraf)
                      GestureDetector(
                        onTap: () {
                          scaffoldKey.currentState?.openDrawer();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.tune, color: Colors.white),
                        ),
                      ),
                      // Bildirim butonu (sağ taraf)
                      GestureDetector(
                        onTap: () {
                          // Bildirimler ekranına yönlendirilebilir
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Bildirimler yakında eklenecek'),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.notifications_outlined,
                            color: Colors.white,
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
                            child: GestureDetector(
                              onTap: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const SearchDestinationScreen(),
                                  ),
                                );

                                // Seçilen konumu state'e kaydet
                                if (result != null && result is SelectedPlace) {
                                  setState(() {
                                    _selectedDestination = result;
                                    _searchController.text = result.name;
                                  });
                                }
                              },
                              child: TextField(
                                enabled: false,
                                controller: _searchController,
                                style: const TextStyle(color: Colors.black87),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: _selectedDestination == null
                                      ? 'Gitmek istediğiniz adresi giriniz.'
                                      : null,
                                  hintStyle: const TextStyle(
                                    color: Colors.black54,
                                  ),
                                ),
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
                            child: TextButton(
                              onPressed: () => _showTimePicker(isStart: true),
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _getStartTime(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                  Text(
                                    _getStartDate(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.normal,
                                      fontSize: 12,
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                ],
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
                            child: TextButton(
                              onPressed: () => _showTimePicker(isStart: false),
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _endDateTime != null
                                  ? Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          _getEndTime(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          _getEndDate(),
                                          style: TextStyle(
                                            fontWeight: FontWeight.normal,
                                            fontSize: 12,
                                            color: Colors.white.withOpacity(
                                              0.8,
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : Text(
                                      'Bitiş Tarihini Seç',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: Colors.white.withOpacity(0.7),
                                      ),
                                      textAlign: TextAlign.center,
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
                        // Eğer konum seçildiyse, seçilen konumu kullan
                        // Aksi halde "Keşfet" göster ve tarih bilgilerini boş bırak
                        final destinationName =
                            _selectedDestination?.name ?? 'Keşfet';
                        final destinationAddress =
                            _selectedDestination?.address ?? '';

                        // Tarih formatlama helper fonksiyonları
                        String? formatTime(DateTime? dateTime) {
                          if (dateTime == null) return null;
                          final hour = dateTime.hour.toString().padLeft(2, '0');
                          final minute = dateTime.minute.toString().padLeft(
                            2,
                            '0',
                          );
                          return '$hour:$minute';
                        }

                        String? formatDate(DateTime? dateTime) {
                          if (dateTime == null) return null;
                          final months = [
                            'Ocak',
                            'Şubat',
                            'Mart',
                            'Nisan',
                            'Mayıs',
                            'Haziran',
                            'Temmuz',
                            'Ağustos',
                            'Eylül',
                            'Ekim',
                            'Kasım',
                            'Aralık',
                          ];
                          return '${dateTime.day} ${months[dateTime.month - 1]}';
                        }

                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => MapExplorerScreen(
                              autoLoad: true,
                              destinationName: destinationName,
                              destinationAddress: destinationAddress,
                              // Seçilen tarihleri gönder
                              startTime: formatTime(_startDateTime),
                              startDate: formatDate(_startDateTime),
                              endTime: formatTime(_endDateTime),
                              endDate: formatDate(_endDateTime),
                              selectedPlace: _selectedDestination,
                            ),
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
          // Blur overlay when drawer is open (placed after SafeArea to cover all content)
          if (isDrawerOpen)
            Positioned.fill(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(color: Colors.black.withOpacity(0.4)),
              ),
            ),
        ],
      ),
    );
  }
}
