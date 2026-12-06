enum dsp.ScopeMode
==================

.. code-block:: dart

   enum ScopeMode

What the points of a [ScopeTrace] hold.

Values match `YSE::DSP::scopeCapture::MODE` (see
`dsp/analysis/scopeCapture.hpp`).

Values
------

.. _scope_mode.waveform:

``waveform``

   One signal: each point holds the minimum and the maximum of its
   samples ([ScopeTrace.mins], [ScopeTrace.maxs]).

.. _scope_mode.xy:

``xy``

   Two signals: each point holds the first X sample and the Y sample
   beside it ([ScopeTrace.xs], [ScopeTrace.ys]).

Constructors
------------

.. code-block:: dart

   ScopeMode(this.native)

Static methods
--------------

.. code-block:: dart

   static ScopeMode fromNative(raw.YseDspScopeMode native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspScopeMode native

The raw FFI enum value used by the C ABI.

