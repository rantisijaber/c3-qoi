module c3_qoi;


struct DimensionPair {
    uint width;
    uint height;
}

struct QoiHeader {
    char colorspace;
    char channels;
    char[4] magic;
    DimensionPair w_h; 
}

struct Rgba {
    char r;
    char g;
    char b;
    char a;
}

Rgba fake_prev = { .r = 0, .g = 0, .b = 0, .a = 255 };


struct QoiFile {
    QoiHeader header;
    char[] qoi_data;
    usz pos;
} 

fn usz QoiFile.len(&self) @operator(len) {
    return self.qoi_data.len;
}

fn uint hash_index(Rgba pixel) @inline {
    return (pixel.r * 3 + pixel.g * 5 + pixel.b * 7 + pixel.a * 11) % 64;
}
