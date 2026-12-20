import std;
import audio_mp3 from "..";

fn main() {
    let f = audio_mp3::make_mp3_fixture(9, 1, 0, false);
    let r = audio_mp3::decode_mp3(f[..]);
    assert(r.ok && r.bitrate_kbps == 128 && r.sample_rate == 48000 && r.frame_bytes == 384 && r.samples == 1152);

    let trunc = audio_mp3::make_mp3_fixture(9, 1, 0, true);
    let e = audio_mp3::decode_mp3(trunc[..]);
    assert(!e.ok && e.rc == 3);
    assert(audio_mp3::mp3_diagnostic(e.rc) == "incomplete_mp3_frame");
    assert(audio_mp3::mp3_diagnostic(0) == "ok");
    assert(audio_mp3::mp3_diagnostic(1) == "invalid_mp3_syncword");
    assert(audio_mp3::mp3_diagnostic(2) == "invalid_bitrate_or_samplerate");
    assert(audio_mp3::mp3_diagnostic(3) == "incomplete_mp3_frame");
    assert(audio_mp3::mp3_diagnostic(99) == "unknown_error");
    let cov_r_1 = audio_mp3::decode_mp3("");
    assert(!cov_r_1.ok && cov_r_1.rc == 1);
    let cov_f1 = audio_mp3::make_mp3_fixture(11, 2, 0, false);
    let cov_r1 = audio_mp3::decode_mp3(cov_f1[..]);
    assert(cov_r1.ok && cov_r1.bitrate_kbps == 192 && cov_r1.sample_rate == 32000);
    let cov_f2 = audio_mp3::make_mp3_fixture(14, 0, 0, false);
    let cov_r2 = audio_mp3::decode_mp3(cov_f2[..]);
    assert(cov_r2.ok && cov_r2.bitrate_kbps == 320 && cov_r2.sample_rate == 44100);
    let cov_fb = audio_mp3::make_mp3_fixture(0, 3, 0, false);
    let cov_e2 = audio_mp3::decode_mp3(cov_fb[..]);
    assert(!cov_e2.ok && cov_e2.rc == 2);
    print("E2E OK");
}
