enum dsp.FrequencyMode
======================

.. code-block:: dart

   enum FrequencyMode

How a filter processor ([OnePole], [StateVariableFilter]) reads its
frequency.

Values match `YSE::DSP::onePole::FREQUENCY_MODE`.

Values
------

.. _frequency_mode.hz:

``hz``

   A frequency in Hz.

.. _frequency_mode.linear:

``linear``

   0 .. 1 spanning 0 .. a quarter of the sample rate.

.. _frequency_mode.radians:

``radians``

   0 .. 1 read as the filter's frequency coefficient.

Constructors
------------

.. code-block:: dart

   FrequencyMode(this.native)

Static methods
--------------

.. code-block:: dart

   static FrequencyMode fromNative(raw.YseDspFrequencyMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspFrequencyMode native

The raw FFI enum value used by the C ABI.

