import java.util.HashMap;
import java.util.Map;

public class LZWFileVN {
    private static final int R = 256;        // số ký hiệu đầu vào (byte)
    private static final int L = 4096;       // số codewords = 2^W
    private static final int W = 12;         // độ rộng codeword (bit)

    // Do not instantiate.
    private LZWFileVN() { }

    /**
     * Nén file đầu vào (UTF-8 byte).
     */
    public static void compressFile(BinaryIn in, BinaryOut out) {
        
        String input = in.readString(); // biểu diễn tạm bằng String (mỗi char = 1 byte)

        // Khởi tạo từ điển với 256 ký hiệu byte
        Map<String, Integer> st = new HashMap<>();
        for (int i = 0; i < R; i++)
            st.put("" + (char) i, i);

        int code = R + 1;

        while (input.length() > 0) {
            String s = longestPrefix(st, input);
            out.write(st.get(s), W);
            int t = s.length();
            if (t < input.length() && code < L)
                st.put(input.substring(0, t + 1), code++);
            input = input.substring(t);
        }
        out.write(R, W); // EOF
        out.close();
    }

    // Tìm prefix dài nhất có trong từ điển
    private static String longestPrefix(Map<String, Integer> st, String input) {
        StringBuilder prefix = new StringBuilder();
        String longest = "";
        for (int i = 0; i < input.length(); i++) {
            prefix.append(input.charAt(i));
            if (st.containsKey(prefix.toString())) {
                longest = prefix.toString();
            } else break;
        }
        return longest;
    }

    /**
     * Giải nén file LZW (UTF-8 byte).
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
            // Ghi trực tiếp chuỗi byte (dùng getBytes để giữ đúng UTF-8)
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

    public static void main(String[] args) {
        // Nén từ inputVN.txt -> testVN.lzw
        BinaryIn in = new BinaryIn("inputVN.txt");
        BinaryOut out = new BinaryOut("testVN.lzw");
        compressFile(in, out);

        // Giải nén từ testVN.lzw -> outputVN.txt
        expandFile("testVN.lzw", "outputVN.txt");

        System.out.println("Đã nén xong inputVN.txt thành testVN.lzw");
        System.out.println("Đã giải nén thành outputVN.txt");
    }
}
