dsp.FrameSmooth
===============

.. code-block:: dart

   class FrameSmooth extends DspProcessor

A running average along each frame over the last [smoothness] values of
the same frame: a smoothing in frequency that never blurs one frame into
the next. MSP's `framesmooth~`; mirrors the engine's
`YSE::DSP::frameSmooth`.

Two windows. [processCentred] takes a whole frame and centres the window
on each value, so a feature of the spectrum stays where it is: what an
[Stft] callback, which gets whole frames, wants. [processFrame] takes a
frame as it streams in, in runs of bins, and lets the window trail the
value, so a feature moves up by ([smoothness] - 1) / 2 bins. At the
start of a frame the mean is over the values there are. No per-bin
state, so frames of any size.

Constructors
------------

.. code-block:: dart

   FrameSmooth({int smoothness = 3})

Averages over [smoothness] values (clamped to 1 .. 1024).

Properties
----------

.. code-block:: dart

   int get smoothness

.. code-block:: dart

   set smoothness(int value)

The values averaged, clamped to 1 .. 1024, from the next bin on; 3 by
default.

.. code-block:: dart

   int get frameSize

.. code-block:: dart

   set frameSize(int value)

The block call's frame length in samples, across blocks; 0 (the default)
makes every 128-sample block a frame.

Methods
-------

.. code-block:: dart

   int processCentred(StftFrame frame, DspBlock input, DspBlock output)

A whole frame with the window centred on each value: [StftFrame.count]
values from [input] into [output] (which may be [input]). Keeps
nothing between calls; the frame's first bin is not used. Returns the
count.

.. code-block:: dart

   int processFrame(StftFrame frame, DspBlock input, DspBlock output)

One run of bins with the window trailing each value, as
[FrameDelta.processFrame]. A run continues the frame when it has the
same index and bins as the run before and starts at the bin after its
last.

.. code-block:: dart

   void clear()

Forgets the values before: the next bin starts a new window. The block
call's place in its frame is kept.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

