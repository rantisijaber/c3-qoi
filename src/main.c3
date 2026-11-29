module c3_qoi;

import std::os;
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

Rgba fake_prev = { .r = 0, .g = 0, .b = 0, .a = 255 };


struct QoiFile {
    QoiHeader header;
    char[] qoi_data;
    usz pos;
} 

fn usz QoiFile.len(&self) @operator(len) {
    return self.qoi_data.len;
}

// fn char QoiFile.get_byte(&self, usz index) @operator([]) {
//     return self.qoi_data[index];
// }

fn uint QoiFile.parse_u32(&self) {
    uint result = ((uint) (self.qoi_data[self.pos] << 24) 
                   | (uint) self.qoi_data[self.pos + 1] << 16
                   | (uint) self.qoi_data[self.pos + 2] << 8
                   | (uint) self.qoi_data[self.pos + 3]);
    self.pos += 4;
    return result;
}


fn uint hash_index(Rgba pixel) @inline {
    return (pixel.r * 3 + pixel.g * 5 + pixel.b * 7 + pixel.a * 11) % 64;
}

fn void QoiFile.decode_header(&self) {
    QoiHeader header = {};
    // if (self.len < 14) os::exit(1);
    header.magic = self.qoi_data[0:4];
    if ((String)&header.magic != "qoif") {
        os::exit(1);
    }
    self.pos += 4;
    header.w_h.width = self.parse_u32();
    header.w_h.height = self.parse_u32();
    header.channels = self.qoi_data[self.pos++];
    if (header.channels != 3 && header.channels != 4) {
        os::exit(1);
    }

    header.colorspace = self.qoi_data[self.pos++];
    self.header = header;
}


fn Rgba[] QoiFile.decode(&self, char[] bytes) {
    self.qoi_data = bytes;
    io::printf("%d", self.qoi_data.len);
    self.decode_header();
    usz pixel_count = (usz) self.header.w_h.width * (usz) self.header.w_h.height;
    Rgba[] arr64 = mem::new_array(Rgba, 64);
    Rgba[] result = mem::new_array(Rgba, (sz) pixel_count);
    for (usz i = 0; i < pixel_count; i++) {    
        char curr = self.qoi_data[self.pos++]; 
        switch (curr) {
            case 0xFE:
                result[i] = { 
                    .r = self.qoi_data[self.pos++], 
                    .g = self.qoi_data[self.pos++],
                    .b = self.qoi_data[self.pos++],
                    .a = i > 0 ? result[i - 1].a : fake_prev.a
                };
                arr64[hash_index(result[i])] = result[i];
                continue;
            case 0xFF:
                result[i] = {
                    .r = self.qoi_data[self.pos++],
                    .g = self.qoi_data[self.pos++],
                    .b = self.qoi_data[self.pos++],
                    .a = self.qoi_data[self.pos++]
                };
                arr64[hash_index(result[i])] = result[i];
                continue;
        }

        switch (curr >> 6) {
            case 0x0: 
                Rgba pixel = arr64[curr & 0x3f];                
                result[i] = pixel;
            case 0x1: { 
                char dr = (curr & 0x30) >> 4;
                char dg = (curr & 0x0C) >> 2;
                char db = (curr & 0x3);
                
                Rgba prev = i > 0 ? result[i - 1] : fake_prev;
                result[i] = {
                    .r = prev.r - 2 + dr,
                    .g = prev.g - 2 + dg,
                    .b = prev.b - 2 + db,
                    .a = prev.a
                };

                arr64[hash_index(result[i])] = result[i];
            }
            // dr - dg: curr_px.r = prev_px.r + everything
        // dr_dg = (cur_px.r - prev_px.r) - (cur_px.g - prev_px.g)
        // db_dg = (cur_px.b - prev_px.b) - (cur_px.g - prev_px.g)
            case 0x2: {
                Rgba prev = i > 0 ? result[i - 1] : fake_prev;
                char dg = (curr & 0x3F) - 32;
                char drdb = self.qoi_data[self.pos++];
                char drdg = ((drdb & 0xF0) >> 4) - 8;
                char dbdg = (drdb & 0xF) - 8;
                
                char curr_g = dg + prev.g;
                result[i] = {
                    .r = drdg + prev.r + dg,
                    .g = curr_g,
                    .b = dbdg + prev.b + dg,
                    .a = i > 0 ? result[i - 1].a : 255
                };
                arr64[hash_index(result[i])] = result[i];
                continue;
            }
                
            case 0x3: {
                char run = (curr & 0x3F) + 1;
                Rgba prev = i > 0 ? result[i - 1] : fake_prev;
                usz ri = 0;
                for (ri = 0; i + ri < pixel_count 
                     && ri < run; ri++) {
                    result[i + ri] = prev;
                }
                i = ri + i - 1;
                continue;
            } 
        }

    }
    return result;

}



fn void encode(char[] image_raw) {
    
}



fn int main(String[] args)
{
    if (args.len < 3) return 1;
    if (args[1] == "-d") {
        char[]? qoi_bytes = file::load(mem, args[2]);
        if (catch error = qoi_bytes) {
            return 1;
        }

        QoiFile file = {}; 
        Rgba[] result = file.decode(qoi_bytes);
        
        char[] data = ((char*)result.ptr)[:result.len * 4];
    // } else if (args[1] == "-e") {
    //     encode()
        File? decoded_output = file::open("decoded.bin", "wb");
        
        if (catch error = decoded_output.write(data)) return 1;
        
        defer (void)decoded_output.close();
    }
        
	io::printn("Hello, World!");
	return 0;
}
