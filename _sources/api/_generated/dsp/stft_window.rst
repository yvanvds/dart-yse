enum dsp.StftWindow
===================

.. code-block:: dart

   enum StftWindow

The window a short-time Fourier transform ([Stft], [StftAnalysis],
[StftSynthesis]) weights its frames with.

Values match `YSE::DSP::stftWindow::TYPE`.

Values
------

.. _stft_window.square:

``square``

   1 everywhere: no window.

.. _stft_window.triangle:

``triangle``

.. _stft_window.hanning:

``hanning``

   The default.

.. _stft_window.hamming:

``hamming``

.. _stft_window.blackman:

``blackman``

Constructors
------------

.. code-block:: dart

   StftWindow(this.native)

Static methods
--------------

.. code-block:: dart

   static StftWindow fromNative(raw.YseDspStftWindow native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspStftWindow native

The raw FFI enum value used by the C ABI.

