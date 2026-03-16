import java.io.FileInputStream;
import java.io.IOException;
import org.apache.poi.xwpf.usermodel.XWPFDocument;
import org.apache.poi.xwpf.usermodel.XWPFParagraph;

public class LongestCommonSubstringVietnamese {

    private LongestCommonSubstringVietnamese() { }

    // Đọc toàn bộ text từ file DOCX
    public static String readDocx(String filePath) {
        StringBuilder text = new StringBuilder();
        try (FileInputStream fis = new FileInputStream(filePath);
             XWPFDocument document = new XWPFDocument(fis)) {
            for (XWPFParagraph para : document.getParagraphs()) {
                text.append(para.getText()).append("\n");
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
        return text.toString();
    }

    // Lấy LCP dựa trên chỉ số alphabet
    private static String lcp(String s, int p, String t, int q, Alphabet alpha) {
        int n = Math.min(s.length() - p, t.length() - q);
        for (int i = 0; i < n; i++) {
            if (alpha.toIndex(s.charAt(p + i)) != alpha.toIndex(t.charAt(q + i)))
                return s.substring(p, p + i);
        }
        return s.substring(p, p + n);
    }

    private static int compare(String s, int p, String t, int q, Alphabet alpha) {
        int n = Math.min(s.length() - p, t.length() - q);
        for (int i = 0; i < n; i++) {
            int diff = alpha.toIndex(s.charAt(p + i)) - alpha.toIndex(t.charAt(q + i));
            if (diff != 0) return diff;
        }
        if (s.length() - p < t.length() - q) return -1;
        else if (s.length() - p > t.length() - q) return 1;
        else return 0;
    }

    public static String lcs(String s, String t, Alphabet alpha) {
        SuffixArray suffix1 = new SuffixArray(s);
        SuffixArray suffix2 = new SuffixArray(t);

        String lcs = "";
        int i = 0, j = 0;
        while (i < s.length() && j < t.length()) {
            int p = suffix1.index(i);
            int q = suffix2.index(j);
            String x = lcp(s, p, t, q, alpha);
            if (x.length() > lcs.length()) lcs = x;
            if (compare(s, p, t, q, alpha) < 0) i++;
            else j++;
        }
        return lcs;
    }
public static String normalizeForAlphabet(String s, Alphabet alphabet) {
    StringBuilder sb = new StringBuilder();
    for (char c : s.toCharArray()) {
        if (alphabet.contains(c)) {
            sb.append(c);
        }
    }
    return sb.toString(); 
}

    public static void main(String[] args) {
        Alphabet VIETNAMESE = new Alphabet(
            "aăâbcdđeêghiklmnoôơpqrstuưvxy" +
            "AĂÂBCDĐEÊGHIKLMNOÔƠPQRSTUƯVXY" +
            "áàảãạắằẳẵặấầẩẫậéèẻẽẹếềểễệ" +
            "óòỏõọốồổỗộớờởỡợúùủũụứừửữự" +
            "íìỉĩịýỳỷỹỵ" +
            "ÁÀẢÃẠẮẰẲẴẶẤẦẨẪẬÉÈẺẼẸẾỀỂỄỆ" +
            "ÓÒỎÕỌỐỒỔỖỘỚỜỞỠỢÚÙỦŨỤỨỪỬỮỰ" +
            "ÍÌỈĨỊÝỲỶỸỴ" +
            ".,!?;:\"'()-[]"    // dấu câu ASCII
+ "\n\r\t"            // nếu muốn giữ xuống dòng/tab
+ "\u00A0\u2018\u2019\u201C\u201D\u2013\u2014"  // NBSP & smart quotes/dashes
+ " "

        );
        

        String s = readDocx("docx1.docx");
        String t = readDocx("docx2.docx");
        
        s = normalizeForAlphabet(s, VIETNAMESE);
        t = normalizeForAlphabet(t, VIETNAMESE);
        
        // (tùy chọn) sanity check
        s = VIETNAMESE.toChars(VIETNAMESE.toIndices(s));
        t = VIETNAMESE.toChars(VIETNAMESE.toIndices(t));


        String result = LongestCommonSubstringVietnamese.lcs(s, t, VIETNAMESE);

        System.out.println("Longest common substring: " + result);
    }
}
