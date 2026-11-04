import 'package:flutter/material.dart';

import '../data/transport_data.dart';
import '../theme.dart';
import 'common.dart';
import 'route_list.dart';

/// One departure card of the results page (`.bus-card` on the website).
class BusCardView extends StatelessWidget {
  const BusCardView({
    super.key,
    required this.transportId,
    required this.item,
    required this.data,
    required this.t,
    required this.lang,
    required this.sourceName,
    required this.destinationName,
    this.highlight = false,
  });

  final String transportId;
  final DepartureItem item;
  final TransportData data;
  final LangTexts t;
  final String lang;

  /// Selected source / destination in English (the data language).
  final String sourceName;
  final String destinationName;

  /// The next departure from the current time (gets a stronger outline).
  final bool highlight;

  static const TextStyle _white = TextStyle(color: C.white);

  Widget _busEmoji() => const Text('🚌', style: TextStyle(fontSize: 27));

  Widget _top() {
    final bus = item.bus;
    final freq = item.isFrequency;
    final frequentText = t.get('frequentService');

    final List<Widget> children;
    switch (transportId) {
      case 'st':
        children = [
          Flexible(
            child: Text(
              freq ? frequentText : item.time,
              style: _white.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
          _busEmoji(),
        ];
        break;
      case 'tmt':
        children = [
          Flexible(
            child: Text(
              freq ? frequentText : bus.busNo,
              style: _white.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ),
          if (!freq)
            Text(
              item.time,
              style: _white.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          _busEmoji(),
        ];
        break;
      default: // kdmt
        children = [
          Flexible(
            child: Text(
              bus.busNo.isEmpty ? 'KDMT Bus' : bus.busNo,
              style: _white.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            freq ? frequentText : item.time,
            textAlign: TextAlign.right,
            style: _white.copyWith(fontSize: 21, fontWeight: FontWeight.w700),
          ),
          _busEmoji(),
        ];
    }

    return Container(
      width: double.infinity,
      color: C.brand,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: children,
      ),
    );
  }

  Widget _frequencyBox() {
    final slots = item.bus.frequency;
    return LeftAccentBox(
      background: C.brandLight,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.get('frequentService'),
              style: const TextStyle(
                color: C.brand,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < slots.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${slots[i].start} – ${slots[i].end}',
                    style: const TextStyle(
                      color: C.brand,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      t
                          .get('everyMinutes')
                          .replaceAll('{minutes}', slots[i].minutes.toString()),
                      textAlign: TextAlign.right,
                      style: const TextStyle(color: C.muted, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bus = item.bus;
    final freq = item.isFrequency;

    final translatedSource = data.translate(sourceName, lang);
    final translatedDestination = data.translate(destinationName, lang);
    final stops = data
        .journeyStops(bus, sourceName, destinationName)
        .map((s) => data.translate(s, lang))
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight ? C.brand : C.border,
          width: highlight ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: highlight
                ? alpha(C.brand, 0.25)
                : alpha(const Color(0xFF3E2723), 0.08),
            blurRadius: highlight ? 22 : 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _top(),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$translatedSource → $translatedDestination',
                  style: const TextStyle(
                    color: C.brand,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 17),
                if (freq) ...[
                  _frequencyBox(),
                  const SizedBox(height: 14),
                ],
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: C.brandLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.get('finalDestination').toUpperCase(),
                        style: const TextStyle(
                          color: C.brand,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        data.translate(bus.finalDestination, lang),
                        style: const TextStyle(
                          color: C.text,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  t.get('route'),
                  style: const TextStyle(
                    color: C.brand,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                if (stops.isEmpty)
                  const Text('Route information is not available.')
                else
                  RouteList(stops: stops),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
