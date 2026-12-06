enum dsp.PhasorWhatMode
=======================

.. code-block:: dart

   enum PhasorWhatMode

How a [PhasorWhat] matches a ramp against its phase values
([PhasorWhat.setTriggerMode]).

Values match `YSE::DSP::phasorWhat::TRIGGER_MODE`.

Values
------

.. _phasor_what_mode.ascending:

``ascending``

   The previous sample at or below the value, the current one above it.

.. _phasor_what_mode.descending:

``descending``

   The previous sample at or above the value, the current one below it.

.. _phasor_what_mode.both:

``both``

   Either way, so a rising and a falling ramp trigger alike.

.. _phasor_what_mode.equals:

``equals``

   Every sample exactly equal to the value: for stepped inputs rather
   than ramps.

Constructors
------------

.. code-block:: dart

   PhasorWhatMode(this.native)

Static methods
--------------

.. code-block:: dart

   static PhasorWhatMode fromNative(raw.YseDspPhasorWhatMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspPhasorWhatMode native

The raw FFI enum value used by the C ABI.

