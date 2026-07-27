import 'package:flutter/material.dart';
import 'homepage.dart';
import 'profilescreen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const Color brandPurple = Color(0xFF8B68F0);
    const Color cardBgPurple = Color(0xFFE8E3FA);

    return Scaffold(
      backgroundColor: const Color(0xFFFDFBFD),
      body: SafeArea(
        child: Stack(
          children: [
            // 1. Full-Height Scrollable Content Area
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(
                left: 16.0,
                right: 16.0,
                top: 10.0,
                bottom: 110.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Custom App Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Stack(
                        children: [
                          const Icon(
                            Icons.menu_open_rounded,
                            color: brandPurple,
                            size: 28,
                          ),
                          Positioned(
                            right: 2,
                            top: 2,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        "Search",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: brandPurple,
                        ),
                      ),
                      const Icon(
                        Icons.location_on_outlined,
                        color: brandPurple,
                        size: 26,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 2. The 8-Item Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.75,
                    children: [
                      _buildGridCard(
                        "The Crabby Shack",
                        "613 Franklin Ave",
                        "Seafood",
                        "1.7mi",
                        "assets/imagetwo.jpg",
                        brandPurple,
                        cardBgPurple,
                      ),
                      _buildGridCard(
                        "Brooklyn Tea",
                        "524 Nostrand Ave",
                        "Cafe, Coffee & Tea",
                        "1.8mi",
                        "assets/imagethree.jpg",
                        brandPurple,
                        cardBgPurple,
                      ),
                      _buildGridCard(
                        "Zaca Cafe",
                        "426A Marcus Garvey Blv",
                        "Coffee & Tea, Breakfast & Brunch",
                        "2.7mi",
                        "assets/imageeight.jpg",
                        brandPurple,
                        cardBgPurple,
                      ),
                      _buildGridCard(
                        "Le Paris Dakar",
                        "518 Nostrand Ave",
                        "Cafe, Bakeries",
                        "1.8mi",
                        "assets/imageten.jpg",
                        brandPurple,
                        cardBgPurple,
                      ),
                      _buildGridCard(
                        "Toronto Cafe",
                        "426A Marcus Garvey Blv",
                        "Coffee & Tea, Breakfast & Brunch",
                        "1.2mi",
                        "assets/imagetwelve.jpg",
                        brandPurple,
                        cardBgPurple,
                      ),
                      _buildGridCard(
                        "Le Paris Dakar",
                        "518 Nostrand Ave",
                        "Cafe, Bakeries",
                        "1.8mi",
                        "assets/imagefour.jpg",
                        brandPurple,
                        cardBgPurple,
                      ),
                      _buildGridCard(
                        "Peaches Hot House",
                        "393 Tompkins Ave",
                        "Southern, Soul Food",
                        "1.5mi",
                        "assets/imagesix.jpg",
                        brandPurple,
                        cardBgPurple,
                      ),
                      _buildGridCard(
                        "Sweet Chick",
                        "341 Bedford Ave",
                        "American, Waffles",
                        "1.5mi",
                        "assets/imageseven.jpg",
                        brandPurple,
                        cardBgPurple,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 3. Floating Navigation Bar
            Positioned(
              bottom: 25,
              left: 28,
              right: 28,
              child: Container(
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: brandPurple,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: brandPurple.withOpacity(0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Home Button
                    IconButton(
                      icon: const Icon(Icons.home_outlined, color: Colors.white70, size: 24),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const HomePage()),
                        );
                      },
                    ),

                    // Profile Button
                    IconButton(
                      icon: const Icon(Icons.person_outline, color: Colors.white70, size: 24),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => const ProfileScreen()),
                        );
                      },
                    ),

                    // Active Search Icon
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.search,
                        color: brandPurple,
                        size: 20,
                      ),
                    ),

                    // Menu Icon
                    IconButton(
                      icon: const Icon(Icons.menu, color: Colors.white70, size: 24),
                      onPressed: () {},
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridCard(
    String name,
    String address,
    String category,
    String distance,
    String imageUrl,
    Color purpleColor,
    Color labelBgColor,
  ) {
    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: AssetImage(imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: purpleColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    distance,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
            color: labelBgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                address,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 10, color: Colors.black54),
              ),
              Text(
                category,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9,
                  color: Colors.black45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}