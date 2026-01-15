import 'package:flutter/material.dart';
import 'dart:async';

import '../../../core/app_export.dart';
import '../../../widgets/custom_image_widget.dart';

class FeaturedOfferCarouselWidget extends StatefulWidget {
  const FeaturedOfferCarouselWidget({super.key});

  @override
  State<FeaturedOfferCarouselWidget> createState() =>
      _FeaturedOfferCarouselWidgetState();
}

class _FeaturedOfferCarouselWidgetState
    extends State<FeaturedOfferCarouselWidget> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  Timer? _autoScrollTimer;

  final List<Map<String, String>> _featuredOffers = [
    {
      'image':
          'https://img.rocket.new/generatedImages/rocket_gen_img_109aba759-1764314415675.png',
      'semanticLabel':
          'Restaurant partnership banner with festive decorations and food spread',
      'title': 'Festive Season Specials',
      'subtitle': 'Up to 60% off on selected restaurants',
    },
    {
      'image':
          'https://img.rocket.new/generatedImages/rocket_gen_img_14aff2810-1764314418655.png',
      'semanticLabel': 'Weekend special offer banner with colorful food items',
      'title': 'Weekend Feast',
      'subtitle': 'Free delivery on orders above ₹299',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1713298350575-6354de348946',
      'semanticLabel': 'New restaurant launch banner with chef preparing food',
      'title': 'New Restaurant Alert',
      'subtitle': 'Exclusive launch offers available',
    },
  ];

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_currentPage < _featuredOffers.length - 1) {
        _currentPage++;
      } else {
        _currentPage = 0;
      }
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemCount: _featuredOffers.length,
            itemBuilder: (context, index) {
              final offer = _featuredOffers[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: theme.shadowColor.withAlpha(26),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomImageWidget(
                        imageUrl: offer['image']!,
                        fit: BoxFit.cover,
                        semanticLabel: offer['semanticLabel']!,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withAlpha(179),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              offer['title']!,
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              offer['subtitle']!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withAlpha(230),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _featuredOffers.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              height: 8,
              width: _currentPage == index ? 24 : 8,
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant.withAlpha(77),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}