module c3_qoi;
import std::io;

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

struct Rgb {
    char r;
    char g;
    char b;
}

struct Rgba {
    char r;
    char g;
    char b;
    char a;
}

struct QoiFile {
    char[] qoi_data;
    usz pos;
} 

fn usz QoiFile.len(&self) @operator(len) {
    return self.qoi_data.len;
}

fn char QoiFile.get_byte(&self, usz index) @operator([]) {
    return self.qoi_data[index];
}

fn uint QoiFile.parse_u32(&self) {
    uint result = ((uint) self[self.pos] << 24 
                   | (uint) self[self.pos + 1] << 16
                   | (uint) self[self.pos + 2] << 8
                   | (uint) self[self.pos + 3]);
    self.pos += 4;
    return result;
}


fn char[] QoiFile.decode(&self) {
    QoiHeader header = {};
    if (qoi_file.len < 14) os::exit(1);
    header.magic = self[0:4];
    if (header.magic != "qoif") {
        os::exit(1);
    }
    header.w_h.width = self.parse_u32();
    header.w_h.height = self.parse_u32();

}

fn void encode(char[] image_raw) {
    
}



fn int main(String[] args)
{
    if (args.len < 2) return 1;
    if (args[1] == "-d") {
        char[]? qoi_bytes = file::load(mem, args[2]);
        if (catch error = bytes) {
            return 1;
        }
        char[] raw = decode(qoi_bytes);

    } else if (args[1] == "-e") {
        encode()
    }
    
	io::printn("Hello, World!");
	return 0;
}
