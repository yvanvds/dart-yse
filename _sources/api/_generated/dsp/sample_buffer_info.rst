dsp.SampleBufferInfo
====================

.. code-block:: dart

   class SampleBufferInfo

A [SampleBuffer]'s shape, rate and file details, taken at one moment.

Properties
----------

.. code-block:: dart

   final int channels

The number of channels.

.. code-block:: dart

   final int frames

The length in frames (samples per channel).

.. code-block:: dart

   final double sampleRate

The rate the samples are at, in Hz; never 0.

.. code-block:: dart

   final double lengthMs

The length in milliseconds.

.. code-block:: dart

   final int version

How many times the buffer had changed.

.. code-block:: dart

   final bool hasFile

Whether a file was read into the buffer.

.. code-block:: dart

   final int fileChannels

The channels of that file; 0 without one.

.. code-block:: dart

   final SampleInstrument? instrument

The instrument data the file carries (an AIFF `INST` or a WAV `smpl`
chunk), or null when it has none.

Methods
-------

.. code-block:: dart

   String toString()

