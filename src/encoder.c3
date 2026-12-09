module c3_qoi;


excuse { INVALID_CHANNEL_COUNT }

Rgba[64] arr64 = {};



fn void? QoiFile.encode(&self, DimensionPair area, 
                        char colorspace, char[] image_raw) {
    usz pixel_count = area.calc();
    usz channel_count = image_raw.len / pixel_count;  
    if (channel_count != 3 && channel_count != 4) return INVALID_CHANNEL_COUNT~; 
    self.header = {
        .colorspace = colorspace,
        .channels = channel_count == 3 ? 0 : 1,
        .w_h = area
    };
    
    
    
}



