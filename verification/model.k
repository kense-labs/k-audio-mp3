import std;
import audio_mp3 from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let brs: i64[2] = [0, 9];
    let srs: i64[2] = [1, 3];
    for bi in 0..2 {
        for si in 0..2 {
            for tr in 0..2 {
                let br = brs[bi];
                let sr = srs[si];
                let buf = audio_mp3::make_mp3_fixture(br, sr, 0, tr == 1);
                let res = audio_mp3::decode_mp3(buf[..]);
                let exp = (br == 9) && (sr == 1) && (tr == 0);
                let post = if exp {
                    res.rc == 0 && res.frame_bytes == 384 && res.samples == 1152
                } else {
                    res.rc > 0 && res.samples == 0
                };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
