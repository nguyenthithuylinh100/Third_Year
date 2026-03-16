import java.nio.charset.StandardCharsets;
import java.util.LinkedHashSet;

/**
 * Phiên bản sửa cho LZW với Alphabet tiếng Việt (Cách 2).
 * - LZW hoạt động trên ký hiệu trong VIETNAMESE (index -> char).
 * - Khi ghi output.txt: chuyển String -> UTF-8 bytes và ghi từng byte bằng BinaryOut.write(..., 8).
 */
public class LZWFile_VN {

    private static int R;          // sẽ gán bằng VIETNAMESE.radix() trong static block
    private static final int L = 4096;   // số codeword tối đa (2^W)
    private static final int W = 12;      // width = 12 bit

    public static final Alphabet VIETNAMESE;

    static {
        String raw =
            // Chữ thường cơ bản
            "aăâbcdđeêghiklmnoôơpqrstuưvxy" +
            // Chữ hoa cơ bản
            "AĂÂBCDĐEÊGHIKLMNOÔƠPQRSTUƯVXY" +
            // Nguyên âm có dấu (thường)
            "áàảãạắằẳẵặấầẩẫậéèẻẽẹếềểễệ" +
            "óòỏõọốồổỗộớờởỡợúùủũụứừửữự" +
            "íìỉĩịýỳỷỹỵ" +
            // Nguyên âm có dấu (hoa)
            "ÁÀẢÃẠẮẰẲẴẶẤẦẨẪẬÉÈẺẼẸẾỀỂỄỆ" +
            "ÓÒỎÕỌỐỒỔỖỘỚỜỞỠỢÚÙỦŨỤỨỪửỰ" +
            "ÍÌỈĨỊÝỲỶỸỴ" +
            // Dấu câu, khoảng trắng, xuống dòng, tab
            ".,!?;:\"'()[]- \n\t";

        // Loại bỏ ký tự trùng lặp, giữ thứ tự
        StringBuilder sb = new StringBuilder();
        LinkedHashSet<Character> set = new LinkedHashSet<>();
        for (char c : raw.toCharArray()) set.add(c);
        for (char c : set) sb.append(c);

        VIETNAMESE = new Alphabet(sb.toString());
        R = VIETNAMESE.radix();   // gán R tương ứng với kích thước bảng chữ
    }

    // ----------- Compression (từ file text -> file nén) ------------
    public static void compressFile(String inputFile, String outputFile) {
        BinaryIn in = new BinaryIn(inputFile);
        BinaryOut out = new BinaryOut(outputFile);

        String input = in.readString();         // đọc file (Java String, Unicode)
        // LZW hoạt động trên "ký tự" của Alphabet: chuyển String thành chuỗi ký tự (Java char) như bình thường
        TST<Integer> st = new TST<>();

        // Khởi tạo dictionary theo Alphabet VIETNAMESE (index -> char)
        for (int i = 0; i < R; i++) {
            st.put("" + VIETNAMESE.toChar(i), i);
        }

        int code = R + 1; // R dành cho EOF

        while (input.length() > 0) {
            String s = st.longestPrefixOf(input);

            // Nếu không có prefix hợp lệ (ký tự đầu không nằm trong Alphabet),
            // thêm ký tự đó vào bảng tạm và xử lý như ký tự đơn.
            if (s == null || s.length() == 0) {
                char first = input.charAt(0);
                // Nếu ký tự chưa có trong bảng, thêm vào (nên tránh trường hợp hiếm)
                if (!st.contains("" + first) && code < L) {
                    st.put("" + first, code++);
                }
                // giờ xuất mã của ký tự (nếu tồn tại)
                Integer codeOfFirst = st.get("" + first);
                if (codeOfFirst == null) {
                    // fallback: nếu vẫn null (rất hiếm), bỏ ký tự
                    input = input.substring(1);
                    continue;
                }
                out.write(codeOfFirst, W);
                input = input.substring(1);
                continue;
            }

            // Có prefix hợp lệ
            out.write(st.get(s), W);

            int t = s.length();
            if (t < input.length() && code < L) {
                st.put(input.substring(0, t + 1), code++);
            }
            input = input.substring(t);
        }

        // ghi EOF
        out.write(R, W);
        out.close();
    }

    // ----------- Expansion (từ file nén -> file text UTF-8) ------------
    public static void expandFile(String inFile, String outFile) {
        BinaryIn in = new BinaryIn(inFile);
        BinaryOut out = new BinaryOut(outFile);

        String[] st = new String[L];
        int i;

        // Khởi tạo bảng giải nén theo Alphabet VIETNAMESE
        for (i = 0; i < R; i++) st[i] = "" + VIETNAMESE.toChar(i);
        st[i++] = "";  // chừa chỗ cho EOF

        int codeword;
        try {
            codeword = in.readInt(W);
        } catch (java.util.NoSuchElementException e) {
            // file nén rỗng -> nothing to expand
            out.close();
            return;
        }

        if (codeword == R) { out.close(); return; } // EOF ngay

        String val = st[codeword];

        while (true) {
            // KHÔNG ghi String trực tiếp (BinaryOut.write(String) ném lỗi với char > 255).
            // Thay vào đó: chuyển String val -> UTF-8 bytes rồi ghi từng byte 8 bit.
            if (val != null && val.length() > 0) {
                byte[] utf8 = val.getBytes(StandardCharsets.UTF_8);
                for (byte b : utf8) {
                    out.write(b & 0xFF, 8);    // ghi mỗi byte 8 bit
                }
            }

            // đọc code tiếp
            try {
                codeword = in.readInt(W);
            } catch (java.util.NoSuchElementException e) {
                break; // kết thúc bất ngờ
            }
            if (codeword == R) break; // EOF

            String s = null;
            if (codeword < i) s = st[codeword];

            // theo chuẩn LZW: nếu codeword == i thì s = val + firstChar(val)
            if (s == null) s = val + val.charAt(0);

            // thêm vào bảng
            if (i < L) st[i++] = val + s.charAt(0);

            val = s;
        }

        out.close();
    }
   
    public static void main(String[] args) {
        String inputFile = "inputVN.txt";
        String compressedFile = "testVN.lzw";
        String outputFile = "outputVN.txt";

        System.out.println("Bắt đầu nén file: " + inputFile);
        LZWFile_VN.compressFile(inputFile, compressedFile);
        System.out.println("Đã nén xong. File nén: " + compressedFile);

        System.out.println("\nBắt đầu giải nén file: " + compressedFile);
        LZWFile_VN.expandFile(compressedFile, outputFile);
        System.out.println("Đã giải nén xong. File đầu ra: " + outputFile);

        System.out.println("\nKiểm tra: Mở file " + outputFile + " để so sánh với " + inputFile + ".");
    }
    
}

