import 'package:flutter/material.dart';

import '../theme.dart';

/// Vertical stop timeline: green first dot, brand coloured last stop.
class RouteList extends StatelessWidget {
  const RouteList({super.key, required this.stops});

  /// Already translated stop names, in travel order.
  final List<String> stops;

  @override
  Widget build(BuildContext context) {
    final last = stops.length - 1;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Stack(
        children: [
          const Positioned(
            left: 7,
            top: 12,
            bottom: 12,
            width: 2,
            child: ColoredBox(color: C.border),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < stops.length; i++)
                _RouteItem(
                  name: stops[i],
                  isFirst: i == 0,
                  isLast: i == last,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RouteItem extends StatelessWidget {
  const _RouteItem({
    required this.name,
    required this.isFirst,
    required this.isLast,
  });

  final String name;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final Color dotFill;
    final Color dotBorder;
    if (isFirst) {
      dotFill = C.routeGreen;
      dotBorder = C.routeGreen;
    } else if (isLast) {
      dotFill = C.brand;
      dotBorder = C.brand;
    } else {
      dotFill = C.white;
      dotBorder = C.brand;
    }

    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.only(left: 28, bottom: isLast ? 0 : 14),
          child: Text(
            name,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: isLast ? C.brand : C.text,
              fontWeight: isLast ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        Positioned(
          left: 1,
          top: 4,
          child: Container(
            width: 11,
            height: 11,
            decoration: BoxDecoration(
              color: dotFill,
              shape: BoxShape.circle,
              border: Border.all(color: dotBorder, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
