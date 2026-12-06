dsp.SampleShape
===============

.. code-block:: dart

   class SampleShape

The shape of the storage one call of a [SampleReader] or [SampleWriter]
saw: channels, frames, rate and version from the same moment.

Properties
----------

.. code-block:: dart

   final int channels

The number of channels; 0 when unbound or empty.

.. code-block:: dart

   final int frames

The length in frames; 0 when unbound or empty.

.. code-block:: dart

   final double sampleRate

The rate in Hz; 0 when unbound.

.. code-block:: dart

   final int version

The buffer's version.

Methods
-------

.. code-block:: dart

   String toString()

