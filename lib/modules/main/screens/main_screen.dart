import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:luang_in/modules/ai_chat/screens/ai_chat_screen.dart';
import 'package:luang_in/modules/riwayat/screens/riwayat_screen.dart';
import 'package:luang_in/modules/profile/screens/profile_screen.dart';
import 'package:luang_in/utils/pallete_color.dart';
import '../controllers/main_controller.dart';
import 'package:luang_in/modules/home/screens/home_screen.dart';

class MainScreen extends StatelessWidget {
  MainScreen({super.key});

  final MainController controller = Get.put(MainController());

  final List<Widget> screens = [
    HomeScreen(),
    AiChatScreen(),
    const RiwayatScreen(),
    const ProfileScreen(),
  ];

  final List<_NavItem> items = const [
    _NavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    _NavItem(
      label: 'AI Chat',
      icon: Icons.auto_awesome_outlined,
      activeIcon: Icons.auto_awesome_rounded,
    ),
    _NavItem(
      label: 'Riwayat',
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long_rounded,
    ),
    _NavItem(
      label: 'Profil',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PalleteColor.pageBackground,
      extendBody: true,
      body: Obx(
        () => AnimatedSwitcher(
          duration: 450.ms,
          switchInCurve: Curves.easeOutQuart,
          switchOutCurve: Curves.easeInQuart,
          transitionBuilder: (child, animation) {
            final slideAnimation = Tween<Offset>(
              begin: const Offset(0.025, 0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutQuart,
              ),
            );

            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: slideAnimation,
                child: child,
              ),
            );
          },
          child: KeyedSubtree(
            key: ValueKey(controller.selectedIndex.value),
            child: screens[controller.selectedIndex.value],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: PalleteColor.white,
          border: Border(
            top: BorderSide(color: PalleteColor.borderColor, width: 1),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Obx(
              () => Row(
                children: List.generate(items.length, (index) {
                  final isSelected =
                      controller.selectedIndex.value == index;

                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (!isSelected) {
                          HapticFeedback.selectionClick();
                          controller.changeTabIndex(index);
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedSwitcher(
                              duration: 220.ms,
                              child: Icon(
                                isSelected
                                    ? items[index].activeIcon
                                    : items[index].icon,
                                key: ValueKey(isSelected),
                                color: isSelected
                                    ? PalleteColor.primaryPurple
                                    : PalleteColor.textGrey,
                                size: 22,
                              ),
                            ),
                            const SizedBox(height: 3),
                            AnimatedDefaultTextStyle(
                              duration: 220.ms,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isSelected
                                    ? PalleteColor.primaryPurple
                                    : PalleteColor.textGrey,
                              ),
                              child: Text(items[index].label),
                            ),
                            const SizedBox(height: 3),
                            AnimatedContainer(
                              duration: 220.ms,
                              width: isSelected ? 4 : 0,
                              height: 4,
                              decoration: const BoxDecoration(
                                color: PalleteColor.primaryPurple,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}