dsp.FilterBank
==============

.. code-block:: dart

   class FilterBank extends DspProcessor

A bank of bandpass filters in parallel: one input feeds every filter,
and each has its own center frequency, Q, gain and output. For
vocoders, spectral shaping and resonator banks.

A new bank's filters are spaced in octaves from 100 Hz (100, 200,
400 Hz, ...). A filter index past the bank is ignored by the setters and
reads the last filter in the getters.

Mirrors the engine's `YSE::DSP::filterBank`.

Constructors
------------

.. code-block:: dart

   factory FilterBank({int filters = 4})

A bank of [filters] filters (clamped to 1 .. 128).

Properties
----------

.. code-block:: dart

   int get size

The number of filters, fixed at construction.

Methods
-------

.. code-block:: dart

   Float32List coefficients(int index)

The five coefficients (a0 a1 a2 b1 b2) of filter [index] at the live
sample rate.

.. code-block:: dart

   int process(DspBlock input, List<DspBlock?> outputs, {int? length})

Runs [length] samples of [input] (by default all of it) through every
filter. `outputs[i]` receives filter `i`; a null entry, and entries
past the bank's [size], are skipped, and fewer entries than filters
run the rest without reading them. Every block must hold at least
[length] samples. Returns the number of samples written.

.. code-block:: dart

   void dispose()

.. code-block:: dart

   double frequency(int index)

The center frequency in Hz of filter [index]. An index past the bank is
ignored when setting and reads the last filter.

.. code-block:: dart

   void setFrequency(int index, double hz)

Sets what [frequency] reads for `index` to `hz`.

.. code-block:: dart

   double q(int index)

The Q of filter [index]: its center frequency over its -3 dB bandwidth.

.. code-block:: dart

   void setQ(int index, double value)

Sets what [q] reads for `index` to `value`.

.. code-block:: dart

   double gain(int index)

The gain of filter [index] at its center frequency.

.. code-block:: dart

   void setGain(int index, double value)

Sets what [gain] reads for `index` to `value`.

.. code-block:: dart

   void setFrequencyAll(double hz)

Sets the center frequency of every filter to [hz].

.. code-block:: dart

   void setQAll(double value)

Sets the Q of every filter to [value].

.. code-block:: dart

   void setGainAll(double value)

Sets the gain of every filter to [value].

.. code-block:: dart

   void setFrequencyRatio(double first, double ratio)

Filter i at first * ratio^i Hz. A ratio not above 0 is ignored.

.. code-block:: dart

   void setHarmonic(double first)

Filter i at first * (i + 1) Hz: a harmonic series.

.. code-block:: dart

   void clear()

Clears the state (the memory of past samples) to silence; the settings
stay.

