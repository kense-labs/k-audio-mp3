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
    print("E2E OK");
}
