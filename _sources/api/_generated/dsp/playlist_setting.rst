enum dsp.PlaylistSetting
========================

.. code-block:: dart

   enum PlaylistSetting

A setting a [FilePlaylist] clip may have of its own
([FilePlaylist.setSetting]) rather than follow the playlist's.

Values match `YSE::DSP::filePlaylist::SETTING`.

Values
------

.. _playlist_setting.loop:

``loop``

   Whether the clip loops: 0 or not 0.

.. _playlist_setting.speed:

``speed``

   The playback speed: 1 normal, below 0 backward.

.. _playlist_setting.pitchShift:

``pitchShift``

   The pitch shift as a ratio, above 0.

.. _playlist_setting.pitchShiftCents:

``pitchShiftCents``

   The pitch shift in cents, on top of [pitchShift].

.. _playlist_setting.timeStretch:

``timeStretch``

   Whether the speed changes only the tempo: 0 or not 0.

.. _playlist_setting.quality:

``quality``

   The pitch shifter's algorithm, a [PitchQuality] index (0 to 3).

Constructors
------------

.. code-block:: dart

   PlaylistSetting(this.native)

Static methods
--------------

.. code-block:: dart

   static PlaylistSetting fromNative(raw.YseDspPlaylistSetting native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspPlaylistSetting native

The raw FFI enum value used by the C ABI.

