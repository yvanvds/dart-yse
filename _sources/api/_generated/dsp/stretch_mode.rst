enum dsp.StretchMode
====================

.. code-block:: dart

   enum StretchMode

The material a [TimeStretch] is tuned for: its frame size relative to
the [StretchQuality] and how it treats transients.

Values match `YSE::DSP::timeStretch::MODE`.

Values
------

.. _stretch_mode.basic:

``basic``

   The quality's frame, no transient handling (the default).

.. _stretch_mode.monophonic:

``monophonic``

   Half frames, for one voice.

.. _stretch_mode.rhythmic:

``rhythmic``

   Half frames, transients kept, sensitive.

.. _stretch_mode.general:

``general``

   The quality's frame, transients kept.

.. _stretch_mode.polyphonic:

``polyphonic``

   Double frames, transients kept.

.. _stretch_mode.pads:

``pads``

   Double frames, no transient handling.

.. _stretch_mode.extreme:

``extreme``

   Four times the frame, for very long stretches.

.. _stretch_mode.efficient:

``efficient``

   Half frames at an overlap of 4.

Constructors
------------

.. code-block:: dart

   StretchMode(this.native)

Static methods
--------------

.. code-block:: dart

   static StretchMode fromNative(raw.YseDspStretchMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspStretchMode native

The raw FFI enum value used by the C ABI.

