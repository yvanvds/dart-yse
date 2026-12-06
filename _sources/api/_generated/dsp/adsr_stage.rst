enum dsp.AdsrStage
==================

.. code-block:: dart

   enum AdsrStage

The segment an [Adsr] envelope is in ([Adsr.stage]).

Values match `YSE::DSP::adsr::STAGE`.

Values
------

.. _adsr_stage.idle:

``idle``

   At rest, output 0.

.. _adsr_stage.attack:

``attack``

.. _adsr_stage.decay:

``decay``

.. _adsr_stage.sustain:

``sustain``

.. _adsr_stage.release:

``release``

.. _adsr_stage.retrigger:

``retrigger``

   The ramp down to 0 before a restart.

Constructors
------------

.. code-block:: dart

   AdsrStage(this.native)

Static methods
--------------

.. code-block:: dart

   static AdsrStage fromNative(raw.YseDspAdsrStage native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspAdsrStage native

The raw FFI enum value used by the C ABI.

