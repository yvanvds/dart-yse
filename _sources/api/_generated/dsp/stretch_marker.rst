dsp.StretchMarker
=================

.. code-block:: dart

   class StretchMarker

One point of a [TimeStretch]'s time map: source frame [source] lands on
result frame [destination], and the pitch is [pitch] times the original
up to the next marker (0: the stretch's own [TimeStretch.pitch]).
Frames at the buffer's own rate.

Constructors
------------

.. code-block:: dart

   StretchMarker(this.source, this.destination, {this.pitch = 0})

A marker.

Properties
----------

.. code-block:: dart

   final double source

The source frame.

.. code-block:: dart

   final double destination

The result frame [source] lands on.

.. code-block:: dart

   final double pitch

The pitch factor up to the next marker; 0 for the stretch's own.

.. code-block:: dart

   int get hashCode

Methods
-------

.. code-block:: dart

   bool ==(Object other)

.. code-block:: dart

   String toString()

