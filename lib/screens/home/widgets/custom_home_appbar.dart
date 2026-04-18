import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 1. "implements PreferredSizeWidget" add karna zaroori hai
class CustomHomeAppbar extends ConsumerStatefulWidget
    implements PreferredSizeWidget {
  const CustomHomeAppbar({super.key});

  @override
  ConsumerState<CustomHomeAppbar> createState() => _CustomHomeAppbarState();

  // 2. Ye getter batata hai ki AppBar ki height kitni hogi
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 10); // +10 for margin
}

class _CustomHomeAppbarState extends ConsumerState<CustomHomeAppbar> {
  @override
  Widget build(BuildContext context) {
    // Return type Widget hi rakhein
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.orange.shade400, Colors.deepOrange.shade600],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bolt_rounded, color: Colors.white),
          const SizedBox(width: 8),
          RichText(
            text: TextSpan(
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
              children: [
                const TextSpan(
                  text: "TRACKER",
                  style: TextStyle(color: Colors.white),
                ),
                WidgetSpan(
                  alignment: PlaceholderAlignment.top,
                  child: Transform.translate(
                    offset: const Offset(2, -8),
                    child: const Text(
                      "PRO",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.amber,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      centerTitle: true,
      iconTheme: const IconThemeData(color: Colors.white),
    );
  }
}
