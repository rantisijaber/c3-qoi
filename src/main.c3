module c3_qoi;

import std::os;
import std::io;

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
        
	return 0;
}
