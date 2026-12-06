enum dsp.SampleWindow
=====================

.. code-block:: dart

   enum SampleWindow

The window [SampleBuffer.applyWindow] multiplies a buffer by.

Values match `YSE::DSP::SAMPLE_WINDOW` (see
`dsp/sampling/sampleBuffer.hpp`).

Values
------

.. _sample_window.triangle:

``triangle``

.. _sample_window.hamming:

``hamming``

.. _sample_window.hanning:

``hanning``

.. _sample_window.blackman:

``blackman``

.. _sample_window.welch:

``welch``

.. _sample_window.kaiser:

``kaiser``

   Shaped by the `beta` of [SampleBuffer.applyWindow].

Constructors
------------

.. code-block:: dart

   SampleWindow(this.native)

Static methods
--------------

.. code-block:: dart

   static SampleWindow fromNative(raw.YseDspSampleWindow native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspSampleWindow native

The raw FFI enum value used by the C ABI.

