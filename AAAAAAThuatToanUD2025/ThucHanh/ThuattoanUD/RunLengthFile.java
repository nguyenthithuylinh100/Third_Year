import java.io.*;

public class RunLengthFile {
    private static final int R    = 256; // số lượng giá trị có thể ghi (0-255)
    private static final int LG_R = 8;   // số bit để biểu diễn R (2^8 = 256)

    /**
     * Nén file nhị phân input thành file output (Run-length encoding)
     */
    public static void compress(String inputFile, String outputFile) throws IOException {
        BinaryIn in  = new BinaryIn(inputFile);
        BinaryOut out = new BinaryOut(outputFile);

        char run = 0;
        boolean old = false;

        while (!in.isEmpty()) {
            boolean bit = in.readBoolean();
            if (bit != old) {
                out.write(run, LG_R);
                run = 1;
                old = bit;
            } else {
                if (run == R - 1) {
                    out.write(run, LG_R);
                    run = 0;
                    out.write(run, LG_R);
                }
                run++;
            }
        }
        out.write(run, LG_R); // ghi nốt phần còn lại
        out.close();
    }

    /**
     * Giải nén file nén input thành file output
     */
    public static void expand(String inputFile, String outputFile) throws IOException {
        BinaryIn in  = new BinaryIn(inputFile);
        BinaryOut out = new BinaryOut(outputFile);

        boolean bit = false;
        while (!in.isEmpty()) {
            int run = in.readInt(LG_R);
            for (int i = 0; i < run; i++) {
                out.write(bit);
            }
            bit = !bit; // đảo bit
        }
        out.close();
    }

    /**
     * So sánh 2 file byte theo byte
     */
    private static boolean compareFiles(String f1, String f2) throws IOException {
        try (InputStream in1 = new FileInputStream(f1);
             InputStream in2 = new FileInputStream(f2)) {

            int b1, b2;
            while ((b1 = in1.read()) != -1 && (b2 = in2.read()) != -1) {
                if (b1 != b2) return false;
            }
            return (in1.read() == -1 && in2.read() == -1);
        }
    }

    /**
     * Dump nội dung file dưới dạng bit (dùng BinaryDump logic)
     */
    private static void dumpFile(String fileName, int bitsPerLine) throws IOException {
        System.out.println("\n--- Dump file: " + fileName + " ---");
        BinaryIn in = new BinaryIn(fileName);

        int count = 0;
        while (!in.isEmpty()) {
            if (bitsPerLine > 0 && count > 0 && count % bitsPerLine == 0) {
                System.out.println();
            }
            if (in.readBoolean()) System.out.print(1);
            else                  System.out.print(0);
            count++;
        }
        if (bitsPerLine > 0) System.out.println();
        System.out.println("Tổng số bit: " + count);
    }

    /**
     * Demo: nén → bung → so sánh → dump
     */
    public static void main(String[] args) throws IOException {
    String inputFile  = "D:/AAAAAAThuatToanUD2025/ThucHanh/ThuattoanUD/q64x96.bin";
    // file ban đầu
    String compressed = "q64x96bin.rle";      // file nén
    String outputFile = "q64x96bin_out.txt";  // file bung

    // B1: Nén
    compress(inputFile, compressed);

    // B2: Bung
    expand(compressed, outputFile);

    // B3: So sánh
    boolean same = compareFiles(inputFile, outputFile);
    System.out.println("File gốc và file bung giống nhau? " + same);

    // B4: Dump ra để so sánh trực quan
   /* dumpFile(inputFile, 64);
    dumpFile(compressed, 64);
    dumpFile(outputFile, 64);*/
}

}
