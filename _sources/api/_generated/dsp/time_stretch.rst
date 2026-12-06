dsp.TimeStretch
===============

.. code-block:: dart

   class TimeStretch extends DspProcessor

Offline time stretching and pitch shifting of whole buffers: longer or
shorter without a change of pitch, or another pitch without a change of
length, by one factor or a time map of [StretchMarker]s. Max's
`stretch~`.

The settings are plain values. [render] and [process] allocate and run
as long as the audio is long: call them on a worker isolate or off any
real-time loop, never in an audio callback. Their `onProgress` callback
is called on the calling isolate, during the call, with the share done
(0 .. 1); it returns false to stop.

Mirrors the engine's `YSE::DSP::timeStretch`.

Constructors
------------

.. code-block:: dart

   TimeStretch()

A stretch of factor 1 and pitch 1, [StretchQuality.better].

Static accessors
----------------

.. code-block:: dart

   static const double minStretch

The shortest [stretch]: 0.0625.

.. code-block:: dart

   static const double maxStretch

The longest [stretch]: 16.

.. code-block:: dart

   static const double minPitch

The lowest [pitch]: 0.25.

.. code-block:: dart

   static const double maxPitch

The highest [pitch]: 4.

Static methods
--------------

.. code-block:: dart

   static String describe(StretchMarkerError error)

[error] in words, for a log line.

Properties
----------

.. code-block:: dart

   List<StretchMarker> get markers

The time map; empty when the one [stretch] factor applies.

.. code-block:: dart

   double get stretch

.. code-block:: dart

   set stretch(double value)

The length factor, held to the min .. max; not finite or not above 0:
ignored. 1 by default.

.. code-block:: dart

   double get pitch

.. code-block:: dart

   set pitch(double value)

The pitch factor, held to the min .. max. 1 by default.

.. code-block:: dart

   StretchQuality get quality

.. code-block:: dart

   set quality(StretchQuality value)

The analysis frame and overlap; [StretchQuality.better] by default.

.. code-block:: dart

   StretchMode get mode

.. code-block:: dart

   set mode(StretchMode value)

The material the stretch is tuned for; [StretchMode.basic] by default.

.. code-block:: dart

   bool get pitchCorrection

.. code-block:: dart

   set pitchCorrection(bool value)

1 pulls the result onto the nearest semitone. 0 by default.

.. code-block:: dart

   double get standardPitch

.. code-block:: dart

   set standardPitch(double value)

The A the correction tunes from, held to 400 .. 500 Hz. 440 by default.

.. code-block:: dart

   double get slurTime

.. code-block:: dart

   set slurTime(double value)

How long the correction takes to reach full strength, in ms. 0 by default.

Methods
-------

.. code-block:: dart

   ({StretchMarkerError error, int index})? setMarkers(List<StretchMarker> markers)

Uses [markers] as the time map instead of the one [stretch] factor,
in source order; an empty list clears it.

Returns null when applied. When a marker breaks a rule the list is
refused, the markers stay as they were, and the result says why and
at which marker. Throws [YseException] when out of memory.

.. code-block:: dart

   int render(DspBlock input, DspBlock output, {required double rate, int? frames, bool Function(double done)? onProgress})

Stretches one channel: [frames] samples of [input] (by default all
of it) at [rate] Hz, the result into [output] up to its length.

Returns the result's full length ([outputFrames]), which may be more
than [output] holds (the rest is dropped), or 0 when there is no input
or [onProgress] stopped it (nothing written then). Throws
[YseException] when the stretch failed.

.. code-block:: dart

   bool process(SampleBuffer source, SampleBuffer target, {bool Function(double done)? onProgress})

Stretches every channel of [source] into [target] in one change (they
may be the same buffer): readers of the target hear the old samples
until the new ones are published, never a mix.

Returns false when [onProgress] stopped it, leaving [target] as it
was. Throws [YseException] for an empty source or another failure.

.. code-block:: dart

   void setCents(double cents)

Sets the [pitch] in cents: a factor of 2 to the power cents / 1200.

.. code-block:: dart

   void clearMarkers()

Clears the time map: the one [stretch] factor applies again.

.. code-block:: dart

   int outputFrames(int frames)

How many frames the result of `frames` source frames has.

.. code-block:: dart

   int frameSize(double rate)

The frame size a buffer at [rate] Hz is analysed with.

.. code-block:: dart

   int overlap()

The overlap a buffer is analysed with.

