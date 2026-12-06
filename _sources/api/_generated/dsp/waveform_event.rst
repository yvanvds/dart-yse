dsp.WaveformEvent
=================

.. code-block:: dart

   class WaveformEvent

What a [WaveformView] call changed, and so what a display should
report and redraw.

Properties
----------

.. code-block:: dart

   final bool display

Report the display start and length.

.. code-block:: dart

   final bool selection

Report the selection start and end.

.. code-block:: dart

   final bool link

Report all four together, as a linked view does.

.. code-block:: dart

   final bool mouse

Report the mouse ([x], [y] and [state]).

.. code-block:: dart

   final bool edited

Samples were written ([WaveformMode.draw]).

.. code-block:: dart

   final bool tempo

The tempo changed.

.. code-block:: dart

   final double x

The mouse across the display, 0 .. 1.

.. code-block:: dart

   final double y

The amplitude under the mouse.

.. code-block:: dart

   final WaveformMouse state

The mouse state.

Methods
-------

.. code-block:: dart

   String toString()

