/******************************************************************************
 *  Compilation:  javac LZWFile.java
 *  Execution:    java LZWFile - < input.txt   (compress)
 *  Execution:    java LZWFile + < input.txt   (expand)
 *  Dependencies: BinaryIn.java BinaryOut.java
 *  Data files:   https://algs4.cs.princeton.edu/55compression/abraLZW.txt
 *                https://algs4.cs.princeton.edu/55compression/ababLZW.txt
 *
 *  Compress or expand binary input from standard input using LZWFile.
 *

 ******************************************************************************/

 

/**
 *  The {@code LZWFile} class provides static methods for compressing
 *  and expanding a binary input using LZWFile compression over the 8-bit extended
 *  ASCII alphabet with 12-bit codewords.
 *  <p>
 *  WARNING: Starting with Oracle Java 7u6, the substring method takes time and
 *  space linear in the length of the extracted substring (instead of constant
 *  time an space as in earlier versions). As a result, compression takes
 *  quadratic time. TODO: fix.
 *  See <a href = "http://java-performance.info/changes-to-string-java-1-7-0_06/">this article</a>
 *  for more details.
 *  <p>
 *  For additional documentation,
 *  see <a href="https://algs4.cs.princeton.edu/55compression">Section 5.5</a> of
 *  <i>Algorithms, 4th Edition</i> by Robert Sedgewick and Kevin Wayne.
 *
 *  @author Robert Sedgewick
 *  @author Kevin Wayne
 */
public class LZWFile {
    private static final int R = 256;        // number of input chars
    private static final int L = 4096;       // number of codewords = 2^W
    private static final int W = 12;         // codeword width

    // Do not instantiate.
    private LZWFile() { }

    /**
     * Reads a sequence of 8-bit bytes from standard input; compresses
     * them using LZWFile compression with 12-bit codewords; and writes the results
     * to standard output.
     */
    public static void compressFile(BinaryIn in, BinaryOut out) {
        String input = in.readString();
        TST<Integer> st = new TST<Integer>();
    
        for (int i = 0; i < R; i++)
            st.put("" + (char) i, i);
    
        int code = R + 1;
    
        while (input.length() > 0) {
            String s = st.longestPrefixOf(input);
            out.write(st.get(s), W);
            int t = s.length();
            if (t < input.length() && code < L)
                st.put(input.substring(0, t + 1), code++);
            input = input.substring(t);
        }
        out.write(R, W); // EOF
        out.close();   
    }



    /**
     * Reads a sequence of bit encoded using LZWFile compression with
     * 12-bit codewords from standard input; expands them; and writes
     * the results to standard output.
     */
    public static void expandFile(String inFile, String outFile) {
        BinaryIn in = new BinaryIn(inFile);
        BinaryOut out = new BinaryOut(outFile);
    
        String[] st = new String[L];
        int i;
    
        for (i = 0; i < R; i++)
            st[i] = "" + (char) i;
        st[i++] = "";
    
        int codeword = in.readInt(W);
        if (codeword == R) return;
        String val = st[codeword];
    
        while (true) {
            out.write(val);
            codeword = in.readInt(W);
            if (codeword == R) break;
            String s = st[codeword];
            if (i == codeword) s = val + val.charAt(0);
            if (i < L) st[i++] = val + s.charAt(0);
            val = s;
        }
        out.close();   
}



    /**
     * Sample client that calls {@code compress()} if the command-line
     * argument is "-" an {@code expand()} if it is "+".
     *
     * @param args the command-line arguments
     */
    public static void main(String[] args) {
        // Nén từ input.txt -> test.lzw
        BinaryIn in = new BinaryIn("input.txt");
        BinaryOut out = new BinaryOut("test.lzw");
    
        compressFile(in, out);
        out.close();  
    
        // Giải nén từ test.lzw -> output.txt
        expandFile("test.lzw", "output.txt");
    
        System.out.println("Đã nén xong input.txt thành test.lzw");
        System.out.println("Đã giải nén thành output.txt");
    }


}

/******************************************************************************
 *  Copyright 2002-2025, Robert Sedgewick and Kevin Wayne.
 *
 *  This file is part of algs4.jar, which accompanies the textbook
 *
 *      Algorithms, 4th edition by Robert Sedgewick and Kevin Wayne,
 *      Addison-Wesley Professional, 2011, ISBN 0-321-57351-X.
 *      http://algs4.cs.princeton.edu
 *
 *
 *  algs4.jar is free software: you can redistribute it and/or modify
 *  it under the terms of the GNU General Public License as published by
 *  the Free Software Foundation, either version 3 of the License, or
 *  (at your option) any later version.
 *
 *  algs4.jar is distributed in the hope that it will be useful,
 *  but WITHOUT ANY WARRANTY; without even the implied warranty of
 *  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 *  GNU General Public License for more details.
 *
 *  You should have received a copy of the GNU General Public License
 *  along with algs4.jar.  If not, see http://www.gnu.org/licenses.
 ******************************************************************************/
