dsp.Vectral
===========

.. code-block:: dart

   class Vectral extends DspProcessor

Smooths a stream of frames index by index: each value of a frame
against the value at the same index in the frames before it, for stable
spectral displays and spectral envelope following. MSP's `vectral~`;
mirrors the engine's `YSE::DSP::vectral`.

The input is a stream of frames, one value per sample, with two index
signals that say where each sample belongs (typically a
[StreamingFft]'s bins with its `syncOut`). Each sample, the value at the
input index is smoothed towards the input sample and stored, and the
output is the stored value at the output index. An index is used as its
whole part; one outside the frame stores nothing or reads 0.

The smoothing runs across frames, with the [mode] the last of
[setRampSmooth] (lengths in frames; 1 and 1, the default, pass the
frames through), [setSlide] and [setDeltaClip] picked. Each mode keeps
its own settings, and choosing one keeps the stored values.

Constructors
------------

.. code-block:: dart

   Vectral({int capacity = defaultSize})

A frame of [capacity] values (clamped to 1 .. [maximumSize]), all
used.

Static accessors
----------------

.. code-block:: dart

   static const dynamic defaultSize

The capacity of a default vectral.

.. code-block:: dart

   static const dynamic maximumSize

The largest capacity.

Properties
----------

.. code-block:: dart

   int get capacity

How many values the frame holds at most.

.. code-block:: dart

   int get size

.. code-block:: dart

   set size(int value)

The frame size in use: indexes 0 .. [size] - 1 are used, clamped to 1 ..
[capacity]. A new size clears the frame.

.. code-block:: dart

   VectralMode get mode

The mode in use, which the last of [setRampSmooth], [setSlide] and
[setDeltaClip] picked; [VectralMode.rampSmooth] by default.

.. code-block:: dart

   double get rampUp

The ramp length while a value rises, in frames, as last set.

.. code-block:: dart

   double get rampDown

The ramp length while a value falls, in frames, as last set.

.. code-block:: dart

   double get slideUp

The slide amount while a value rises, as last set.

.. code-block:: dart

   double get slideDown

The slide amount while a value falls, as last set.

.. code-block:: dart

   double get clipLowest

The lowest change per frame, as last set.

.. code-block:: dart

   double get clipHighest

The highest change per frame, as last set.

Methods
-------

.. code-block:: dart

   void setRampSmooth(double up, double down)

Linear smoothing over `up` / `down` frames; picks that mode.

.. code-block:: dart

   void setSlide(double up, double down)

Logarithmic smoothing by `up` / `down`; picks that mode.

.. code-block:: dart

   void setDeltaClip(double lowest, double highest)

The change per frame limited to `lowest` .. `highest`; picks that mode.

.. code-block:: dart

   void clear()

Sets every stored value to 0.

.. code-block:: dart

   double value(int index)

The stored value at `index`; 0 outside the frame.

.. code-block:: dart

   double processSample({required double outputIndex, required double inputIndex, required double input})

Runs one sample with the given [outputIndex], [inputIndex] and [input] and
returns the output. Stores [input] at [inputIndex], then returns the value
at [outputIndex].

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {required DspBlock outputIndex, required DspBlock inputIndex, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [outputIndex] and [inputIndex] per sample (one value
per sample), into [output]. Every block must hold at least [length]
samples, and an output may be an input block (in place). Returns the
number of samples written.

