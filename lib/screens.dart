import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'sky.dart';
import 'store.dart';
import 'theme.dart';

/// Staggered entrance: each card fades + slides up with a small delay.
class _Entrance extends StatefulWidget {
  const _Entrance({required this.delay, required this.child});

  final Duration delay;
  final Widget child;

  @override
  State<_Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<_Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final Animation<double> _fade =
      CurvedAnimation(parent: _c, curve: Curves.easeOut);
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.18),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _fade,
        child: SlideTransition(position: _slide, child: widget.child),
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final TasbihStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.palette;
        final dhikrs = store.allDhikrs;
        return Scaffold(
          backgroundColor: Colors.transparent,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            title: const Text(
              'تسبيح',
              style: TextStyle(
                fontFamily: 'Amiri',
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: warmWhite,
              ),
            ),
          ),
          body: AnimatedContainer(
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: p.gradient,
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Daily total chip.
                  _Entrance(
                    delay: const Duration(milliseconds: 40),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: p.surface.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: p.border),
                      ),
                      child: Text(
                        'إجمالي اليوم: ${store.dailyTotal}',
                        style: TextStyle(
                          color: p.goldLight,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Theme picker.
                  _Entrance(
                    delay: const Duration(milliseconds: 120),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: SunsetTheme.values.map((t) {
                          final selected = store.theme == t;
                          return Expanded(
                            child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 4),
                              child: AnimatedContainer(
                                duration:
                                    const Duration(milliseconds: 300),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? palettes[t]!.gold.withValues(alpha: 0.22)
                                      : p.surface.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: selected
                                        ? palettes[t]!.gold
                                        : p.border,
                                    width: selected ? 1.6 : 1,
                                  ),
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    store.setTheme(t);
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10, horizontal: 4),
                                    child: Text(
                                      themeNames[t]!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: selected
                                            ? palettes[t]!.goldLight
                                            : p.muted,
                                        fontSize: 13.5,
                                        fontWeight: selected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Dhikr list.
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
                      itemCount: dhikrs.length,
                      itemBuilder: (context, i) {
                        final d = dhikrs[i];
                        final progress = d.target > 0
                            ? (d.count / d.target).clamp(0.0, 1.0)
                            : 0.0;
                        final done = d.count >= d.target;
                        return _Entrance(
                          delay: Duration(milliseconds: 160 + i * 55),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _DhikrCard(
                              dhikr: d,
                              progress: progress,
                              done: done,
                              palette: p,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => CounterScreen(
                                    store: store,
                                    dhikrId: d.id,
                                  ),
                                ),
                              ),
                              onReset: () => store.resetDhikr(d),
                              onEdit: d.isPreset
                                  ? null
                                  : () => _showDhikrDialog(
                                        context, store,
                                        editing: d),
                              onDelete: d.isPreset
                                  ? null
                                  : () => store.deleteCustom(d.id),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showDhikrDialog(context, store),
            backgroundColor: p.gold,
            foregroundColor: const Color(0xFF3A2503),
            icon: const Icon(Icons.add),
            label: const Text(
              'أضف ذكرًا',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }
}

class _DhikrCard extends StatelessWidget {
  const _DhikrCard({
    required this.dhikr,
    required this.progress,
    required this.done,
    required this.palette,
    required this.onTap,
    required this.onReset,
    this.onEdit,
    this.onDelete,
  });

  final Dhikr dhikr;
  final double progress;
  final bool done;
  final ThemePalette palette;
  final VoidCallback onTap;
  final VoidCallback onReset;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: done
                ? p.gold.withValues(alpha: 0.14)
                : p.surface.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: done ? p.gold.withValues(alpha: 0.7) : p.border,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      dhikr.name,
                      style: const TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: warmWhite,
                        height: 1.4,
                      ),
                    ),
                  ),
                  if (done)
                    Icon(Icons.check_circle, color: p.gold, size: 24),
                  IconButton(
                    onPressed: onReset,
                    icon: Icon(Icons.refresh, color: p.muted, size: 21),
                    tooltip: 'إعادة العد',
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(6),
                  ),
                  if (onEdit != null)
                    IconButton(
                      onPressed: onEdit,
                      icon: Icon(Icons.edit, color: p.muted, size: 20),
                      tooltip: 'تعديل',
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(6),
                    ),
                  if (onDelete != null)
                    IconButton(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline,
                          color: Color(0xFFF87171), size: 20),
                      tooltip: 'حذف',
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(6),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0, end: progress),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) =>
                            LinearProgressIndicator(
                          value: value,
                          minHeight: 8,
                          backgroundColor: p.surfaceAlt,
                          valueColor: AlwaysStoppedAnimation<Color>(p.gold),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${dhikr.count} / ${dhikr.target}',
                    style: TextStyle(
                      color: p.goldLight,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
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

Future<void> _showDhikrDialog(
  BuildContext context,
  TasbihStore store, {
  Dhikr? editing,
}) async {
  final nameController = TextEditingController(text: editing?.name ?? '');
  final targetController =
      TextEditingController(text: editing?.target.toString() ?? '100');
  final p = store.palette;
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: p.border),
      ),
      title: Text(
        editing == null ? 'أضف ذكرًا جديدًا' : 'تعديل الذكر',
        style: const TextStyle(
          fontFamily: 'Amiri',
          color: warmWhite,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: nameController,
            autofocus: true,
            style: const TextStyle(color: warmWhite, fontFamily: 'Amiri'),
            decoration: InputDecoration(
              labelText: 'نص الذكر',
              labelStyle: TextStyle(color: p.muted),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: p.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: p.gold),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: targetController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(color: warmWhite),
            decoration: InputDecoration(
              labelText: 'الهدف (عدد المرات)',
              labelStyle: TextStyle(color: p.muted),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: p.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: p.gold),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('إلغاء', style: TextStyle(color: p.muted)),
        ),
        ElevatedButton(
          onPressed: () {
            final name = nameController.text.trim();
            final target = int.tryParse(targetController.text) ?? 0;
            if (name.isEmpty || target < 1 || target > 10000) return;
            if (editing == null) {
              store.addCustom(name, target);
            } else {
              store.updateCustom(editing.id, name, target);
            }
            Navigator.of(context).pop();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: p.gold,
            foregroundColor: const Color(0xFF3A2503),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('حفظ',
              style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  );
}

/// ---------------------------------------------------------------------------
/// Counter screen
/// ---------------------------------------------------------------------------

class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key, required this.store, required this.dhikrId});

  final TasbihStore store;
  final String dhikrId;

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late AnimationController _progressController;
  late AnimationController _popController;
  late AnimationController _skyController; // star twinkle
  Offset? _ripplePos;
  int _rippleKey = 0;
  bool _completionShown = false;

  TasbihStore get store => widget.store;

  Dhikr get _dhikr =>
      store.allDhikrs.firstWhere((d) => d.id == widget.dhikrId);

  double get _progress => _dhikr.target > 0
      ? (_dhikr.count / _dhikr.target).clamp(0.0, 1.0)
      : 0.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    )..value = _progress;
    _popController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    );
    _skyController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    store.addListener(_onStoreChanged);
  }

  void _onStoreChanged() {
    if (!mounted) return;
    _progressController.animateTo(
      _progress,
      curve: Curves.easeOutCubic,
    );
    // Reset the completion guard when the count drops back below target.
    if (_dhikr.count < _dhikr.target) _completionShown = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) store.refreshDay();
  }

  @override
  void dispose() {
    store.removeListener(_onStoreChanged);
    WidgetsBinding.instance.removeObserver(this);
    _progressController.dispose();
    _popController.dispose();
    _skyController.dispose();
    super.dispose();
  }

  void _tap(Offset position) {
    HapticFeedback.lightImpact();
    _popController.forward().then((_) {
      if (mounted) _popController.reverse();
    });
    setState(() {
      _ripplePos = position;
      _rippleKey++;
    });
    final completed = store.increment(_dhikr);
    if (completed && !_completionShown) {
      _completionShown = true;
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 450), () {
        if (mounted) _showCompletion();
      });
    }
  }

  Future<void> _showCompletion() async {
    final d = _dhikr;
    final p = store.palette;
    final virtue = dhikrVirtues[d.id];
    final all = store.allDhikrs;
    final idx = all.indexWhere((e) => e.id == d.id);
    final next = idx >= 0 && idx + 1 < all.length ? all[idx + 1] : null;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'إغلاق',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (context, _, __) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    p.goldLight.withValues(alpha: 0.95),
                    p.gold,
                    const Color(0xFFD97706),
                  ],
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: p.gold.withValues(alpha: 0.45),
                    blurRadius: 32,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events,
                      size: 54, color: Color(0xFF3A2503)),
                  const SizedBox(height: 10),
                  const Text(
                    'تقبل الله',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3A2503),
                    ),
                  ),
                  Text(
                    'أكملت ${d.target} مرة — ${d.name}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 18,
                      color: Color(0xFF451A03),
                    ),
                  ),
                  if (virtue != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'فضل الذكر',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3A2503),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            virtue,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 17,
                              height: 1.7,
                              color: Color(0xFF451A03),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            store.resetDhikr(d);
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3A2503),
                            foregroundColor: p.goldLight,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding:
                                const EdgeInsets.symmetric(vertical: 13),
                          ),
                          child: const Text('أعد الذكر',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            if (next != null) {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => CounterScreen(
                                    store: store,
                                    dhikrId: next.id,
                                  ),
                                ),
                              );
                            } else {
                              Navigator.of(context).pop();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF3A2503),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding:
                                const EdgeInsets.symmetric(vertical: 13),
                          ),
                          child: Text(
                            next == null ? 'رجوع' : 'الذكر التالي',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      transitionBuilder: (context, animation, _, child) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.elasticOut);
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.7, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final p = store.palette;
        final d = _dhikr;
        final done = d.count >= d.target;
        return Scaffold(
          backgroundColor: Colors.transparent,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: warmWhite),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.refresh, color: p.muted),
                tooltip: 'إعادة العد',
                onPressed: () {
                  HapticFeedback.selectionClick();
                  store.resetDhikr(d);
                },
              ),
            ],
          ),
          body: AnimatedContainer(
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: p.gradient,
              ),
            ),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => _tap(details.localPosition),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Sky: sun/moon + stars, driven by animated progress.
                  AnimatedBuilder(
                    animation: Listenable.merge(
                        [_progressController, _skyController]),
                    builder: (context, _) => CustomPaint(
                      painter: SkyPainter(
                        progress: _progressController.value,
                        palette: p,
                        time: _skyController.value * 8,
                      ),
                    ),
                  ),
                  // Tap ripple from the exact touch point.
                  if (_ripplePos != null)
                    Positioned.fill(
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(_rippleKey),
                        tween: Tween<double>(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 550),
                        curve: Curves.easeOut,
                        builder: (context, value, _) {
                          return CustomPaint(
                            painter: _RipplePainter(
                              center: _ripplePos!,
                              radius: value * 220,
                              opacity: (1 - value) * 0.35,
                              color: p.gold,
                            ),
                          );
                        },
                      ),
                    ),
                  // Counter content.
                  SafeArea(
                    child: Column(
                      children: [
                        const SizedBox(height: 8),
                        Padding(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 28),
                          child: Text(
                            d.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: warmWhite,
                              height: 1.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'من ${d.target}',
                          style: TextStyle(color: p.muted, fontSize: 16),
                        ),
                        const Spacer(),
                        // The beads ring + huge gold number.
                        AnimatedBuilder(
                          animation: _popController,
                          builder: (context, child) {
                            final scale =
                                1.0 + _popController.value * 0.07;
                            return Transform.scale(scale: scale, child: child);
                          },
                          child: SizedBox(
                            width: 300,
                            height: 300,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                AnimatedBuilder(
                                  animation: _progressController,
                                  builder: (context, _) => CustomPaint(
                                    size: const Size(300, 300),
                                    painter: BeadsRingPainter(
                                      progress: _progressController.value,
                                      palette: p,
                                      count: d.count,
                                    ),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedBuilder(
                                      animation: _progressController,
                                      builder: (context, _) => Text(
                                        '${d.count}',
                                        style: TextStyle(
                                          fontFamily: 'Amiri',
                                          fontSize: 92,
                                          fontWeight: FontWeight.bold,
                                          height: 1.0,
                                          color: p.gold,
                                          shadows: [
                                            Shadow(
                                              color: p.gold
                                                  .withValues(alpha: 0.55),
                                              blurRadius: 28,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Text(
                                      done ? 'تم بحمد الله' : 'اضغط في أي مكان',
                                      style: TextStyle(
                                        color: p.muted,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 18),
                          child: Text(
                            'إجمالي اليوم: ${store.dailyTotal}',
                            style: TextStyle(color: p.muted, fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RipplePainter extends CustomPainter {
  _RipplePainter({
    required this.center,
    required this.radius,
    required this.opacity,
    required this.color,
  });

  final Offset center;
  final double radius;
  final double opacity;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(
      center,
      radius * 0.85,
      Paint()..color = color.withValues(alpha: opacity * 0.45),
    );
  }

  @override
  bool shouldRepaint(covariant _RipplePainter old) =>
      old.radius != radius || old.opacity != opacity;
}
