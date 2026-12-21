namespace audio_mp3;

import std;
import .internal.audio_mp3_core;

struct Mp3Frame {
    ok:           bool = false,
    rc:           i64  = 0,
    bitrate_kbps: i64  = 0,
    sample_rate:  i64  = 0,
    frame_bytes:  i64  = 0,
    samples:      i64  = 0,
}

inline fn mp3_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_mp3_syncword"; }
    if rc == 2 { return "invalid_bitrate_or_samplerate"; }
    if rc == 3 { return "incomplete_mp3_frame"; }
    return "unknown_error";
}

inline fn make_mp3_fixture(br_idx: i64, sr_idx: i64, pad_bit: i64, trunc: bool) -> u8[>..] {
    return audio_mp3_core::make_mp3_frame(br_idx, sr_idx, pad_bit, trunc);
}

inline fn decode_mp3(data: const u8[:]) -> Mp3Frame {
    if data.len < 4 || data[0] != 255 || data[1] != 251 {
        return Mp3Frame { ok: false, rc: 1, .. };
    }
    let b2 = data[2] as i64;
    let br_idx = b2 / 16;
    let sr_idx = (b2 / 4) % 4;
    let pad_bit = (b2 / 2) % 2;
    let br = audio_mp3_core::bitrate_kbps(br_idx);
    let sr = audio_mp3_core::sample_rate_hz(sr_idx);
    if br == 0 || sr == 0 {
        return Mp3Frame { ok: false, rc: 2, .. };
    }
    let frame_bytes = (144 * br * 1000) / sr + pad_bit;
    if frame_bytes > data.len {
        return Mp3Frame { ok: false, rc: 3, .. };
    }
    return Mp3Frame { ok: true, rc: 0, bitrate_kbps: br, sample_rate: sr, frame_bytes: frame_bytes, samples: 1152 };
}
