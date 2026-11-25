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
    uint result = ((uint) (self[self.pos]) << 24 
                   | (uint) self[self.pos + 1] << 16
                   | (uint) self[self.pos + 2] << 8
                   | (uint) self[self.pos + 3]);
    self.pos += 4;
    return result;
}


fn uint hash_index(Rgba pixel) @inline {
    return (pixel.r * 3 + pixel.g * 5 + b * 7 + a * 11) % 64;
}

fn void QoiFile.decode_header(&self) {
    QoiHeader header = {};
    if (qoi_file.len < 14) os::exit(1);
    header.magic = self[0:4];
    if (header.magic != "qoif") {
        os::exit(1);
    }
    self.pos += 4;
    header.w_h.width = self.parse_u32();
    header.w_h.height = self.parse_u32();
    header.channels = self[self.pos++];
    if (header.channels != 3 && header.channels != 4) {
        os::exit(1);
    }

    header.colorspace = self[self.pos++];
}


fn char[] QoiFile.decode(&self) {
    usz pixel_count = self.w_h.width * self.w_h.height;
    Rgba[] arr64 = mem::new_array(Rgba, 64);
    Rgba[] result = mem::new_array(Rgba, pixel_count);
    self.decode_header();
    for (usz i = 0; i < pixel_count; i++) {    
        char curr = self[self.pos++]; 
        switch (curr) {
            case 0xFE:
                result[i] = { 
                    .r = self[self.pos++], 
                    .g = self[self.pos++],
                    .b = self[self.pos++],
                    .a = 255
                };
                arr64[hash_index(result[i])] = result[i];
                continue;
            case 0xFF:
                result[i] = {
                    .r = self[self.pos++],
                    .g = self[self.pos++],
                    .b = self[self.pos++],
                    .a = slef[self.pos++]
                };
                arr64[hash_index(result[i])] = result[i];
                continue;
        }

        switch (curr >> 7) {
            case 0x0: 
                Rgba pixel = arr64[curr & 0x3f];                
                result[i] = pixel;
            case 0x1: 
                char dr = (curr & 0x20) >> 4;
                char dg = (curr & 0xB) >> 2;
                char db = (curr & 0x3);
                
                Rgba prev = result[i - 1];
                result[i] = {
                    .r = prev.r + (dr - 2),
                    .g = prev.g + (dg - 2),

                };
        }

    }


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

    // } else if (args[1] == "-e") {
    //     encode()
    }
    
	io::printn("Hello, World!");
	return 0;
}
