import 'package:flutter/material.dart';

/// Notification Screen 1 - Hoşgeldiniz
class NotificationScreen1 extends StatelessWidget {
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final int currentPage;
  final int totalPages;

  const NotificationScreen1({
    super.key,
    this.onNext,
    this.onPrevious,
    this.currentPage = 0,
    this.totalPages = 3,
  });

  @override
  Widget build(BuildContext context) {
    const Color turkuazColor = Color(0xFF43D1E0);
    const Color koyuColor = Color(0xFF3E4958);
    const Color aciklamaColor = Color(0xFF959DAD);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      // Image Container with rounded corners
                      Container(
                        width: double.infinity,
                        height: 280,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          color: Colors.grey[200],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.asset(
                            'assets/images/road_car.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Title
                      Text(
                        'Hoşgeldiniz,',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: koyuColor,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Description
                      Text(
                        'İstediğiniz hedefin yakınında mümkün olan en iyi park yerini OTOPARKIM ile bulabilirsiniz.',
                        style: TextStyle(
                          fontSize: 16,
                          color: aciklamaColor,
                          height: 1.6,
                          fontFamily: 'Roboto',
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Fixed Bottom Navigation - pinned at bottom
          _BottomNavigationBar(
            turkuazColor: turkuazColor,
            koyuColor: koyuColor,
            currentPage: currentPage,
            totalPages: totalPages,
            onNext: onNext,
            onPrevious: onPrevious,
          ),
        ],
      ),
    );
  }
}

/// Notification Screen 2 - Park Yerini Bul
class NotificationScreen2 extends StatelessWidget {
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final int currentPage;
  final int totalPages;

  const NotificationScreen2({
    super.key,
    this.onNext,
    this.onPrevious,
    this.currentPage = 1,
    this.totalPages = 3,
  });

  @override
  Widget build(BuildContext context) {
    const Color turkuazColor = Color(0xFF43D1E0);
    const Color koyuColor = Color(0xFF3E4958);
    const Color aciklamaColor = Color(0xFF959DAD);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      // Image Container with rounded corners
                      Container(
                        width: double.infinity,
                        height: 280,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          color: Colors.grey[200],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.asset(
                            'assets/images/parking_lot.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Title
                      Text(
                        'Park\nYerini Bul',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: koyuColor,
                          fontFamily: 'Montserrat',
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Description
                      Text(
                        'Gideceğiniz konumda "Aracımı park edecek yer bulabilir miyim?" stresine girmeyin! Bu soruyu biz sizin yerinize düşündüyorüz. Sadece bir yer seçin ve aracınızı park edin.',
                        style: TextStyle(
                          fontSize: 16,
                          color: aciklamaColor,
                          height: 1.6,
                          fontFamily: 'Roboto',
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Fixed Bottom Navigation - pinned at bottom
          _BottomNavigationBar(
            turkuazColor: turkuazColor,
            koyuColor: koyuColor,
            currentPage: currentPage,
            totalPages: totalPages,
            onNext: onNext,
            onPrevious: onPrevious,
          ),
        ],
      ),
    );
  }
}

/// Notification Screen 3 - Alternatif Ulaşım
class NotificationScreen3 extends StatelessWidget {
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final int currentPage;
  final int totalPages;

  const NotificationScreen3({
    super.key,
    this.onNext,
    this.onPrevious,
    this.currentPage = 2,
    this.totalPages = 3,
  });

  @override
  Widget build(BuildContext context) {
    const Color turkuazColor = Color(0xFF43D1E0);
    const Color koyuColor = Color(0xFF3E4958);
    const Color aciklamaColor = Color(0xFF959DAD);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      // Image Container with rounded corners
                      Container(
                        width: double.infinity,
                        height: 280,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          color: Colors.grey[200],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.asset(
                            'assets/images/public_transport.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Title
                      Text(
                        'Alternatif\nUlaşım',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: koyuColor,
                          fontFamily: 'Montserrat',
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Description
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 16,
                            color: aciklamaColor,
                            height: 1.6,
                            fontFamily: 'Roboto',
                          ),
                          children: [
                            const TextSpan(
                              text:
                                  'Geliştirmekte olduğumuz Yapay Sinir Ağları sayesinde anlık olarak konum analizi yapıyor, hedef notaya ulaşım durumunuzu kontrol ediyoruz. Bu sayede aracınızın olduğunuz konumda indirimi bir tarife ile otopark a yönlendiriyor ve size daha kolay, hızlı ulaşım seçenekleri sunuyoruz.',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Fixed Bottom Navigation - pinned at bottom
          _BottomNavigationBar(
            turkuazColor: turkuazColor,
            koyuColor: koyuColor,
            currentPage: currentPage,
            totalPages: totalPages,
            onNext: onNext,
            onPrevious: onPrevious,
            isLastPage: true,
          ),
        ],
      ),
    );
  }
}

/// Fixed Bottom Navigation Bar Component
class _BottomNavigationBar extends StatelessWidget {
  final Color turkuazColor;
  final Color koyuColor;
  final int currentPage;
  final int totalPages;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final bool isLastPage;

  const _BottomNavigationBar({
    required this.turkuazColor,
    required this.koyuColor,
    required this.currentPage,
    required this.totalPages,
    this.onNext,
    this.onPrevious,
    this.isLastPage = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Page Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                totalPages,
                (index) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index == currentPage
                          ? turkuazColor
                          : const Color(0xFFD4D4D4),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Navigation Buttons
            if (!isLastPage)
              Row(
                children: [
                  // Back Button
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: onPrevious ?? () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: koyuColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Next Button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onNext ?? () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: turkuazColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'İleri',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else
              // Full-width button for last page
              Row(
                children: [
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: onPrevious ?? () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: koyuColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onNext ?? () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: turkuazColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Park Yerini Bul!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Montserrat',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
