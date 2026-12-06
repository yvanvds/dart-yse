dsp.SampleInstrument
====================

.. code-block:: dart

   class SampleInstrument

The instrument data a sound file carries: an AIFF `INST` or a WAV
`smpl` chunk.

Properties
----------

.. code-block:: dart

   final int baseNote

The MIDI note the sample sounds at.

.. code-block:: dart

   final int detune

The detune in cents.

.. code-block:: dart

   final int keyLow

The lowest MIDI note the sample is for.

.. code-block:: dart

   final int keyHigh

The highest MIDI note the sample is for.

.. code-block:: dart

   final int velocityLow

The lowest velocity the sample is for.

.. code-block:: dart

   final int velocityHigh

The highest velocity the sample is for.

.. code-block:: dart

   final int gain

The gain: decibels in AIFF, 1 for WAV.

.. code-block:: dart

   final SampleLoop? sustainLoop

The sustain loop, or null when the file defines none.

.. code-block:: dart

   final SampleLoop? releaseLoop

The release loop, or null when the file defines none.

