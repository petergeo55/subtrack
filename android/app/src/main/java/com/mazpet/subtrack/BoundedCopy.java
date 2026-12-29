package com.mazpet.subtrack;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;

final class BoundedCopy {
    // Metadata from document providers can be missing or inaccurate.
    static boolean copy(InputStream source, OutputStream target, int remaining) throws IOException {
        byte[] buffer = new byte[8192];
        while (remaining > 0) {
            int n = source.read(buffer, 0, Math.min(buffer.length, remaining));
            if (n < 0) return true;
            if (n == 0) throw new IOException();
            target.write(buffer, 0, n);
            remaining -= n;
        }
        return source.read() == -1;
    }
}
