dsp.StreamingFft
================

.. code-block:: dart

   class StreamingFft extends StreamingTransform

A Fourier transform of a stream, frame by frame: every [interval]
samples, a frame of [size] input samples is transformed and put out as a
stream of bins, one per sample, over the next [size] samples. MSP's
`fft~`; see [StreamingTransform] for the framing, timing and scaling.

Bin `k` of a frame `x` is `X(k) = sum over n of x(n) * e^(-2 pi i k n /
size)`, for `k` from 0 to [size] - 1: the whole spectrum, the bins above
[size] / 2 the mirror (complex conjugate) of those below for a real
input. An impulse at the first sample of a frame gives 1 in every bin;
a cosine of `c` cycles per frame gives [size] / 2 in bins `c` and
[size] - `c`.

Mirrors the engine's `YSE::DSP::streamingFft`.

Constructors
------------

.. code-block:: dart

   StreamingFft({int size = 512, int interval = 0, int offset = 0})

Frames of [size] samples ([StreamingTransform.fitSize]) every
[interval] samples ([StreamingTransform.fitInterval]; 0: the size),
the first [offset] samples into the stream.

