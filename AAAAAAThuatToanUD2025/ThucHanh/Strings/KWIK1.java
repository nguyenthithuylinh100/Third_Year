import java.io.*;
import org.apache.poi.xwpf.usermodel.*;

public class KWIK1 {
    private KWIK1() { }
    public static void main(String[] args) throws IOException {
        // --- Kiểm tra tham số ---
        if (args.length < 2) {
            return;
        }
        String docxFile = args[0];                 // file .docx
        int context = Integer.parseInt(args[1]);   // số ký tự ngữ cảnh
        String text = "";
        // --- Đọc nội dung từ file docx ---
        StringBuilder sb = new StringBuilder();
        try (FileInputStream fis = new FileInputStream(new File(docxFile));
             XWPFDocument doc = new XWPFDocument(fis)) {
            for (XWPFParagraph p : doc.getParagraphs()) {
                sb.append(p.getText()).append(" ");
            }
        }
        text = sb.toString().replaceAll("\\s+", " "); // gom khoảng trắng
        int n = text.length();

        // --- Tạo suffix array để tìm kiếm ---
        SuffixArray sa = new SuffixArray(text);

        // --- Đọc keyword từ test.txt ---
        try (BufferedReader br = new BufferedReader(new FileReader("test.txt"))) {
            String test;
            while ((test = br.readLine()) != null) {
                for (int i = sa.rank(test); i < n; i++) {
                    int from1 = sa.index(i);
                    int to1   = Math.min(n, from1 + test.length());
                    // Nếu không khớp từ khóa thì dừng
                    if (!test.equals(text.substring(from1, to1))) break;
                    // Lấy thêm ngữ cảnh trước/sau
                    int from2 = Math.max(0, sa.index(i) - context);
                    int to2   = Math.min(n, sa.index(i) + context + test.length());

                    // In ra kết quả
                    System.out.println(text.substring(from2, to2));
                }
                System.out.println(); // dòng trống ngăn cách
            } 
        } 
    } 
}