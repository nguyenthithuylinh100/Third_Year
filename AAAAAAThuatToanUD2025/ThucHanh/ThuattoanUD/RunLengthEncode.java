import edu.princeton.cs.algs4.BinaryIn;
import edu.princeton.cs.algs4.BinaryOut;

public class RunLengthEncode {
    private static final int R = 256;   // max run length
    private static final int LG_R = 8;  // bits to represent run length

    public static void encode(String inFile, String outFile) {
        BinaryIn in = new BinaryIn(inFile);
        BinaryOut out = new BinaryOut(outFile);

        char run = 0;
        boolean old = false;

        while (!in.isEmpty()) {
            boolean b = in.readBoolean();
            if (b != old) {
                out.write(run, LG_R);
                run = 1;
                old = !old;
            } else {
                if (run == R - 1) {
                    out.write(run, LG_R);
                    run = 0;
                    out.write(run, LG_R);
                }
                run++;
            }
        }
        out.write(run, LG_R);
        out.close();
    }

    public static void main(String[] args) {
        encode("q32x48.bin", "q32x48.rle");   // file nén
    }
}
