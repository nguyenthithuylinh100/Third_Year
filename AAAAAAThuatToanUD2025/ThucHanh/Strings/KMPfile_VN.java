import java.io.File;
import java.io.FileNotFoundException;
import java.util.LinkedHashSet;
import java.util.Scanner;

public class KMPfile_VN {
    private final int R;       // kích thước bảng chữ cái
    private int[][] dfa;       // bảng DFA
    private String pat;        // mẫu cần tìm
    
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

    // Constructor: dùng chuỗi mẫu
    public KMPfile_VN(String pat) {
        this.R = VIETNAMESE.radix();
        this.pat = pat;
        buildDFA(pat.toCharArray());
    }

    // Constructor: dùng mảng ký tự mẫu
    public KMPfile_VN(char[] pattern) {
        this.R = VIETNAMESE.radix();
        this.pat = new String(pattern);
        buildDFA(pattern);
    }

    // Xây dựng DFA
    private void buildDFA(char[] pattern) {
        int m = pattern.length;
        dfa = new int[R][m];
        dfa[VIETNAMESE.toIndex(pattern[0])][0] = 1;

        for (int x = 0, j = 1; j < m; j++) {
            for (int c = 0; c < R; c++)
                dfa[c][j] = dfa[c][x];  // copy mismatch
            int idx = VIETNAMESE.toIndex(pattern[j]);
            dfa[idx][j] = j + 1;        // khớp
            x = dfa[idx][x];            // cập nhật restart
        }
    }

    // Hàm tìm kiếm
    public int search(String txt) {
        int m = pat.length();
        int n = txt.length();
        int i, j;
        for (i = 0, j = 0; i < n && j < m; i++) {
            char c = txt.charAt(i);
            try {
                j = dfa[VIETNAMESE.toIndex(c)][j];
            } catch (IllegalArgumentException e) {
                j = 0; // ký tự không thuộc bảng chữ cái
            }
        }
        if (j == m) return i - m; // tìm thấy
        return -1;                // không tìm thấy
    }

    // Main
    public static void main(String[] args) throws FileNotFoundException {
        if (args.length < 2) {
            System.out.println("Cách dùng: java KMPfile_VN <file_mau> <file_vanban>");
            return;
        }

        File patFile = new File(args[0]);
        File txtFile = new File(args[1]);

        // Đọc mẫu
        Scanner sc1 = new Scanner(patFile, "UTF-8");
        StringBuilder patBuilder = new StringBuilder();
        while (sc1.hasNext()) patBuilder.append(sc1.next()).append(" ");
        sc1.close();
        String pat = patBuilder.toString().trim();

        // Đọc văn bản
        Scanner sc2 = new Scanner(txtFile, "UTF-8");
        StringBuilder txtBuilder = new StringBuilder();
        while (sc2.hasNext()) txtBuilder.append(sc2.next()).append(" ");
        sc2.close();
        String txt = txtBuilder.toString().trim();

        // Thực thi KMP
        KMPfile_VN kmp = new KMPfile_VN(pat);
        int offset = kmp.search(txt);

        // In kết quả
        System.out.println("Văn bản:   " + txt);
        if (offset != -1) {
            System.out.print("Mẫu:       ");
            for (int i = 0; i < offset; i++) System.out.print(" ");
            System.out.println(pat);
        } else {
            System.out.println("Không tìm thấy mẫu trong văn bản.");
        }
    }
}
