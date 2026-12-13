import 'package:flutter/material.dart';

class ParkingHeaderCard extends StatelessWidget {
  final String locationName;
  final String address;
  final String? startTime;
  final String? startDate;
  final String? endTime;
  final String? endDate;
  final VoidCallback? onBackPressed;

  const ParkingHeaderCard({
    super.key,
    required this.locationName,
    required this.address,
    this.startTime,
    this.startDate,
    this.endTime,
    this.endDate,
    this.onBackPressed,
  });

  /// Anlık tarih ve saat bilgisini formatlar (HH:mm formatında)
  String _getCurrentTime() {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  /// Anlık tarih bilgisini formatlar (örn: "25 Ağust" - nokta yok)
  String _getCurrentDate() {
    final now = DateTime.now();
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
    return '${now.day} ${months[now.month - 1]}';
  }

  /// Tarih String'ini formatlar: bugünse "Bugün", değilse tarih (nokta olmadan)
  String _formatDate(String? dateString) {
    if (dateString == null) {
      return _getCurrentDate();
    }

    final now = DateTime.now();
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

    // Tarih String'ini parse etmeye çalış (örn: "25 Ağust." veya "25 Ağustos")
    try {
      // Noktayı kaldır
      final cleanDate = dateString.replaceAll('.', '').trim();

      // Gün ve ay bilgisini ayır
      final parts = cleanDate.split(' ');
      if (parts.length >= 2) {
        final day = int.tryParse(parts[0]);
        final monthName = parts[1];

        if (day != null) {
          // Ay adını bul
          final monthIndex = months.indexWhere(
            (month) => monthName.toLowerCase().startsWith(month.toLowerCase()),
          );

          if (monthIndex != -1) {
            // Bugünün tarihiyle karşılaştır
            if (day == now.day && monthIndex == now.month - 1) {
              return 'Bugün';
            } else {
              // Bugün değilse, nokta olmadan döndür
              return '$day ${months[monthIndex]}';
            }
          }
        }
      }
    } catch (e) {
      // Parse hatası durumunda orijinal string'i noktasız döndür
    }

    // Parse edilemezse, noktayı kaldırıp döndür
    return dateString.replaceAll('.', '').trim();
  }

  @override
  Widget build(BuildContext context) {
    // Anlık saat bilgisini al
    final currentTime = _getCurrentTime();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.center, // Tüm elemanları dikey olarak ortala
        children: [
          // GERİ BUTONU (Kartın içinde, sol tarafta - dikey ortalı)
          if (onBackPressed != null)
            SizedBox(
              width: 32, // Sabit genişlik
              height: 32, // Sabit yükseklik
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Color(0xFF22283D),
                  size: 20, // Biraz daha küçük ikon
                ),
                onPressed: onBackPressed,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          if (onBackPressed != null)
            const SizedBox(width: 8), // Geri butonu ile içerik arası boşluk
          // Sol Taraf: Lokasyon Bilgisi
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  locationName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF22283D),
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Sağ Taraf: Zaman Bilgisi (her zaman göster)
          const SizedBox(width: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Giriş Zamanı (seçilmediyse anlık tarih/saat)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      startTime ?? currentTime,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF22283D),
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(startDate),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: Color(0xFF8E8E93),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),

                // Dikey Ayraç
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Container(
                    width: 1,
                    height: 40,
                    color: Colors.grey[300],
                  ),
                ),

                // Çıkış Zamanı (seçilmediyse "--:--")
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      endTime ?? '--:--',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: endTime != null
                            ? const Color(0xFF22283D)
                            : const Color(0xFF8E8E93),
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      endDate != null ? _formatDate(endDate) : '--',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: endDate != null
                            ? const Color(0xFF8E8E93)
                            : const Color(0xFF8E8E93),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
