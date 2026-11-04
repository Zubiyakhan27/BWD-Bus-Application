import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../admin_link.dart';
import '../app_state.dart';
import '../data/transport_data.dart';
import '../theme.dart';
import '../widgets/bus_card.dart';
import '../widgets/common.dart';
import '../widgets/stop_dropdown.dart';

enum _DestState { needSource, noBus, ready }

/// Port of tmt.html / kdmt.html / st.html - one screen, three data sets.
class TransportScreen extends StatefulWidget {
  const TransportScreen({super.key, required this.transportId});

  /// 'tmt', 'kdmt' or 'st'
  final String transportId;

  @override
  State<TransportScreen> createState() => _TransportScreenState();
}

class _TransportScreenState extends State<TransportScreen> {
  late final TransportData _data = DataRepository.transport(widget.transportId);

  final TextEditingController _source = TextEditingController();
  final TextEditingController _destination = TextEditingController();
  final GlobalKey<StopDropdownFieldState> _sourceKey =
      GlobalKey<StopDropdownFieldState>();
  final GlobalKey<StopDropdownFieldState> _destinationKey =
      GlobalKey<StopDropdownFieldState>();
  final ScrollController _scroll = ScrollController();

  _DestState _destState = _DestState.needSource;
  String? _message;

  SearchResult? _last;
  bool _showResults = false;
  List<DepartureItem> _items = const [];
  int _currentIndex = -1;
  List<GlobalKey> _cardKeys = const [];

  String get _lang => AppState.instance.lang;
  LangTexts get _t => _data.t(_lang);

  @override
  void initState() {
    super.initState();
    AppState.instance.addListener(_onLanguageChanged);
  }

