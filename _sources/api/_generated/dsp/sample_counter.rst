dsp.SampleCounter
=================

.. code-block:: dart

   class SampleCounter extends DspProcessor

A signal that counts samples: up by 1 at every sample from [minimum],
looping below [limit]. For indexing into buffers and sample-accurate
timers.

Mirrors the engine's `YSE::DSP::sampleCounter`.

Constructors
------------

.. code-block:: dart

   SampleCounter()

A counter, stopped.

Properties
----------

.. code-block:: dart

   int get minimum

.. code-block:: dart

   set minimum(int value)

The value counting starts from and wraps back to. Does not restart.

.. code-block:: dart

   int get limit

.. code-block:: dart

   set limit(int value)

The count limit, never output; 0 means no limit. Does not restart.

.. code-block:: dart

   bool get isCounting

Whether the counter is counting.

.. code-block:: dart

   int get count

The value the next sample will have.

.. code-block:: dart

   int get carries

How many times the counter has wrapped since it started.

Methods
-------

.. code-block:: dart

   void start()

Go to the minimum and count from there.

.. code-block:: dart

   void startAt(int value)

Set the minimum to `value`, go to it and count from there.

.. code-block:: dart

   void stop()

Stop counting and go back to the minimum.

.. code-block:: dart

   int process(DspBlock output, {DspBlock? carry, int? length})

Produces [length] samples (by default as many as [output] holds), into
[output] and [carry]. [carry] is optional: pass it only to read it. Every
block must hold at least [length] samples, and an output may be an input
block (in place). Returns the number of samples written. Counts while
started ([start], [startAt]) and until stopped. [carry] gets how many
times the counter has wrapped, as of each sample.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock enable, DspBlock? carry, int? length})

Produces [length] samples (by default as many as [enable] holds), reading
[enable] per sample (one value per sample), into [output] and [carry].
[carry] is optional: pass it only to read it. Every block must hold at
least [length] samples, and an output may be an input block (in place).
Returns the number of samples written. Counts while [enable] is not 0.
[carry] gets how many times the counter has wrapped, as of each sample.

