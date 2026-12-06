dsp.SampleLoop
==============

.. code-block:: dart

   class SampleLoop

A loop a sound file defines, in frames of that file.

Constructors
------------

.. code-block:: dart

   SampleLoop(this.start, this.end)

A loop from [start] to [end].

Properties
----------

.. code-block:: dart

   final int start

The first frame.

.. code-block:: dart

   final int end

The frame the loop ends at.

Methods
-------

.. code-block:: dart

   String toString()

