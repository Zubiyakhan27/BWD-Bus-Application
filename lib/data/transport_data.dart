import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

const String kBhiwandiSource = 'Bhiwandi (ST)';

String normalize(String text) => text.trim().toLowerCase();

/// Approximation of JavaScript's localeCompare for the stop names.
int compareStops(String a, String b) {
  final c = a.toLowerCase().compareTo(b.toLowerCase());
  return c != 0 ? c : a.compareTo(b);
}

class FrequencySlot {
  final String start;
  final String end;
  final num minutes;
  const FrequencySlot(this.start, this.end, this.minutes);
}

class BusEntry {
  /// Route number (TMT / KDMT). Empty for ST.
  final String busNo;
  final String finalDestination;
  final List<String> stops;

  /// Comma separated fixed departure times, exactly as in the website data.
  final String times;
  final List<FrequencySlot> frequency;

  const BusEntry({
    required this.busNo,
    required this.finalDestination,
    required this.stops,
    required this.times,
    required this.frequency,
  });

  bool get hasFrequency => frequency.isNotEmpty;
}

class LangTexts {
  final Map<String, dynamic> _m;
  const LangTexts(this._m);

  String get(String key) {
    final v = _m[key];
    return v == null ? '' : v.toString();
  }

  String transportShort(String id) {
    final names = _m['transportNames'] as Map<String, dynamic>;
    return ((names[id] as Map<String, dynamic>)['short'] ?? '').toString();
  }

  String transportFull(String id) {
    final names = _m['transportNames'] as Map<String, dynamic>;
    return ((names[id] as Map<String, dynamic>)['full'] ?? '').toString();
  }
}

class DepartureItem {
  final BusEntry bus;
  final String time;
  final int minutes;
  final bool isFrequency;
  final int order;
  const DepartureItem({
    required this.bus,
    required this.time,
    required this.minutes,
    required this.isFrequency,
    required this.order,
  });
}

class SearchResult {
  final String source;
  final String destination;
  final List<BusEntry> buses;
  const SearchResult(this.source, this.destination, this.buses);
}

int? timeToMinutes12h(String text) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})\s*(am|pm)', caseSensitive: false)
      .firstMatch(text);
  if (m == null) return null;
  var hours = int.parse(m.group(1)!);
  final minutes = int.parse(m.group(2)!);
  final period = m.group(3)!.toLowerCase();
  if (hours == 12) hours = 0;
  if (period == 'pm') hours += 12;
  return hours * 60 + minutes;
}

List<String> departureTimes(BusEntry bus) {
  final out = <String>[];
  for (final raw in bus.times.split(',')) {
    final clean = raw.trim();
    if (clean.isNotEmpty) out.add(clean);
  }
  return out.toSet().toList();
}

/// One card per fixed departure, one card for frequent-service routes,
/// sorted by time (stable), exactly like the website.
List<DepartureItem> buildDepartureItems(List<BusEntry> buses) {
  final items = <DepartureItem>[];
  var order = 0;
  for (final bus in buses) {
    if (bus.hasFrequency) {
      final m = timeToMinutes12h(bus.frequency.first.start);
      if (m != null) {
        items.add(DepartureItem(
            bus: bus,
            time: '',
            minutes: m,
            isFrequency: true,
            order: order++));
      }
      continue;
    }
    for (final time in departureTimes(bus)) {
      final m = timeToMinutes12h(time);
      if (m != null) {
        items.add(DepartureItem(
            bus: bus,
            time: time,
            minutes: m,
            isFrequency: false,
            order: order++));
      }
    }
  }
  items.sort((a, b) {
    final c = a.minutes - b.minutes;
    return c != 0 ? c : a.order - b.order;
  });
  return items;
}

class TransportData {
  final String id;
  final Map<String, LangTexts> _texts;
  final Map<String, Map<String, String>> _places;
  final List<BusEntry> buses;
  late final List<String> allStops;

  TransportData._(this.id, this._texts, this._places, this.buses) {
    final set = <String>{};
    for (final bus in buses) {
      set.addAll(bus.stops);
    }
    allStops = set.toList()..sort(compareStops);
  }

