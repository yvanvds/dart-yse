dsp.WaveformView
================

.. code-block:: dart

   class WaveformView extends DspProcessor

The state behind a waveform display, Max's `waveform~`: the part of a
buffer shown, a selection made with the mouse, a grid and a play line,
and drawing into the buffer. The host draws; this keeps the state and
says, after every call that may change what is shown, what changed
([WaveformEvent]). Times are milliseconds at the buffer's own rate.

[setShape] gives the buffer's length and rate; a [SampleWriter] passed
to [mouse] gives them too, and is what [WaveformMode.draw] writes and a
[WaveformSnap.zero] snap reads. Nothing allocates.

Mirrors the engine's `YSE::DSP::waveformView`.

Constructors
------------

.. code-block:: dart

   WaveformView()

A view of an empty buffer: the whole of it shown, no selection,
[WaveformMode.select].

Properties
----------

.. code-block:: dart

   double get line

The play line in ms; -1 when hidden.

.. code-block:: dart

   int get frames

The buffer's length in frames.

.. code-block:: dart

   double get sampleRate

The buffer's sample rate.

.. code-block:: dart

   double get bufferLength

The buffer's length in ms.

.. code-block:: dart

   double get displayStart

The start of the part shown, in ms.

.. code-block:: dart

   double get displayLength

The length of the part shown, in ms.

.. code-block:: dart

   bool get wholeBuffer

Whether the whole buffer is shown.

.. code-block:: dart

   double get selectionStart

The start of the selection, in ms.

.. code-block:: dart

   double get selectionEnd

The end of the selection, in ms.

.. code-block:: dart

   WaveformUnit get lineUnit

.. code-block:: dart

   set lineUnit(WaveformUnit value)

What [setLine] counts in; [WaveformUnit.ms] by default.

.. code-block:: dart

   WaveformMode get mode

.. code-block:: dart

   set mode(WaveformMode value)

What a mouse gesture does; [WaveformMode.select] by default.

.. code-block:: dart

   WaveformOutput get output

.. code-block:: dart

   set output(WaveformOutput value)

When a gesture reports the selection; [WaveformOutput.continuous] by
default.

.. code-block:: dart

   bool get quiet

.. code-block:: dart

   set quiet(bool value)

Whether a change made by a call (not the mouse) is left unreported; off by
default.

.. code-block:: dart

   WaveformSnap get snap

.. code-block:: dart

   set snap(WaveformSnap value)

What a selection time snaps to; [WaveformSnap.none] by default.

.. code-block:: dart

   double get grid

.. code-block:: dart

   set grid(double value)

The grid step, counted in [unit]; NaN is ignored. 1000 by default.

.. code-block:: dart

   double get gridSpacing

The grid in ms; 0 when there is none.

.. code-block:: dart

   int get ticks

.. code-block:: dart

   set ticks(int value)

How many ticks divide a grid step; 0 for none.

.. code-block:: dart

   double get offset

.. code-block:: dart

   set offset(double value)

Where the grid starts, in ms.

.. code-block:: dart

   WaveformUnit get unit

.. code-block:: dart

   set unit(WaveformUnit value)

What the grid is counted in; [WaveformUnit.ms] by default.

.. code-block:: dart

   double get tempo

The tempo of [WaveformUnit.bpm]; 120 by default.

.. code-block:: dart

   int get beats

The beats in a bar of [WaveformUnit.bpm]; 4 by default.

.. code-block:: dart

   double get verticalZoom

.. code-block:: dart

   set verticalZoom(double value)

The vertical magnification; 1 by default.

.. code-block:: dart

   double get verticalOffset

.. code-block:: dart

   set verticalOffset(double value)

Where the zero line sits, from -1 (bottom) to 1 (top); 0 by default.

.. code-block:: dart

   bool get clipDraw

.. code-block:: dart

   set clipDraw(bool value)

Whether [WaveformMode.draw] limits what it writes to -1 .. 1; off by
default.

.. code-block:: dart

   bool get zoomDown

.. code-block:: dart

   set zoomDown(bool value)

Whether a vertical drag in [WaveformMode.move] zooms in when it goes down
rather than up; off by default.

.. code-block:: dart

   int get channel

.. code-block:: dart

   set channel(int value)

The channel shown and drawn, from 0; 0 by default.

Methods
-------

.. code-block:: dart

   WaveformEvent setDisplayStart(double ms)

Shows the buffer from [ms] on.

.. code-block:: dart

   WaveformEvent setDisplayLength(double ms)

Shows [ms] of the buffer; 0 or less shows the whole buffer.

.. code-block:: dart

   WaveformEvent setSelectionStart(double ms)

Moves the start of the selection to [ms].

.. code-block:: dart

   WaveformEvent setSelectionEnd(double ms)

Moves the end of the selection to [ms].

.. code-block:: dart

   WaveformEvent link({double? start, double? length, double? selectionStart, double? selectionEnd})

Sets the display and the selection together, as a linked view reports
them; one left out stays as it is.

.. code-block:: dart

   WaveformEvent reset()

Shows the whole buffer from 0, with an empty selection at 0.

.. code-block:: dart

   WaveformEvent undo()

Swaps the selection with the one before its last change.

.. code-block:: dart

   WaveformEvent fitTempo()

Sets the tempo that makes the selection one bar; the [unit] becomes
[WaveformUnit.bpm].

.. code-block:: dart

   WaveformEvent mouse(double x, double y, WaveformMouse state, {SampleWriter? writer})

One mouse event at [x] across the display (0 .. 1) and [y] up it
(-1 .. 1), doing what [mode] says. [writer], a writer of the buffer
shown, gives its shape, is what [WaveformMode.draw] writes and what a
[WaveformSnap.zero] snap reads.

.. code-block:: dart

   void setLine(double position)

Shows the play line at [position], counted in [lineUnit]; negative or
NaN hides it.

.. code-block:: dart

   double snapped(double ms, {SampleWriter? writer})

[ms] snapped as [snap] says and held within the buffer; a
[WaveformSnap.zero] snap reads [writer].

.. code-block:: dart

   void setShape(int frames, double sampleRate)

The buffer's length in [frames] and its [sampleRate] (0 or less: the
engine's).

.. code-block:: dart

   void setTempo(double bpm, int beatsPerBar)

Sets the tempo in [bpm] (0 or less, or NaN, keeps it) and the
[beatsPerBar] (0 keeps them).

.. code-block:: dart

   double amplitude(double y)

The amplitude at `y`.

