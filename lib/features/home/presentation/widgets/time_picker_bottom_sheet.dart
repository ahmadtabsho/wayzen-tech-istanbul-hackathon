import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // HapticFeedback için gerekli

class TimePickerBottomSheet extends StatefulWidget {
  final String title;
  final DateTime? initialDateTime;
  final Function(DateTime) onConfirm;

  const TimePickerBottomSheet({
    super.key,
    required this.title,
    this.initialDateTime,
    required this.onConfirm,
  });

  @override
  State<TimePickerBottomSheet> createState() => _TimePickerBottomSheetState();
}

class _TimePickerBottomSheetState extends State<TimePickerBottomSheet> {
  late int selectedDateIndex;
  late int selectedHour;
  late int selectedMinuteIndex;

  // 15 dakikalık aralıklar
  final List<int> minutes = [0, 15, 30, 45];
  late List<DateTime> dates;

  @override
  void initState() {
    super.initState();
    // Gelecek 30 günü oluştur
    dates = List.generate(
      30,
      (index) => DateTime.now().add(Duration(days: index)),
    );

    // Başlangıç değerlerini set et
    final initial = widget.initialDateTime ?? DateTime.now();
    selectedDateIndex = 0; // Varsayılan Bugün
    selectedHour = initial.hour;

    // Dakikayı en yakın 15'liğe yuvarla
    int currentMinute = initial.minute;
    int closestMinute = minutes.reduce(
      (a, b) => (a - currentMinute).abs() < (b - currentMinute).abs() ? a : b,
    );
    selectedMinuteIndex = minutes.indexOf(closestMinute);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 350,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(0),
          topRight: Radius.circular(0),
        ),
      ),
      child: Column(
        children: [
          // --- HEADER (Mavi Alan) ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: const Color(0xFF3ECBDC), // Cyan
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    // Seçilen tarihi oluştur
                    final date = dates[selectedDateIndex];
                    final finalDateTime = DateTime(
                      date.year,
                      date.month,
                      date.day,
                      selectedHour,
                      minutes[selectedMinuteIndex],
                    );
                    widget.onConfirm(finalDateTime);
                    Navigator.pop(context);
                  },
                  child: const Row(
                    children: [
                      Text(
                        "İleri",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // --- PICKER ALANI ---
          Expanded(
            child: Container(
              color: Colors.white,
              child: Row(
                children: [
                  // Tarih Seçici
                  Expanded(
                    flex: 4,
                    child: _buildCupertinoPicker(
                      itemCount: dates.length,
                      initialItem: selectedDateIndex,
                      onSelectedItemChanged: (index) {
                        setState(() => selectedDateIndex = index);
                      },
                      itemBuilder: (context, index) {
                        return Center(
                          child: Text(
                            _formatDate(dates[index], index),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(
                                0xFF22283D,
                              ), // Seçili öğe koyu lacivert
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Saat Seçici
                  Expanded(
                    flex: 2,
                    child: _buildCupertinoPicker(
                      itemCount: 24,
                      initialItem: selectedHour,
                      onSelectedItemChanged: (index) {
                        setState(() => selectedHour = index);
                      },
                      itemBuilder: (context, index) {
                        return Center(
                          child: Text(
                            index.toString().padLeft(2, '0'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(
                                0xFF22283D,
                              ), // Seçili öğe koyu lacivert
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Dakika Seçici
                  Expanded(
                    flex: 2,
                    child: _buildCupertinoPicker(
                      itemCount: minutes.length,
                      initialItem: selectedMinuteIndex,
                      onSelectedItemChanged: (index) {
                        setState(() => selectedMinuteIndex = index);
                      },
                      itemBuilder: (context, index) {
                        return Center(
                          child: Text(
                            minutes[index].toString().padLeft(2, '0'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(
                                0xFF22283D,
                              ), // Seçili öğe koyu lacivert
                            ),
                          ),
                        );
                      },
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

  // Özel Picker Yapısı (Titreşim Dahil)
  Widget _buildCupertinoPicker({
    required int itemCount,
    required int initialItem,
    required ValueChanged<int> onSelectedItemChanged,
    required Widget Function(BuildContext, int) itemBuilder,
  }) {
    return CupertinoPicker.builder(
      scrollController: FixedExtentScrollController(initialItem: initialItem),
      itemExtent: 40, // Satır yüksekliği
      childCount: itemCount,
      magnification: 1.22, // Seçili öğeyi büyüt
      useMagnifier: true,
      onSelectedItemChanged: (index) {
        HapticFeedback.selectionClick(); // TİTREŞİM BURADA
        onSelectedItemChanged(index);
      },
      selectionOverlay: Container(
        decoration: const BoxDecoration(
          border: Border.symmetric(
            horizontal: BorderSide(color: Colors.grey, width: 0.5),
          ),
        ),
      ),
      itemBuilder: (context, index) {
        return itemBuilder(context, index);
      },
    );
  }

  String _formatDate(DateTime date, int index) {
    if (index == 0) return "Bugün";
    if (index == 1) return "Yarın";

    // Basit Türkçe Ay İsimleri
    const months = [
      "",
      "Ocak",
      "Şubat",
      "Mart",
      "Nisan",
      "Mayıs",
      "Haziran",
      "Temmuz",
      "Ağustos",
      "Eylül",
      "Ekim",
      "Kasım",
      "Aralık",
    ];
    // Basit Türkçe Gün İsimleri (Kısaltma)
    const days = ["", "Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Pzr"];

    return "${date.day} ${months[date.month]} ${days[date.weekday]}.";
  }
}