  @override
  void dispose() {
    AppState.instance.removeListener(_onLanguageChanged);
    _source.dispose();
    _destination.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------------ state

  void _showError(String text) => setState(() => _message = text);

  void _clearMessage() {
    if (_message != null) setState(() => _message = null);
  }

  /// applyLanguage() of the website.
  void _onLanguageChanged() {
    if (!mounted) return;
    _sourceKey.currentState?.close();
    _destinationKey.currentState?.close();

    final selectedSource = _data.actualStop(_source.text);
    final selectedDestination = _data.actualStop(_destination.text);

    if (selectedSource != null) {
      _source.text = _data.translate(selectedSource, _lang);
      _destState = _DestState.ready;
    } else {
      _destState = _DestState.needSource;
    }
    if (selectedDestination != null) {
      _destination.text = _data.translate(selectedDestination, _lang);
    }

    setState(() {
      if (_last != null) _renderResults();
    });
    if (_showResults) _scheduleScrollToCurrent();
  }

  void _handleSourceSelection(String actualSource) {
    _destination.text = '';
    final possible = _data.possibleDestinations(actualSource);
    if (possible.isEmpty) {
      setState(() {
        _destState = _DestState.noBus;
        _message =
            '${_data.translate(actualSource, _lang)}: ${_t.get('noBusAvailable')}';
      });
      return;
    }
    setState(() => _destState = _DestState.ready);
  }

  void _onSourceInput() {
    _clearMessage();
    final actual = _data.actualStop(_source.text);
    if (actual == null) {
      _destination.text = '';
      _destinationKey.currentState?.close();
      setState(() => _destState = _DestState.needSource);
      return;
    }
    _handleSourceSelection(actual);
  }

  void _onDestinationInput() {
    _clearMessage();
  }

  List<StopOption> _sourceOptions(String query) {
    final q = normalize(query);
    final lang = _lang;
    final out = <StopOption>[];
    for (final stop in _data.allStops) {
      final label = _data.translate(stop, lang);
      if (normalize(stop).contains(q) || normalize(label).contains(q)) {
        out.add(StopOption(stop, label));
      }
    }
    return out;
  }

  List<StopOption> _destinationOptions(String query) {
    final actualSource = _data.actualStop(_source.text);
    if (actualSource == null) return const [];
    final q = normalize(query);
    final lang = _lang;
    final out = <StopOption>[];
    for (final stop in _data.possibleDestinations(actualSource)) {
      final label = _data.translate(stop, lang);
      if (normalize(stop).contains(q) || normalize(label).contains(q)) {
        out.add(StopOption(stop, label));
      }
    }
    return out;
  }

  void _onSearch() {
    FocusScope.of(context).unfocus();
    _sourceKey.currentState?.close();
    _destinationKey.currentState?.close();

    final t = _t;
    final selectedSource = _data.actualStop(_source.text);
    final selectedDestination = _data.actualStop(_destination.text);

    if (selectedSource == null) {
      _showError(t.get('invalidSource'));
      return;
    }
    if (selectedDestination == null) {
      _showError(t.get('invalidDestination'));
      return;
    }
    if (normalize(selectedSource) == normalize(selectedDestination)) {
      _showError(t.get('same'));
      return;
    }

    final buses = _data.matchingBuses(selectedSource, selectedDestination);
    if (buses.isEmpty) {
      _showError(t.get('noRoute'));
      return;
    }

    setState(() {
      _last = SearchResult(selectedSource, selectedDestination, buses);
      _message = null;
      _renderResults();
      _showResults = true;
    });
    _scheduleScrollToCurrent();
  }

  /// Builds the sorted cards and finds the next departure (renderResults()).
  void _renderResults() {
    final last = _last;
    if (last == null) return;
    _items = buildDepartureItems(last.buses);
    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;
    _currentIndex = _items.indexWhere((i) => i.minutes >= currentMinutes);
    _cardKeys = List<GlobalKey>.generate(_items.length, (_) => GlobalKey());
  }

  void _scheduleScrollToCurrent() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_currentIndex >= 0 && _currentIndex < _cardKeys.length) {
        final ctx = _cardKeys[_currentIndex].currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.5,
            duration: Duration.zero,
          );
          return;
        }
      }
      if (_scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  void _showSearch() {
    setState(() => _showResults = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  void _switchTransport(String id) {
    if (id == widget.transportId) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TransportScreen(transportId: id),
      ),
    );
  }

  // ------------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final t = _t;
    final width = MediaQuery.of(context).size.width;
    final compact = width <= 480;

    return PopScope(
      canPop: !_showResults,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _showResults) _showSearch();
      },
      child: Scaffold(
        backgroundColor: C.bg,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final minMain = math.max(0.0, constraints.maxHeight - 85);
              return SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppHeader(
                      controls: [
                        SelectBox(
                          value: widget.transportId,
                          items: const [
                            MapEntry('tmt', 'TMT'),
                            MapEntry('st', 'ST'),
                            MapEntry('kdmt', 'KDMT'),
                          ],
                          onChanged: _switchTransport,
                        ),
                        SelectBox(
                          value: _lang,
                          items: const [
                            MapEntry('en', 'English'),
                            MapEntry('hi', 'हिंदी'),
                            MapEntry('mr', 'मराठी'),
                          ],
                          onChanged: AppState.instance.setLang,
                        ),
                      ],
                    ),
                    ConstrainedBox(
                      constraints: BoxConstraints(minHeight: minMain),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          compact ? 16 : 20,
                          compact ? 28 : 32,
                          compact ? 16 : 20,
                          compact ? 40 : 50,
                        ),
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: _showResults
                              ? _resultsView(t, compact)
                              : _searchView(t, compact),
                        ),
                      ),
                    ),
                    SiteFooter(
                      label: t.get('disclaimerLabel'),
                      text: t.get('disclaimer'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _backButton(String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Center(
        child: BwdButton(
          label: label,
          onTap: onTap,
          color: C.brand,
          pressedColor: C.backHover,
          radius: 10,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          textStyle: const TextStyle(
            color: C.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // ---- search view ---------------------------------------------------------

  Widget _searchView(LangTexts t, bool compact) {
    final id = widget.transportId;

    final String destPlaceholder;
    switch (_destState) {
      case _DestState.needSource:
        destPlaceholder = t.get('chooseSource');
        break;
      case _DestState.noBus:
        destPlaceholder = t.get('noDestinationAvailable');
        break;
      case _DestState.ready:
        destPlaceholder = t.get('destinationPlaceholder');
        break;
    }
    final destEnabled = _destState == _DestState.ready;

    const labelStyle = TextStyle(
      color: C.text,
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 500),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t.transportShort(id),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: C.brand,
                fontSize: compact ? 35 : 40,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              t.transportFull(id),
              textAlign: TextAlign.center,
              style: const TextStyle(color: C.text, fontSize: 15, height: 1.45),
            ),
            const SizedBox(height: 38),
            Text(t.get('source'), style: labelStyle),
            const SizedBox(height: 9),
            StopDropdownField(
              key: _sourceKey,
              controller: _source,
              placeholder: t.get('sourcePlaceholder'),
              enabled: true,
              optionsFor: _sourceOptions,
              emptyText: t.get('noSourceFound'),
              onInput: _onSourceInput,
              openOnInput: () => true,
              canToggle: () => true,
              onToggle: () => _destinationKey.currentState?.close(),
              onPicked: (option) {
                _clearMessage();
                _handleSourceSelection(option.value);
              },
            ),
            const SizedBox(height: 23),
            Text(t.get('destination'), style: labelStyle),
            const SizedBox(height: 9),
            StopDropdownField(
              key: _destinationKey,
              controller: _destination,
              placeholder: destPlaceholder,
              enabled: destEnabled,
              optionsFor: _destinationOptions,
              emptyText: t.get('noDestinationFound'),
              onInput: _onDestinationInput,
              openOnInput: () => _data.actualStop(_source.text) != null,
              canToggle: () => _data.actualStop(_source.text) != null,
              onToggle: () => _sourceKey.currentState?.close(),
              onPicked: (_) => _clearMessage(),
            ),
            const SizedBox(height: 23),
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: compact ? 200 : 180),
                child: BwdButton(
                  label: t.get('search'),
                  onTap: _onSearch,
                  color: C.brand,
                  pressedColor: C.searchHover,
                  radius: 9,
                  width: double.infinity,
                  height: 52,
                  textStyle: const TextStyle(
                    color: C.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            if (_message != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 20),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: C.messageBg,
                  border: Border.all(color: C.border),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  _message!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: C.brand,
                    fontSize: 14,
                    height: 1.6,
                  ),
                ),
              ),
            _backButton(t.get('back'), () => Navigator.of(context).maybePop()),
            Center(
              child: TextButton.icon(
                onPressed: () => openAdminPanel(context, id),
                icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
                label: Text(adminLabel[_lang] ?? adminLabel['en']!),
                style: TextButton.styleFrom(foregroundColor: C.brand),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- results view --------------------------------------------------------

  Widget _resultsView(LangTexts t, bool compact) {
    final last = _last;
    if (last == null) return const SizedBox.shrink();

    final lang = _lang;
    final translatedSource = _data.translate(last.source, lang);
    final translatedDestination = _data.translate(last.destination, lang);
    final note = t.get('note');

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 900),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t.get('resultsTitle'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: C.brand,
                fontSize: compact ? 26 : 31,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${t.get('journey')}: $translatedSource → $translatedDestination',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: C.text,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            if (note.isNotEmpty)
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 650),
                  child: Text(
                    note,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: C.muted,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 30),
            Text(
              '${_items.length} ${t.get('resultCount')}',
              style: const TextStyle(
                color: C.brand,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 17),
            _cardsGrid(t, last, compact),
            _backButton(t.get('resultsBack'), _showSearch),
          ],
        ),
      ),
    );
  }

  Widget _cardsGrid(LangTexts t, SearchResult last, bool compact) {
    final cards = <Widget>[
      for (var i = 0; i < _items.length; i++)
        KeyedSubtree(
          key: _cardKeys[i],
          child: BusCardView(
            transportId: widget.transportId,
            item: _items[i],
            data: _data,
            t: t,
            lang: _lang,
            sourceName: last.source,
            destinationName: last.destination,
            highlight: i == _currentIndex,
          ),
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 20.0;
        var columns = 1;
        if (!compact) {
          columns = ((constraints.maxWidth + gap) / (290 + gap)).floor();
          if (columns < 1) columns = 1;
        }
        columns = math.min(columns, math.max(1, cards.length));

        if (columns == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(height: gap),
                cards[i],
              ],
            ],
          );
        }

        final rows = <Widget>[];
        for (var start = 0; start < cards.length; start += columns) {
          final cells = <Widget>[];
          for (var c = 0; c < columns; c++) {
            if (c > 0) cells.add(const SizedBox(width: gap));
            final index = start + c;
            cells.add(
              Expanded(
                child: index < cards.length ? cards[index] : const SizedBox(),
              ),
            );
          }
          if (rows.isNotEmpty) rows.add(const SizedBox(height: gap));
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: cells,
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}
