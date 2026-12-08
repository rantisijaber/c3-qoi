module c3_qoi;

import std::os;
import std::io;

fn int main(String[] args)
{
    if (args.len < 3) return 1;
    
    QoiFile file = {}; 
    if (args[1] == "-d") {
        char[]? qoi_bytes = file::load(mem, args[2]);
        if (catch error = qoi_bytes) {
            return 1;
        }

        Rgba[] result = file.decode(qoi_bytes);
        
        char[] data = ((char*)result.ptr)[:result.len * 4];
        
        File? decoded_output = file::open("decoded.bin", "wb");
        if (catch error = decoded_output.write(data)) return 1;
        
        defer (void)decoded_output.close();

    } else if (args[1] == "-e") {
        
        char[]? raw = file::load(mem, args[2]);
        if (catch error = raw) {
            return 1;
        }

        DimensionPair area = {
            .width = args[3].to_uint() ?? 0,
            .height = args[4].to_uint() ?? 0
       };

        char channels = args[5].to_char() ?? 255;
        char colorspace = args[6].to_char() ?? 255; 

        if (area.any_zero() || area.calc() > 4000000 
            || channels == 255 || colorspace == 255) {
            return 1;
        }
        
        file.encode(area, channels, colorspace, raw);
    }        
	return 0;
}