  factory TransportData.fromJson(String id, Map<String, dynamic> json) {
    final texts = (json['texts'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, LangTexts(v as Map<String, dynamic>)),
    );
    final places = (json['placeTranslations'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(
        k,
        (v as Map<String, dynamic>)
            .map((a, b) => MapEntry(a, b.toString())),
      ),
    );

    final buses = <BusEntry>[];
    for (final raw in json['buses'] as List<dynamic>) {
      final m = raw as Map<String, dynamic>;
      final routeText = (m['r'] ?? '') as String;
      final route = routeText.isEmpty
          ? <String>[]
          : routeText.split('|').map((s) => s.trim()).toList();

      final freq = <FrequencySlot>[];
      final rawFreq = m['frequency'];
      if (rawFreq is List) {
        for (final f in rawFreq) {
          final fm = f as Map<String, dynamic>;
          freq.add(FrequencySlot(
              fm['start'] as String, fm['end'] as String, fm['minutes'] as num));
        }
      }

      if (id == 'st') {
        final d = m['d'] as String;
        final stops = <String>[kBhiwandiSource, ...route];
        if (normalize(stops.last) != normalize(d)) stops.add(d);
        buses.add(BusEntry(
          busNo: '',
          finalDestination: d,
          stops: stops,
          times: (m['t'] ?? '') as String,
          frequency: freq,
        ));
      } else {
        buses.add(BusEntry(
          busNo: (m['busNo'] ?? '') as String,
          finalDestination: m['to'] as String,
          stops: [m['from'] as String, ...route, m['to'] as String],
          times: (m['t'] ?? '') as String,
          frequency: freq,
        ));
      }
    }
    return TransportData._(id, texts, places, buses);
  }

  LangTexts t(String lang) => _texts[lang] ?? _texts['en']!;

  String translate(String place, String lang) {
    if (lang == 'en') return place;
    return _places[place]?[lang] ?? place;
  }

  String? actualStop(String typed) {
    final text = normalize(typed);
    for (final stop in allStops) {
      if (text == normalize(stop) ||
          text == normalize(translate(stop, 'hi')) ||
          text == normalize(translate(stop, 'mr'))) {
        return stop;
      }
    }
    return null;
  }

  List<String> possibleDestinations(String source) {
    final set = <String>{};
    final src = normalize(source);
    for (final bus in buses) {
      final stops = bus.stops;
      for (var i = 0; i < stops.length; i++) {
        if (normalize(stops[i]) == src) {
          for (final next in stops.skip(i + 1)) {
            if (normalize(next) != src) set.add(next);
          }
        }
      }
    }
    return set.toList()..sort(compareStops);
  }

  List<BusEntry> matchingBuses(String source, String destination) {
    final src = normalize(source);
    final dst = normalize(destination);
    return buses.where((bus) {
      final stops = bus.stops;
      for (var i = 0; i < stops.length; i++) {
        if (normalize(stops[i]) != src) continue;
        if (stops.skip(i + 1).any((s) => normalize(s) == dst)) return true;
      }
      return false;
    }).toList();
  }

  List<String> journeyStops(BusEntry bus, String source, String destination) {
    final stops = bus.stops;
    final si = stops.indexWhere((s) => normalize(s) == normalize(source));
    if (si == -1) return [];
    var di = -1;
    for (var i = si + 1; i < stops.length; i++) {
      if (normalize(stops[i]) == normalize(destination)) {
        di = i;
        break;
      }
    }
    if (di == -1) return [];
    return stops.sublist(si, di + 1);
  }
}

class DataRepository {
  static final Map<String, TransportData> _transports = {};
  static final Map<String, Map<String, String>> _page2 = {};

  static Future<void> load() async {
    for (final id in ['st', 'kdmt', 'tmt']) {
      final raw = await rootBundle.loadString('assets/data/$id.json');
      _transports[id] =
          TransportData.fromJson(id, jsonDecode(raw) as Map<String, dynamic>);
    }
    final p2 = jsonDecode(await rootBundle.loadString('assets/data/page2.json'))
        as Map<String, dynamic>;
    p2.forEach((lang, v) {
      _page2[lang] = (v as Map<String, dynamic>)
          .map((k, x) => MapEntry(k, x.toString()));
    });
  }

  static TransportData transport(String id) => _transports[id]!;
  static Map<String, String> page2(String lang) =>
      _page2[lang] ?? _page2['en']!;
}
