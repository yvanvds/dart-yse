dart-yse
========

Dart bindings for the `libYSE <https://github.com/yvanvds/yse-soundengine>`_
sound engine — 3D audio playback, mixing, DSP, MIDI, and generative music.
The bindings are a thin Dart FFI layer over the engine's flat ``extern "C"``
ABI; everything you can do in the C++ API has a Dart equivalent on the
:doc:`api/index`.

New here? Start with :doc:`intro/index`, then :doc:`intro/mental_model`,
then :doc:`intro/hello_sound`. Looking for a specific class? The
:doc:`api/index` is the full reference. Coming from ``package:yse`` 0.4.0
(libYSE 3.3)? Read :doc:`intro/upgrading_0_5`; from 0.3.0 (libYSE 3.2),
:doc:`intro/upgrading_0_4` first; from 0.2.0 (libYSE 3.1),
:doc:`intro/upgrading_0_3` before that; from 0.1.0 (libYSE 2.4),
:doc:`intro/upgrading` before all of them.

.. toctree::
   :maxdepth: 2
   :caption: Get started

   intro/index
   intro/mental_model
   intro/install
   intro/hello_sound
   intro/sessions_and_devices
   intro/upgrading_0_5
   intro/upgrading_0_4
   intro/upgrading_0_3
   intro/upgrading

.. toctree::
   :maxdepth: 2
   :caption: Tutorials

   tutorials/index

.. toctree::
   :maxdepth: 2
   :caption: API reference

   api/index
