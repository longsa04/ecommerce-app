import 'dart:math';

import 'package:flutter/material.dart';

// Shows the customer app inside a phone-sized box when it runs in a wide
// browser window, so it looks like a mobile app during the demo.
// On a real phone (narrow screen) or for the admin dashboard (enabled = false)
// the app fills the whole screen as normal.
//
// Note: we always build the SAME widgets and only change their sizes.
// If we swapped widgets, Flutter would throw away the open pages.
class PhoneFrame extends StatelessWidget {
  final bool enabled;
  final Widget child;

  const PhoneFrame({super.key, required this.enabled, required this.child});

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    bool showFrame = enabled && screen.width >= 600;

    double border = showFrame ? 10 : 0; // black phone edge
    double width = showFrame ? 400 : screen.width;
    double height = showFrame ? min(screen.height - 40, 860) : screen.height;

    return ColoredBox(
      color: showFrame ? Color(0xFF2B2B2B) : Colors.transparent, // dark desk behind the phone
      child: Center(
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(showFrame ? 34 : 0),
            border: Border.all(color: showFrame ? Colors.black : Colors.transparent, width: border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(showFrame ? 24 : 0),
            // tell the pages inside that the screen is phone-sized
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: Size(width - border * 2, height - border * 2),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
