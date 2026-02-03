import Foundation
import AudioToolbox

// EN: Generates audio samples for different signal types.
// ZH: 生成不同信号类型的音频采样。
final class AudioSignalGenerator {
    private let sampleRate: Double
    private let channels: Int
    private let settings: AudioSettings

    private var phase: Double = 0
    private var rngState: UInt32 = 0x12345678
    private var brownState: Float = 0
    private var pink = PinkFilter()

    private var fluctuateIsOn: Bool = true
    private var fluctuateIndex: Int = 0
    private let onSamples: Int
    private let offSamples: Int
    private let fadeSamples: Int

    // EN: Precompute timing parameters based on settings.
    // ZH: 根据设置预计算时间相关参数。
    init(sampleRate: Double, channels: Int, settings: AudioSettings) {
        self.sampleRate = max(1, sampleRate)
        self.channels = max(1, channels)
        self.settings = settings

        let on = max(1, Int(settings.onSeconds * self.sampleRate))
        let off = max(1, Int(settings.offSeconds * self.sampleRate))
        let fade = max(0, Int(settings.fadeSeconds * self.sampleRate))
        self.onSamples = on
        self.offSamples = off
        self.fadeSamples = min(fade, on / 2)
    }

    // EN: Fill buffer list with generated samples.
    // ZH: 用生成的采样填充缓冲区列表。
    func render(bufferList: UnsafeMutableAudioBufferListPointer, frameCount: Int) {
        guard frameCount > 0 else { return }
        for frame in 0..<frameCount {
            let sample = nextSample()
            for buffer in bufferList {
                guard let mData = buffer.mData else { continue }
                let ptr = mData.assumingMemoryBound(to: Float.self)
                ptr[frame] = sample
            }
        }
    }

    // EN: Produce the next sample based on signal type.
    // ZH: 根据信号类型生成下一个采样。
    private func nextSample() -> Float {
        let amplitude = max(0, min(1, Float(settings.amplitudePct / 100.0)))
        let base: Float

        switch settings.streamType {
        case .openOnly, .zero:
            base = 0
        case .sine:
            base = nextSineSample()
        case .white:
            base = nextWhiteSample()
        case .brown:
            base = nextBrownSample()
        case .pink:
            base = nextPinkSample()
        case .fluctuate:
            base = nextSineSample()
        }

        var gain: Float = amplitude
        if settings.streamType == .fluctuate {
            gain *= fluctuateGain()
        }
        let output = base * gain
        return max(-1, min(1, output))
    }

    // EN: Sine wave generator.
    // ZH: 正弦波生成器。
    private func nextSineSample() -> Float {
        let freq = max(0, settings.freqHz)
        if freq == 0 { return 0 }
        let value = sin(phase)
        phase += (2.0 * Double.pi * freq) / sampleRate
        if phase > 2.0 * Double.pi { phase -= 2.0 * Double.pi }
        return Float(value)
    }

    // EN: White noise using a simple LCG.
    // ZH: 使用简单 LCG 的白噪声。
    private func nextWhiteSample() -> Float {
        rngState = 1664525 &* rngState &+ 1013904223
        let normalized = Float(rngState) / Float(UInt32.max)
        return normalized * 2.0 - 1.0
    }

    // EN: Brown noise (integrated white noise).
    // ZH: 棕噪声（对白噪声积分）。
    private func nextBrownSample() -> Float {
        let white = nextWhiteSample()
        brownState = (brownState + (white * 0.02)) / 1.02
        return brownState * 3.5
    }

    // EN: Pink noise via IIR filter.
    // ZH: 通过 IIR 滤波生成粉噪声。
    private func nextPinkSample() -> Float {
        let white = nextWhiteSample()
        return pink.process(white)
    }

    // EN: Gain envelope for Fluctuate mode.
    // ZH: 间歇模式的增益包络。
    private func fluctuateGain() -> Float {
        let phaseLength = fluctuateIsOn ? onSamples : offSamples
        let index = fluctuateIndex

        var gain: Float = fluctuateIsOn ? 1.0 : 0.0
        if fluctuateIsOn && fadeSamples > 0 {
            if index < fadeSamples {
                gain = Float(index) / Float(fadeSamples)
            } else if index >= onSamples - fadeSamples {
                gain = Float(onSamples - index) / Float(fadeSamples)
            }
        }

        fluctuateIndex += 1
        if fluctuateIndex >= phaseLength {
            fluctuateIndex = 0
            fluctuateIsOn.toggle()
        }
        return gain
    }
}

private struct PinkFilter {
    private var b0: Float = 0
    private var b1: Float = 0
    private var b2: Float = 0
    private var b3: Float = 0
    private var b4: Float = 0
    private var b5: Float = 0
    private var b6: Float = 0

    mutating func process(_ white: Float) -> Float {
        b0 = 0.99886 * b0 + white * 0.0555179
        b1 = 0.99332 * b1 + white * 0.0750759
        b2 = 0.96900 * b2 + white * 0.1538520
        b3 = 0.86650 * b3 + white * 0.3104856
        b4 = 0.55000 * b4 + white * 0.5329522
        b5 = -0.7616 * b5 - white * 0.0168980
        let pink = b0 + b1 + b2 + b3 + b4 + b5 + b6 + white * 0.5362
        b6 = white * 0.115926
        return pink * 0.11
    }
}
