dsp.StreamingInverseFft
=======================

.. code-block:: dart

   class StreamingInverseFft extends StreamingTransform

An inverse Fourier transform of a stream of bins, frame by frame: every
[interval] samples, a frame of [size] input samples is read as a
spectrum, bin `k` at sample `k`, and put out as a stream of samples over
the next [size] samples. MSP's `ifft~`; see [StreamingTransform] for the
framing, timing and scaling.

Sample `n` of the output is `x(n) = sum over k of X(k) * e^(2 pi i k n /
size)`, not divided by the size. Fed the bins of a [StreamingFft] with
the same size and interval (and an offset [size] later, which is the
same offset when the interval equals the size), it gives back the input
[size] times larger, 2 * [size] samples later.

Mirrors the engine's `YSE::DSP::streamingInverseFft`.

Constructors
------------

.. code-block:: dart

   StreamingInverseFft({int size = 512, int interval = 0, int offset = 0})

Frames of [size] bins ([StreamingTransform.fitSize]) every [interval]
samples ([StreamingTransform.fitInterval]; 0: the size), the first
[offset] samples into the stream.

