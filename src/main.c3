module c3_qoi;
import std::io;

struct QoiHeader {
    char colorspace;
    char channels;
    char[4] magic;
    uint width;
    uint height;
}

struct Rgb {
    char r;
    char g;
    char b;
}

struct Rgba {
    Rgb rgb;
    char a;
}

fn int main(String[] args)
{
	io::printn("Hello, World!");
	return 0;
}
