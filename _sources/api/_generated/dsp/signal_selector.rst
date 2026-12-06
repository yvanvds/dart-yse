dsp.SignalSelector
==================

.. code-block:: dart

   class SignalSelector extends DspProcessor

Signal routing over a number of [channels], counted from 1: picks one
of several inputs for one output ([select]), or sends one input to one
of several outputs ([route]), the others silent. Max's `selector~` and
`gate~`.

Channel 0 is closed: nothing passes. The [open] channel is set, stepped
with [next], or read per sample from a control signal ([selectSignal],
[routeSignal]): below 1 closes, the whole part of a number from 1 up
opens that channel, at most the last ([channelOf]); in [stepMode] every
change of the whole part opens the next channel instead. A switch is
hard unless a [rampTime] crossfades it.

Use a selector either to select or to route, not both.

Mirrors the engine's `YSE::DSP::signalSelector`.

Constructors
------------

.. code-block:: dart

   SignalSelector({int channels = 1, int open = 0})

A selector of [channels] channels (clamped to 1 .. 128) with channel
[open] open (0 closed, above the count the last), fully open from the
start.

Static methods
--------------

.. code-block:: dart

   static int channelOf(double value, int channels)

The channel a control value opens among [channels]: 0 below 1 and for
NaN, else the whole part, at most [channels].

.. code-block:: dart

   static int nextChannel(int open, int channels)

The channel after [open] among [channels]: 1 when [open] is 0 or
less, or the last channel or beyond.

Properties
----------

.. code-block:: dart

   int get channels

The channels, fixed at construction.

.. code-block:: dart

   int get open

.. code-block:: dart

   set open(int value)

The open channel, counted from 1; 0 when closed. Setting 0 or below
closes, above [channels] opens the last; with a [rampTime] the switch
fades. Reads the channel the outputs are heading for.

.. code-block:: dart

   double get rampTime

.. code-block:: dart

   set rampTime(double value)

The crossfade time of a switch in ms; 0 (the default) switches hard. Below
0 is 0; not finite: ignored.

.. code-block:: dart

   bool get stepMode

.. code-block:: dart

   set stepMode(bool value)

Whether a control signal steps rather than chooses: each change of its
whole part opens the next channel, and 0 or less closes. Off by default.

Methods
-------

.. code-block:: dart

   int select(List<DspBlock?> inputs, DspBlock output, {int? length})

Selects: [length] samples (by default as many as [output] holds) of
the open input into [output]. `inputs[0]` is channel 1; a null entry,
or a channel past the list, is a silent input. Every block must hold
at least [length] samples. Returns the number of samples written.

.. code-block:: dart

   int selectSignal(List<DspBlock?> inputs, DspBlock output, {required DspBlock control, int? length})

As [select], with the channel read per sample from [control].

.. code-block:: dart

   int route(DspBlock input, List<DspBlock?> outputs, {int? length})

Routes: [length] samples of [input] (by default all of it) to the
output of the open channel and silence to the others. `outputs[0]` is
channel 1; a null entry is not written, and an entry past [channels]
gets silence. Every block must hold at least [length] samples.
Returns the number of samples written.

.. code-block:: dart

   int routeSignal(DspBlock input, List<DspBlock?> outputs, {required DspBlock control, int? length})

As [route], with the channel read per sample from [control].

.. code-block:: dart

   void next()

Opens the next channel, wrapping, and channel 1 when closed.

.. code-block:: dart

   double gain(int channel)

The gain channel [channel] (from 1) passes with now: 1 open, 0 closed, in
between during a fade; 0 for a channel the selector lacks.

