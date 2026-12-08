module c3_qoi;


fn void QoiFile.encode(&self, DimensionPair area, 
                       char channels, char colorspace, char[] image_raw) {
    self.header = {
        .colorspace = colorspace,
        .channels = channels,
        .w_h = area
    };

    ulong length = area.calc();
     

    
    
}



