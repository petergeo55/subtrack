package com.mazpet.subtrack;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.util.Arrays;

public class BoundedCopyTest {
    public static void main(String[] args) throws Exception {
        for (int length : new int[]{0, 8191, 8192, 8193, 65536}) {
            byte[] bytes = new byte[length];
            Arrays.fill(bytes, (byte) 42);
            var source = new ByteArrayInputStream(bytes);
            var target = new ByteArrayOutputStream();
            boolean ok = BoundedCopy.copy(source, target, 8192);
            if (ok != (length <= 8192) || target.size() > 8192 ||
                length - source.available() > 8193 ||
                (ok && !Arrays.equals(bytes, target.toByteArray()))) {
                throw new AssertionError(length);
            }
        }
        System.out.println("Bounded copy checks passed");
    }
}
