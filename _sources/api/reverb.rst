Reverb
======

Positioned reverb zones. The engine blends every reverb whose roll-off
radius overlaps the listener into a single shared reverb processor.

The shared processor sits on **no** channel by default: it is computed but
not heard until a channel takes it with :py:meth:`Channel.attachReverb`.
Call it on :py:attr:`Channel.master` to reverb the whole mix. Only one
channel holds the reverb at a time; attaching it elsewhere moves it, and
disposing the holding channel detaches it again.

.. code-block:: dart

   System.instance.globalReverb
     ..active = true
     ..preset = ReverbPreset.generic;
   Channel.master.attachReverb();

Upstream: :yse-cpp:`YSE::reverb <api/core.html>`.

The named presets are also available as plain values:
:py:meth:`ReverbPresetValues.fromPreset` returns the exact parameter set
``Reverb.preset`` applies, :py:meth:`ReverbPresetValues.lerp` blends two sets
with the engine's own morph core, and :py:meth:`Reverb.applyValues` applies
any set to a zone. ``fromPreset`` and ``lerp`` need the library but no engine
session.

.. include:: _generated/reverb.rst

.. include:: _generated/reverb_preset_values.rst
