enum dsp.PitchQuality
=====================

.. code-block:: dart

   enum PitchQuality

The algorithm of a [PitchShifter], a [Retune], or the pitch shifter of a
[FileStreamPlayer] or a [FilePlaylist].

Values match `YSE::DSP::pitchShifter::QUALITY`.

Values
------

.. _pitch_quality.basic:

``basic``

   Granular, 1024-sample grains: the least latency (the default).

.. _pitch_quality.good:

``good``

   Granular, 2048-sample grains.

.. _pitch_quality.better:

``better``

   Phase vocoder, 2048-sample frames at an overlap of 4.

.. _pitch_quality.best:

``best``

   Phase vocoder, 4096-sample frames at an overlap of 8.

Constructors
------------

.. code-block:: dart

   PitchQuality(this.native)

Static methods
--------------

.. code-block:: dart

   static PitchQuality fromNative(raw.YseDspPitchQuality native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspPitchQuality native

The raw FFI enum value used by the C ABI.

