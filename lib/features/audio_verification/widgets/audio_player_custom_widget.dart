
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../controllers/audio_verification_controller.dart';

class AudioPlayerCustomWidget extends StatefulWidget {
  const AudioPlayerCustomWidget({
    super.key,
    required this.controller,
    required this.responseId,
    required this.audioUrl,
    this.onDurationChanged,
  });

  final AudioVerificationController controller;
  final int responseId;
  final String audioUrl;
  final ValueChanged<int>? onDurationChanged;

  @override
  State<AudioPlayerCustomWidget> createState() =>
      _AudioPlayerCustomWidgetState();
}

class _AudioPlayerCustomWidgetState
    extends State<AudioPlayerCustomWidget>
    with WidgetsBindingObserver {
  static const Color primaryRed = Color(0xFFE8202A);
  static const Color lightRed = Color(0xFFFFF0F0);
  static const Color darkText = Color(0xFF242424);
  static const Color secondaryText = Color(0xFF777777);

  late final AudioPlayer _player;

  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<PlayerState>? _stateSub;

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  bool _loading = true;
  bool _dragging = false;
  bool _muted = false;
  bool _repeat = false;
  bool _endedSent = false;

  double _dragMs = 0;
  double _speed = 1;
  double _volumeBeforeMute = 1;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _player = AudioPlayer();

    _durationSub = _player.durationStream.listen((d) {
      if (d == null || !mounted) return;

      setState(() => _duration = d);
      widget.onDurationChanged?.call(d.inSeconds);
    });

    _positionSub = _player.positionStream.listen((p) {
      if (mounted && !_dragging) {
        setState(() => _position = p);
      }
    });

    _stateSub = _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed &&
          !_endedSent) {
        _endedSent = true;

        unawaited(
          _record(
            'ended',
            _duration.inMilliseconds / 1000,
          ),
        );
      }

      if (mounted) setState(() {});
    });

    _load();
  }

  // ============================================================
  // LOAD AUDIO
  // ============================================================

  Future<void> _load() async {
    try {
      await _player.setUrl(widget.audioUrl);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unable to load audio: $e'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  // ============================================================
  // RECORD PLAYBACK EVENT
  // ============================================================

  Future<void> _record(
      String type,
      double position,
      ) async {
    try {
      await widget.controller.recordPlaybackEvent(
        responseId: widget.responseId,
        audioFileUrl: widget.audioUrl,
        eventType: type,
        positionSeconds: position < 0 ? 0 : position,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not save playback event: $e'),
          ),
        );
      }
    }
  }

  // ============================================================
  // PLAY / PAUSE
  // ============================================================

  Future<void> _togglePlay() async {
    if (_player.playing) {
      await _player.pause();

      await _record(
        'pause',
        _position.inMilliseconds / 1000,
      );
    } else {
      if (_player.processingState == ProcessingState.completed) {
        _endedSent = false;
        await _player.seek(Duration.zero);
      }

      await _record(
        'play',
        _position.inMilliseconds / 1000,
      );

      unawaited(_player.play());
    }
  }

  // ============================================================
  // SEEK
  // ============================================================

  Future<void> _seek(Duration target) async {
    final bounded = target < Duration.zero
        ? Duration.zero
        : (target > _duration ? _duration : target);

    await _player.seek(bounded);

    await _record(
      'seek',
      bounded.inMilliseconds / 1000,
    );

    if (bounded < _duration) {
      _endedSent = false;
    }

    if (mounted) {
      setState(() => _position = bounded);
    }
  }

  // ============================================================
  // MUTE
  // ============================================================

  Future<void> _mute() async {
    if (_muted) {
      await _player.setVolume(_volumeBeforeMute);
    } else {
      _volumeBeforeMute = await _player.volume;
      await _player.setVolume(0);
    }

    if (mounted) {
      setState(() => _muted = !_muted);
    }
  }

  // ============================================================
  // REPEAT
  // ============================================================

  Future<void> _repeatToggle() async {
    _repeat = !_repeat;

    await _player.setLoopMode(
      _repeat ? LoopMode.one : LoopMode.off,
    );

    if (mounted) {
      setState(() {});
    }
  }

  // ============================================================
  // TIME FORMAT
  // ============================================================

  String _time(Duration d) {
    final h = d.inHours;

    final m = d.inMinutes
        .remainder(60)
        .toString()
        .padLeft(2, '0');

    final s = d.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');

    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  // ============================================================
  // APP LIFECYCLE
  // ============================================================

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if ((state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) &&
        _player.playing) {
      unawaited(
        _player.pause().then(
              (_) => _record(
            'pause',
            _position.inMilliseconds / 1000,
          ),
        ),
      );
    }
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _durationSub?.cancel();
    _positionSub?.cancel();
    _stateSub?.cancel();

    _player.dispose();

    super.dispose();
  }

  // ============================================================
  // MAIN UI
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final maxMs = _duration.inMilliseconds > 0
        ? _duration.inMilliseconds.toDouble()
        : 1.0;

    final raw = _dragging
        ? _dragMs
        : _position.inMilliseconds.toDouble();

    final progress = raw.clamp(0.0, maxMs);

    final isCompleted =
        _player.processingState == ProcessingState.completed;

    return Card(
      color: Colors.white,
      elevation: 5,
      shadowColor: Colors.black.withOpacity(0.09),
      surfaceTintColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: Colors.grey.shade100,
        ),
      ),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(11, 12, 11, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ------------------------------------------------
            // PLAYER HEADER
            // ------------------------------------------------

            Row(
              children: [
                Container(
                  height: 34,
                  width: 34,
                  decoration: BoxDecoration(
                    color: lightRed,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.graphic_eq_rounded,
                    color: primaryRed,
                    size: 20,
                  ),
                ),

                const SizedBox(width: 8),

                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Audio Player',
                        style: TextStyle(
                          color: darkText,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Listen to recording',
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),

                if (_loading)
                  const SizedBox(
                    height: 19,
                    width: 19,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primaryRed,
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? lightRed
                          : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isCompleted
                              ? Icons.check_circle_outline_rounded
                              : Icons.circle,
                          size: 9,
                          color: primaryRed,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isCompleted ? 'Completed' : 'Ready',
                          style: const TextStyle(
                            color: primaryRed,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 11),

            // ------------------------------------------------
            // LOADING INDICATOR
            // ------------------------------------------------

            if (_loading) ...[
              const LinearProgressIndicator(
                minHeight: 3,
                backgroundColor: lightRed,
                valueColor: AlwaysStoppedAnimation<Color>(
                  primaryRed,
                ),
              ),
              const SizedBox(height: 9),
            ],

            // ------------------------------------------------
            // AUDIO TIMELINE
            // ------------------------------------------------

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _time(_position),
                  style: const TextStyle(
                    color: primaryRed,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  _time(_duration),
                  style: const TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: primaryRed,
                inactiveTrackColor: lightRed,
                thumbColor: primaryRed,
                overlayColor: primaryRed.withOpacity(0.12),
                trackHeight: 3,
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 6,
                ),
                overlayShape: const RoundSliderOverlayShape(
                  overlayRadius: 12,
                ),
              ),
              child: Slider(
                min: 0,
                max: maxMs,
                value: progress,
                onChangeStart: _loading
                    ? null
                    : (v) {
                  setState(() {
                    _dragging = true;
                    _dragMs = v;
                  });
                },
                onChanged: _loading
                    ? null
                    : (v) {
                  setState(() => _dragMs = v);
                },
                onChangeEnd: _loading
                    ? null
                    : (v) {
                  setState(() => _dragging = false);

                  unawaited(
                    _seek(
                      Duration(
                        milliseconds: v.round(),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 2),

            // ------------------------------------------------
            // MAIN PLAYBACK CONTROLS
            // ------------------------------------------------

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Back 5 seconds
                _secondaryControl(
                  tooltip: 'Back 5 seconds',
                  icon: Icons.replay_5_rounded,
                  onPressed: _loading
                      ? null
                      : () => _seek(
                    _position -
                        const Duration(seconds: 5),
                  ),
                ),

                const SizedBox(width: 17),

                // Play / Pause
                Material(
                  color: primaryRed,
                  shape: const CircleBorder(),
                  elevation: 4,
                  shadowColor: primaryRed.withOpacity(0.25),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _loading ? null : _togglePlay,
                    child: SizedBox(
                      height: 54,
                      width: 54,
                      child: Icon(
                        _player.playing
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 17),

                // Forward 5 seconds
                _secondaryControl(
                  tooltip: 'Forward 5 seconds',
                  icon: Icons.forward_5_rounded,
                  onPressed: _loading
                      ? null
                      : () => _seek(
                    _position +
                        const Duration(seconds: 5),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 11),

            // ------------------------------------------------
            // BOTTOM CONTROLS
            // ------------------------------------------------

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 3,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFAFA),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.grey.shade100,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Mute
                  _bottomControl(
                    tooltip: _muted ? 'Unmute' : 'Mute',
                    icon: _muted
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                    label: _muted ? 'Muted' : 'Volume',
                    onPressed: _mute,
                  ),

                  Container(
                    height: 25,
                    width: 1,
                    color: Colors.grey.shade200,
                  ),

                  // Playback speed
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.speed_rounded,
                        color: primaryRed,
                        size: 19,
                      ),
                      const SizedBox(height: 2),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<double>(
                          value: _speed,
                          isDense: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: primaryRed,
                            size: 16,
                          ),
                          style: const TextStyle(
                            color: darkText,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                          items: const [
                            0.5,
                            0.75,
                            1.0,
                            1.25,
                            1.5,
                            2.0,
                          ].map((v) {
                            return DropdownMenuItem(
                              value: v,
                              child: Text('${v}x'),
                            );
                          }).toList(),
                          onChanged: _loading
                              ? null
                              : (v) async {
                            if (v == null) return;

                            _speed = v;

                            await _player.setSpeed(v);

                            if (mounted) {
                              setState(() {});
                            }
                          },
                        ),
                      ),
                    ],
                  ),

                  Container(
                    height: 25,
                    width: 1,
                    color: Colors.grey.shade200,
                  ),

                  // Repeat
                  _bottomControl(
                    tooltip: 'Repeat',
                    icon: Icons.repeat_rounded,
                    label: 'Repeat',
                    isActive: _repeat,
                    onPressed: _repeatToggle,
                  ),
                ],
              ),
            ),

            // ------------------------------------------------
            // COMPLETED STATUS
            // ------------------------------------------------

            if (isCompleted) ...[
              const SizedBox(height: 9),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: lightRed,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      color: primaryRed,
                      size: 17,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'Audio completed',
                      style: TextStyle(
                        color: primaryRed,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SECONDARY PLAYBACK BUTTON
  // ============================================================

  Widget _secondaryControl({
    required String tooltip,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return Container(
      height: 40,
      width: 40,
      decoration: BoxDecoration(
        color: lightRed,
        borderRadius: BorderRadius.circular(13),
      ),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(
          icon,
          color: primaryRed,
          size: 23,
        ),
      ),
    );
  }

  // ============================================================
  // BOTTOM CONTROL BUTTON
  // ============================================================

  Widget _bottomControl({
    required String tooltip,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool isActive = false,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Tooltip(
              message: tooltip,
              child: Icon(
                icon,
                size: 20,
                color: primaryRed,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: primaryRed,
                fontSize: 9,
                fontWeight: isActive
                    ? FontWeight.w800
                    : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}