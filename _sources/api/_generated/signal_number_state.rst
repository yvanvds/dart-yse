SignalNumberState
=================

.. code-block:: dart

   class SignalNumberState

What a signal number box (`~number`) shows.

Read from a patcher with [PHandle.readSignalNumber].

Constructors
------------

.. code-block:: dart

   SignalNumberState({required this.value, required this.monitoring, required this.canOutput, required this.canMonitor})

A reading of the number box.

Properties
----------

.. code-block:: dart

   final double value

The number shown: the monitored sample in monitor mode, the last
number sent in output mode.

.. code-block:: dart

   final bool monitoring

`true` in monitor mode (the box shows a sample of its input signal),
`false` in output mode (it shows the number it sends out).

.. code-block:: dart

   final bool canOutput

Whether output mode is allowed (`allow` 1 or 3).

.. code-block:: dart

   final bool canMonitor

Whether monitor mode is allowed (`allow` 2 or 3).

.. code-block:: dart

   int get hashCode

Methods
-------

.. code-block:: dart

   bool ==(Object other)

.. code-block:: dart

   String toString()

