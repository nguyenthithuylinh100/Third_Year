/******************************************************************************
 *  Knuth–Morris–Pratt (KMP) cho tiếng Việt
 ******************************************************************************/

public class KMP_VN {
    private final int R;       // kích thước bảng chữ cái
    private int[][] dfa;       // bộ tự động DFA
    private String pat;        // chuỗi mẫu
    private static final Alphabet VIETNAMESE;

    // Bảng chữ cái tiếng Việt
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
            "ÓÒỎÕỌỐỒỔỖỘỚỜỞỠỢÚÙỦŨỤỨỪỬỮỰ" +
            "ÍÌỈĨỊÝỲỶỸỴ" +
            // Dấu câu cơ bản (không lặp khoảng trắng)
            ".,!?;:\"'()[]- ";

        // loại bỏ trùng lặp
        StringBuilder sb = new StringBuilder();
        java.util.LinkedHashSet<Character> set = new java.util.LinkedHashSet<>();
        for (char c : raw.toCharArray()) set.add(c);
        for (char c : set) sb.append(c);

        VIETNAMESE = new Alphabet(sb.toString());
    }

    /**
     * Khởi tạo KMP với mẫu (String).
     */
    public KMP_VN(String pat) {
        this.R = VIETNAMESE.radix();
        this.pat = pat;
        buildDFA(pat);
    }

    /**
     * Xây dựng DFA cho mẫu.
     */
    private void buildDFA(String pat) {
        int m = pat.length();
        dfa = new int[R][m];
        dfa[VIETNAMESE.toIndex(pat.charAt(0))][0] = 1;
        for (int x = 0, j = 1; j < m; j++) {
            for (int c = 0; c < R; c++) dfa[c][j] = dfa[c][x];
            int idx = VIETNAMESE.toIndex(pat.charAt(j));
            dfa[idx][j] = j + 1;
            x = dfa[idx][x];
        }
    }

    /**
     * Tìm kiếm chuỗi mẫu trong văn bản.
     * @return vị trí bắt đầu, hoặc n nếu không tìm thấy
     */
    public int search(String txt) {
        int m = pat.length();
        int n = txt.length();
        int i, j;
        for (i = 0, j = 0; i < n && j < m; i++) {
            char c = txt.charAt(i);
            try {
                j = dfa[VIETNAMESE.toIndex(c)][j];
            } catch (IllegalArgumentException e) {
                j = 0; // ký tự không thuộc bảng chữ cái -> reset
            }
        }
        if (j == m) return i - m;
        return n;
    }

    /**
     * Chạy chương trình.
     */
    public static void main(String[] args) {
        if (args.length < 2) {
            System.out.println("Cách chạy: java KMP_VN <pattern> <text>");
            return;
        }

        String pat = args[0];
        String txt = args[1];

        KMP_VN kmp = new KMP_VN(pat);
        int offset = kmp.search(txt);

        System.out.println("text:    " + txt);
        System.out.print("pattern: ");
        for (int i = 0; i < offset; i++) System.out.print(" ");
        System.out.println(pat);
    }
}
