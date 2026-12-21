namespace audio_mp3_core;

import std;

inline fn bitrate_kbps(idx: i64) -> i64 {
    if idx == 1 { return 32; }
    if idx == 5 { return 64; }
    if idx == 9 { return 128; }
    if idx == 11 { return 192; }
    if idx == 14 { return 320; }
    return 0;
}

inline fn sample_rate_hz(idx: i64) -> i64 {
    if idx == 0 { return 44100; }
    if idx == 1 { return 48000; }
    if idx == 2 { return 32000; }
    return 0;
}

inline fn make_mp3_frame(br_idx: i64, sr_idx: i64, pad_bit: i64, trunc: bool) -> u8[>..] {
    let br = bitrate_kbps(br_idx);
    let sr = sample_rate_hz(sr_idx);
    let flen = if br > 0 && sr > 0 { (144 * br * 1000) / sr + pad_bit } else { 16 };
    var out: u8[>..] = [];
    out.push(255);
    out.push(251);
    out.push(((br_idx * 16) + (sr_idx * 4) + (pad_bit * 2)) as u8);
    out.push(0);
    let body = if trunc && flen > 20 { flen - 20 } else { flen - 4 };
    for _ in 0..body { out.push(0); }
    return out;
}
