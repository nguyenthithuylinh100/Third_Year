import java.util.LinkedHashSet;

public class BoyerMoore_VN {
    private final int R;     // the radix
    private int[] right;     // the bad-character skip array

    private char[] pattern;  // store the pattern as a character array
    private String pat;      // or as a string
    private static final Alphabet VIETNAMESE;

    // Khởi tạo bảng chữ cái tiếng Việt
    static {
        String raw =
            "aăâbcdđeêghiklmnoôơpqrstuưvxy" +
            "AĂÂBCDĐEÊGHIKLMNOÔƠPQRSTUƯVXY" +
            "áàảãạắằẳẵặấầẩẫậéèẻẽẹếềểễệ" +
            "óòỏõọốồổỗộớờởỡợúùủũụứừửữự" +
            "íìỉĩịýỳỷỹỵ" +
            "ÁÀẢÃẠẮẰẲẴẶẤẦẨẪẬÉÈẺẼẸẾỀỂỄỆ" +
            "ÓÒỎÕỌỐỒỔỖỘỚỜỞỠỢÚÙỦŨỤỨỪỬỮỰ" +
            "ÍÌỈĨỊÝỲỶỸỴ" +
            ".,!?;:\"'()[]- ";

        // loại bỏ ký tự trùng lặp
        StringBuilder sb = new StringBuilder();
        LinkedHashSet<Character> set = new LinkedHashSet<>();
        for (char c : raw.toCharArray()) set.add(c);
        for (char c : set) sb.append(c);

        VIETNAMESE = new Alphabet(sb.toString());
    }


    public BoyerMoore_VN(String pat) {
        this.R = VIETNAMESE.radix();
        this.pat = pat;
        this.pattern = pat.toCharArray(); // cần gán pattern ở đây!
    
        right = new int[R];
        for (int c = 0; c < R; c++)
            right[c] = -1;
        for (int j = 0; j < pat.length(); j++)
            right[VIETNAMESE.toIndex(pat.charAt(j))] = j;
    }


    public BoyerMoore_VN(char[] pattern, int R) {
        this.R = R;
        this.pattern = new char[pattern.length];
        for (int j = 0; j < pattern.length; j++)
            this.pattern[j] = pattern[j];

        // position of rightmost occurrence of c in the pattern
        right = new int[R];
        for (int c = 0; c < R; c++)
            right[c] = -1;
        for (int j = 0; j < pattern.length; j++)
            right[pattern[j]] = j;
    }


    public int search(String txt) {
        int m = pat.length();
        int n = txt.length();
        int skip;
        for (int i = 0; i <= n - m; i += skip) {
            skip = 0;
            for (int j = m-1; j >= 0; j--) {
                if (VIETNAMESE.toIndex(pat.charAt(j)) != VIETNAMESE.toIndex(txt.charAt(i+j))) {
                    skip = Math.max(1, j - right[VIETNAMESE.toIndex(txt.charAt(i+j))]);
                    break;
                }
            }
            if (skip == 0) return i;    // found
        }
        return n;                       // not found
    }


    public int search(char[] text) {
        int m = pattern.length;
        int n = text.length;
        int skip;
        for (int i = 0; i <= n - m; i += skip) {
            skip = 0;
            for (int j = m-1; j >= 0; j--) {
               if (pattern[j] != text[i+j]) { skip = Math.max(1, j - right[text[i+j]]); break; }

            }
            if (skip == 0) return i;    // found
        }
        return n;                       // not found
    }


    public static void main(String[] args) {
        String txt = "Đại học Giao Thông Vận Tải - Đường đến thành công";
        String pat = "Đường đến";
    
        BoyerMoore_VN bm = new BoyerMoore_VN(pat);
        int offset = bm.search(txt);
    
        System.out.println("text:    " + txt);
        System.out.print("pattern: ");
        for (int i = 0; i < offset; i++) System.out.print(" ");
        System.out.println(pat);
        System.out.println("Vị trí: " + offset);
    }
}


