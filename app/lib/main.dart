import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'change_password_dialog.dart';
import 'history_service.dart';
import 'local_auth_service.dart';
import 'login_page.dart';

const _ink = Color(0xFF172A25);
const _muted = Color(0xFF66756F);
const _canvas = Color(0xFFF4F7F5);
const _green = Color(0xFF146B55);
const _greenPale = Color(0xFFE6F3EE);
const _border = Color(0xFFE1E8E4);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SaringApp());
}

class SaringApp extends StatelessWidget {
  const SaringApp({
    super.key,
    this.assetBundle,
    this.authService,
    this.historyService,
  });

  final AssetBundle? assetBundle;
  final LocalAuthService? authService;
  final HistoryService? historyService;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _green,
      primary: _green,
      surface: Colors.white,
    );

    return MaterialApp(
      title: 'SARING - Pemeriksa SMS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: _canvas,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: _canvas,
          foregroundColor: _ink,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: _AuthGate(
        assetBundle: assetBundle,
        authService: authService,
        historyService: historyService,
      ),
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate({
    required this.assetBundle,
    required this.authService,
    required this.historyService,
  });

  final AssetBundle? assetBundle;
  final LocalAuthService? authService;
  final HistoryService? historyService;

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  late final LocalAuthService _auth = widget.authService ?? LocalAuthService();
  String? _userId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    try {
      final userId = await _auth.restoreSession();
      if (mounted) setState(() => _userId = userId);
    } catch (_) {
      // If secure storage is unavailable, require a fresh local sign-in.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _authenticated(String userId) {
    setState(() => _userId = userId);
  }

  Future<void> _signOut() async {
    try {
      await _auth.signOut();
    } catch (_) {
      // Clear the local token even if the backend is temporarily unreachable.
    } finally {
      if (mounted) setState(() => _userId = null);
    }
  }

  Future<void> _changePassword() async {
    final changed = await showChangePasswordDialog(context, auth: _auth);
    if (changed && mounted) setState(() => _userId = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final userId = _userId;
    if (userId == null) {
      return LoginPage(auth: _auth, onAuthenticated: _authenticated);
    }
    return SmsHomePage(
      assetBundle: widget.assetBundle,
      historyService: widget.historyService,
      userId: userId,
      onSignOut: _signOut,
      onChangePassword: _changePassword,
    );
  }
}

class SmsHomePage extends StatefulWidget {
  const SmsHomePage({
    super.key,
    this.assetBundle,
    this.historyService,
    required this.userId,
    required this.onSignOut,
    required this.onChangePassword,
  });

  final AssetBundle? assetBundle;
  final HistoryService? historyService;
  final String userId;
  final VoidCallback onSignOut;
  final VoidCallback onChangePassword;

  @override
  State<SmsHomePage> createState() => _SmsHomePageState();
}

class _ComparisonPrediction {
  const _ComparisonPrediction({
    required this.naiveBayes,
    required this.logisticRegression,
  });

  final SmsPrediction naiveBayes;
  final SmsPrediction logisticRegression;

  bool get agree => naiveBayes.label == logisticRegression.label;
  bool get hasFraud =>
      naiveBayes.label == 'Penipuan' || logisticRegression.label == 'Penipuan';
}

class _SmsHomePageState extends State<SmsHomePage> {
  final _controller = TextEditingController();
  late final Future<SmsClassifier> _classifier = _loadClassifier();
  late final HistoryService _history =
      widget.historyService ?? HistoryService();

  int _tabIndex = 0;
  _ComparisonPrediction? _prediction;
  bool _unrecognizedText = false;
  List<HistoryEntry> _historyEntries = const [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final entries = await _history.load(widget.userId);
    if (mounted) {
      setState(() => _historyEntries = entries);
    }
  }

  Future<SmsClassifier> _loadClassifier() async {
    final bundle = widget.assetBundle ?? rootBundle;
    final jsonText = await bundle.loadString('assets/sms_models.json');
    return SmsClassifier.fromJson(jsonDecode(jsonText) as Map<String, dynamic>);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _analyze(SmsClassifier classifier) async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    final nb = classifier.predict(text, SmsClassifier.naiveBayes);
    final lr = classifier.predict(text, SmsClassifier.logisticRegression);
    if (nb == null || lr == null) {
      setState(() {
        _prediction = null;
        _unrecognizedText = true;
      });
      FocusScope.of(context).unfocus();
      return;
    }

    final result = _ComparisonPrediction(
      naiveBayes: nb,
      logisticRegression: lr,
    );
    setState(() {
      _prediction = result;
      _unrecognizedText = false;
    });
    FocusScope.of(context).unfocus();

    final entry = HistoryEntry(
      text: text,
      analyzedAt: DateTime.now(),
      naiveBayesLabel: nb.label,
      naiveBayesScore: nb.score,
      logisticLabel: lr.label,
      logisticScore: lr.score,
    );
    final updated = await _history.add(widget.userId, entry);
    if (mounted) {
      setState(() => _historyEntries = updated);
    }
  }

  void _clear() {
    _controller.clear();
    setState(() {
      _prediction = null;
      _unrecognizedText = false;
    });
  }

  Future<void> _deleteHistoryEntry(HistoryEntry entry) async {
    final updated = await _history.remove(widget.userId, entry);
    if (mounted) {
      setState(() => _historyEntries = updated);
    }
  }

  Future<void> _clearHistory() async {
    await _history.clear(widget.userId);
    if (mounted) {
      setState(() => _historyEntries = const []);
    }
  }

  void _inspectHistoryEntry(HistoryEntry entry) {
    _controller.text = entry.text;
    _controller.selection = TextSelection.collapsed(offset: entry.text.length);
    setState(() {
      _tabIndex = 0;
      _unrecognizedText = false;
      _prediction = _ComparisonPrediction(
        naiveBayes: SmsPrediction(
          label: entry.naiveBayesLabel,
          score: entry.naiveBayesScore,
        ),
        logisticRegression: SmsPrediction(
          label: entry.logisticLabel,
          score: entry.logisticScore,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SmsClassifier>(
      future: _classifier,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Model tidak dapat dimuat. Pastikan assets/sms_models.json tersedia.\n\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final classifier = snapshot.data!;
        return Scaffold(
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            backgroundColor: Colors.white,
            indicatorColor: _greenPale,
            onDestinationSelected: (index) => setState(() => _tabIndex = index),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.manage_search_rounded),
                label: 'Periksa',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: _historyEntries.isNotEmpty,
                  label: Text('${_historyEntries.length}'),
                  backgroundColor: _green,
                  child: const Icon(Icons.history_rounded),
                ),
                label: 'Riwayat',
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: _tabIndex == 0
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                        children: [
                          _BrandHeader(
                            userId: widget.userId,
                            onSignOut: widget.onSignOut,
                            onChangePassword: widget.onChangePassword,
                          ),
                          const SizedBox(height: 18),
                          const _HeroCard(),
                          const SizedBox(height: 28),
                          const Text(
                            'Periksa pesan',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            'Tempel isi SMS, lalu kedua algoritma akan menganalisis otomatis.',
                            style: TextStyle(color: _muted, fontSize: 14),
                          ),
                          const SizedBox(height: 14),
                          _InputCard(
                            controller: _controller,
                            onTextChanged: () => setState(() {
                              _prediction = null;
                              _unrecognizedText = false;
                            }),
                            onPaste: () async {
                              final data = await Clipboard.getData(
                                Clipboard.kTextPlain,
                              );
                              if (data?.text != null) {
                                _controller.text = data!.text!;
                                _controller.selection = TextSelection.collapsed(
                                  offset: _controller.text.length,
                                );
                                setState(() {
                                  _prediction = null;
                                  _unrecognizedText = false;
                                });
                              }
                            },
                            onClear: _clear,
                            onAnalyze: () => _analyze(classifier),
                          ),
                          if (_unrecognizedText) ...[
                            const SizedBox(height: 14),
                            const _NoticeCard(
                              icon: Icons.info_outline_rounded,
                              message:
                                  'Kata-kata dalam pesan ini belum dikenali model. Coba tempel isi SMS yang lebih lengkap.',
                            ),
                          ],
                          if (_prediction case final prediction?) ...[
                            const SizedBox(height: 14),
                            _ComparisonResultCard(prediction: prediction),
                          ],
                          const SizedBox(height: 18),
                          const _PrivacyCard(),
                          const SizedBox(height: 14),
                          const _EvaluationCard(),
                          const SizedBox(height: 14),
                          const Text(
                            'Gunakan hasil sebagai peringatan awal. Verifikasi pengirim melalui kanal resmi sebelum bertindak.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: _muted,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      )
                    : _HistoryView(
                        userId: widget.userId,
                        entries: _historyEntries,
                        onSignOut: widget.onSignOut,
                        onChangePassword: widget.onChangePassword,
                        onSelect: _inspectHistoryEntry,
                        onDelete: _deleteHistoryEntry,
                        onClearAll: _clearHistory,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EvaluationCard extends StatelessWidget {
  const _EvaluationCard();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: _border),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: const CircleAvatar(
            backgroundColor: _greenPale,
            child: Icon(Icons.compare_arrows_rounded, color: _green),
          ),
          title: const Text(
            'Perbandingan evaluasi model',
            style: TextStyle(color: _ink, fontWeight: FontWeight.w800),
          ),
          subtitle: const Text(
            'Hasil uji pada dataset, bukan skor pesan ini',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
          children: const [
            _EvaluationMetricRow(
              label: 'Metrik',
              naiveBayes: 'Naive Bayes',
              logistic: 'Logistic Reg.',
              header: true,
            ),
            Divider(height: 1, color: _border),
            _EvaluationMetricRow(
              label: 'Accuracy',
              naiveBayes: '92,58%',
              logistic: '91,70%',
            ),
            _EvaluationMetricRow(
              label: 'Macro precision',
              naiveBayes: '91,28%',
              logistic: '90,52%',
            ),
            _EvaluationMetricRow(
              label: 'Macro recall',
              naiveBayes: '90,78%',
              logistic: '89,19%',
            ),
            _EvaluationMetricRow(
              label: 'Macro F1',
              naiveBayes: '91,02%',
              logistic: '89,80%',
              highlight: true,
            ),
            Divider(height: 1, color: _border),
            SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Pemeriksaan kestabilan: repeated stratified 5-fold CV, 5 pengulangan',
                style: TextStyle(
                  color: _ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _EvaluationMetricRow(
              label: 'Macro F1 CV',
              naiveBayes: '92,11% ± 1,89%',
              logistic: '91,42% ± 2,04%',
            ),
            SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Data uji holdout: 229 SMS dari pembagian stratified 80:20. '
                'Pada evaluasi ini, Macro F1 Naive Bayes lebih tinggi. '
                'Nilai CV ditampilkan sebagai rata-rata ± simpangan baku; '
                'hasil ini tidak menjamin model selalu unggul.',
                style: TextStyle(color: _muted, fontSize: 12, height: 1.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EvaluationMetricRow extends StatelessWidget {
  const _EvaluationMetricRow({
    required this.label,
    required this.naiveBayes,
    required this.logistic,
    this.highlight = false,
    this.header = false,
  });

  final String label;
  final String naiveBayes;
  final String logistic;
  final bool highlight;
  final bool header;

  @override
  Widget build(BuildContext context) {
    final weight = header || highlight ? FontWeight.w800 : FontWeight.w600;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: TextStyle(
                color: header ? _muted : _ink,
                fontSize: 11,
                fontWeight: header ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              naiveBayes,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: header ? _muted : _green,
                fontSize: 11,
                fontWeight: weight,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              logistic,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: header ? _muted : _ink,
                fontSize: 11,
                fontWeight: weight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({
    required this.userId,
    required this.onSignOut,
    required this.onChangePassword,
  });

  final String userId;
  final VoidCallback onSignOut;
  final VoidCallback onChangePassword;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            'assets/saring_logo.png',
            width: 42,
            height: 42,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: 11),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SARING',
              style: TextStyle(
                color: _ink,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.7,
              ),
            ),
            Text(
              'PEMERIKSA PESAN',
              style: TextStyle(
                color: _muted,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: _greenPale,
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            children: [
              Icon(Icons.cloud_done_outlined, color: _green, size: 14),
              SizedBox(width: 5),
              Text(
                'API',
                style: TextStyle(
                  color: _green,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 2),
        IconButton(
          tooltip: 'Ubah kata sandi',
          onPressed: onChangePassword,
          icon: const Icon(Icons.key_rounded),
          color: _muted,
        ),
        IconButton(
          tooltip: 'Keluar dari akun $userId',
          onPressed: onSignOut,
          icon: const Icon(Icons.logout_rounded),
          color: _muted,
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF173D32), Color(0xFF205C49)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A173D32),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeroTag(),
          SizedBox(height: 12),
          Text(
            'Kenali pesan\nyang mencurigakan.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              height: 1.13,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 9),
          Text(
            'Periksa indikasi penipuan, promosi, atau pesan normal dengan model pembelajaran mesin.',
            style: TextStyle(color: Color(0xFFD0DED8), height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _HeroTag extends StatelessWidget {
  const _HeroTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF285748),
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Text(
        'ASISTEN KEAMANAN SMS',
        style: TextStyle(
          color: Color(0xFFD5EEE4),
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _InputCard extends StatelessWidget {
  const _InputCard({
    required this.controller,
    required this.onTextChanged,
    required this.onPaste,
    required this.onClear,
    required this.onAnalyze,
  });

  final TextEditingController controller;
  final VoidCallback onTextChanged;
  final VoidCallback onPaste;
  final VoidCallback onClear;
  final VoidCallback onAnalyze;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Isi pesan SMS',
                style: TextStyle(color: _ink, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '${controller.text.length} karakter',
                style: const TextStyle(color: _muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            onChanged: (_) => onTextChanged(),
            minLines: 5,
            maxLines: 8,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Tempel isi pesan yang ingin diperiksa...',
              hintStyle: const TextStyle(color: Color(0xFF9AA8A2)),
              filled: true,
              fillColor: const Color(0xFFFAFCFB),
              contentPadding: const EdgeInsets.all(15),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: _border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: _border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: _green, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onPaste,
              icon: const Icon(Icons.content_paste_rounded, size: 17),
              label: const Text('Tempel dari clipboard'),
              style: TextButton.styleFrom(foregroundColor: _green),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: controller.text.trim().isEmpty ? null : onAnalyze,
                  icon: const Icon(Icons.manage_search_rounded),
                  label: const Text('Analisis pesan'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFB9C8C2),
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              if (controller.text.isNotEmpty) ...[
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Hapus teks',
                  onPressed: onClear,
                  icon: const Icon(Icons.delete_outline_rounded),
                  style: IconButton.styleFrom(
                    foregroundColor: _green,
                    backgroundColor: _greenPale,
                    minimumSize: const Size(52, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

(Color, Color, String, IconData) _labelVisuals(String label) => switch (label) {
  'Penipuan' => (
    const Color(0xFFB93832),
    const Color(0xFFFFEFED),
    'Perlu diwaspadai',
    Icons.warning_amber_rounded,
  ),
  'Promosi' => (
    const Color(0xFF9A6500),
    const Color(0xFFFFF5D9),
    'Terindikasi promosi',
    Icons.local_offer_outlined,
  ),
  _ => (_green, _greenPale, 'Pesan normal', Icons.check_rounded),
};

class _ComparisonResultCard extends StatelessWidget {
  const _ComparisonResultCard({required this.prediction});

  final _ComparisonPrediction prediction;

  @override
  Widget build(BuildContext context) {
    final agree = prediction.agree;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'HASIL PERBANDINGAN 2 ALGORITMA',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: agree ? _greenPale : const Color(0xFFFFF5D9),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  agree ? 'Sepakat' : 'Berbeda',
                  style: TextStyle(
                    color: agree ? _green : const Color(0xFF765100),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _AlgorithmResultTile(
            title: 'Multinomial Naive Bayes',
            prediction: prediction.naiveBayes,
          ),
          const SizedBox(height: 12),
          _AlgorithmResultTile(
            title: 'Logistic Regression',
            prediction: prediction.logisticRegression,
          ),
          const SizedBox(height: 12),
          const Text(
            'Skor ini bukan probabilitas terkalibrasi dan tidak menjamin pesan benar atau salah.',
            style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
          ),
          if (prediction.hasFraud) ...[
            const SizedBox(height: 14),
            const _NoticeCard(
              icon: Icons.lock_outline_rounded,
              message:
                  'Jangan bagikan OTP, kata sandi, uang, atau data pribadi. Verifikasi pengirim melalui kanal resmi.',
            ),
          ],
        ],
      ),
    );
  }
}

class _AlgorithmResultTile extends StatelessWidget {
  const _AlgorithmResultTile({
    required this.title,
    required this.prediction,
  });

  final String title;
  final SmsPrediction prediction;

  @override
  Widget build(BuildContext context) {
    final (accent, tint, descriptor, icon) = _labelVisuals(prediction.label);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFCFB),
        border: Border.all(color: _border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                child: Icon(icon, color: accent, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      prediction.label,
                      style: TextStyle(
                        color: accent,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    descriptor,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text(
                'Skor model',
                style: TextStyle(color: _ink, fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '${(prediction.score * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  color: accent,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              minHeight: 6,
              value: prediction.score.clamp(0, 1).toDouble(),
              color: accent,
              backgroundColor: tint,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView({
    required this.userId,
    required this.entries,
    required this.onSignOut,
    required this.onChangePassword,
    required this.onSelect,
    required this.onDelete,
    required this.onClearAll,
  });

  final String userId;
  final List<HistoryEntry> entries;
  final VoidCallback onSignOut;
  final VoidCallback onChangePassword;
  final ValueChanged<HistoryEntry> onSelect;
  final ValueChanged<HistoryEntry> onDelete;
  final VoidCallback onClearAll;

  String _formatTime(DateTime time) {
    final local = time.toLocal();
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
      children: [
        _BrandHeader(
          userId: userId,
          onSignOut: onSignOut,
          onChangePassword: onChangePassword,
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Riwayat analisis',
                    style: TextStyle(
                      color: _ink,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Disimpan lokal di perangkat. Ketuk item untuk melihat ulang.',
                    style: TextStyle(color: _muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            if (entries.isNotEmpty)
              TextButton.icon(
                onPressed: onClearAll,
                icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                label: const Text('Hapus semua'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFB93832),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (entries.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: _border),
            ),
            child: const Column(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: _greenPale,
                  child: Icon(Icons.history_rounded, color: _green, size: 28),
                ),
                SizedBox(height: 14),
                Text(
                  'Belum ada riwayat analisis',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Pesan yang sudah diperiksa di tab Periksa akan otomatis tercatat di sini.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _muted, fontSize: 13, height: 1.45),
                ),
              ],
            ),
          )
        else
          for (final entry in entries) ...[
            _HistoryCard(
              entry: entry,
              formattedTime: _formatTime(entry.analyzedAt),
              onTap: () => onSelect(entry),
              onDelete: () => onDelete(entry),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.entry,
    required this.formattedTime,
    required this.onTap,
    required this.onDelete,
  });

  final HistoryEntry entry;
  final String formattedTime;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final (nbAccent, nbTint, _, _) = _labelVisuals(entry.naiveBayesLabel);
    final (lrAccent, lrTint, _, _) = _labelVisuals(entry.logisticLabel);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: _border),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    formattedTime,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: entry.agree
                          ? _greenPale
                          : const Color(0xFFFFF5D9),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      entry.agree ? 'Sepakat' : 'Berbeda',
                      style: TextStyle(
                        color: entry.agree ? _green : const Color(0xFF765100),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Hapus riwayat ini',
                    onPressed: onDelete,
                    icon: const Icon(Icons.close_rounded, size: 18),
                    color: _muted,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                entry.text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _ink, fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _MiniPredictionPill(
                    algorithm: 'NB',
                    label: entry.naiveBayesLabel,
                    score: entry.naiveBayesScore,
                    accent: nbAccent,
                    tint: nbTint,
                  ),
                  _MiniPredictionPill(
                    algorithm: 'LR',
                    label: entry.logisticLabel,
                    score: entry.logisticScore,
                    accent: lrAccent,
                    tint: lrTint,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniPredictionPill extends StatelessWidget {
  const _MiniPredictionPill({
    required this.algorithm,
    required this.label,
    required this.score,
    required this.accent,
    required this.tint,
  });

  final String algorithm;
  final String label;
  final double score;
  final Color accent;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        '$algorithm: $label (${(score * 100).toStringAsFixed(0)}%)',
        style: TextStyle(
          color: accent,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF765100);
    const tint = Color(0xFFFFF5D9);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tint,
        border: Border.all(color: const Color(0xFFF0DEAE)),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: accent, size: 19),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: accent, height: 1.4, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1EF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: Colors.white,
            child: Icon(Icons.verified_user_outlined, size: 17, color: _green),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Privasi tetap terjaga',
                  style: TextStyle(color: _ink, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 4),
                Text(
                  'Pesan diproses di perangkat ini. Aplikasi tidak membaca SMS otomatis dan tidak mengirim teks ke server.',
                  style: TextStyle(color: _muted, fontSize: 12, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SmsPrediction {
  const SmsPrediction({required this.label, required this.score});

  final String label;
  final double score;
}

class SmsClassifier {
  SmsClassifier._({
    required this.classOrder,
    required this.vocabulary,
    required this.idf,
    required this.models,
  });

  static const naiveBayes = 'Multinomial Naive Bayes';
  static const logisticRegression = 'Logistic Regression';
  static final _tokenRegex = RegExp(r'[\p{L}\p{N}_]+', unicode: true);

  final List<String> classOrder;
  final Map<String, int> vocabulary;
  final List<double> idf;
  final Map<String, dynamic> models;

  factory SmsClassifier.fromJson(Map<String, dynamic> json) {
    final vectorizer = json['vectorizer'] as Map<String, dynamic>;
    final rawVocabulary = vectorizer['vocabulary'] as Map<String, dynamic>;
    final rawModels = json['models'] as Map<String, dynamic>;
    return SmsClassifier._(
      classOrder: (json['classOrder'] as List<dynamic>).cast<String>(),
      vocabulary: rawVocabulary.map(
        (key, value) => MapEntry(key, (value as num).toInt()),
      ),
      idf: (vectorizer['idf'] as List<dynamic>)
          .map((value) => (value as num).toDouble())
          .toList(growable: false),
      models: rawModels,
    );
  }

  SmsPrediction? predict(String text, String modelName) {
    final counts = <int, int>{};
    for (final match in _tokenRegex.allMatches(text.toLowerCase())) {
      final token = match.group(0)!;
      if (token.runes.length < 2) continue;
      final index = vocabulary[token];
      if (index != null) {
        counts.update(index, (count) => count + 1, ifAbsent: () => 1);
      }
    }
    if (counts.isEmpty) return null;

    final weighted = <int, double>{};
    var squaredNorm = 0.0;
    for (final entry in counts.entries) {
      final value = entry.value * idf[entry.key];
      weighted[entry.key] = value;
      squaredNorm += value * value;
    }
    final norm = math.sqrt(squaredNorm);
    if (norm == 0) return null;
    for (final index in weighted.keys.toList()) {
      weighted[index] = weighted[index]! / norm;
    }

    final model = models[modelName] as Map<String, dynamic>;
    final scores = <double>[];
    if (model['type'] == 'multinomial_nb') {
      final priors = (model['classLogPrior'] as List<dynamic>)
          .map((value) => (value as num).toDouble())
          .toList(growable: false);
      final rows = model['featureLogProb'] as List<dynamic>;
      for (var classIndex = 0; classIndex < classOrder.length; classIndex++) {
        final row = rows[classIndex] as List<dynamic>;
        var score = priors[classIndex];
        for (final entry in weighted.entries) {
          score += entry.value * (row[entry.key] as num).toDouble();
        }
        scores.add(score);
      }
    } else {
      final coefficients = model['coefficients'] as List<dynamic>;
      final intercepts = model['intercepts'] as List<dynamic>;
      for (var classIndex = 0; classIndex < classOrder.length; classIndex++) {
        final row = coefficients[classIndex] as List<dynamic>;
        var score = (intercepts[classIndex] as num).toDouble();
        for (final entry in weighted.entries) {
          score += entry.value * (row[entry.key] as num).toDouble();
        }
        scores.add(score);
      }
    }

    final maximum = scores.reduce((left, right) => left > right ? left : right);
    final probabilities = scores
        .map((score) => math.exp(score - maximum))
        .toList();
    final total = probabilities.fold<double>(0, (sum, value) => sum + value);
    var winner = 0;
    for (var index = 1; index < probabilities.length; index++) {
      if (probabilities[index] > probabilities[winner]) winner = index;
    }
    return SmsPrediction(
      label: classOrder[winner],
      score: probabilities[winner] / total,
    );
  }
}
