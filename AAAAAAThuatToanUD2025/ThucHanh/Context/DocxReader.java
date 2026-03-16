import java.io.File;
import java.io.FileInputStream;
import org.apache.poi.xwpf.usermodel.XWPFDocument;
import org.apache.poi.xwpf.usermodel.XWPFParagraph;

public class DocxReader {

    public static String readDocx(String filePath) {
        StringBuilder sb = new StringBuilder();
        try (FileInputStream fis = new FileInputStream(new File(filePath));
             XWPFDocument doc = new XWPFDocument(fis)) {

            for (XWPFParagraph para : doc.getParagraphs()) {
                sb.append(para.getText()).append(" ");
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
        return sb.toString().trim().replaceAll("\\s+", " ");
    }
    // Chuẩn hóa & lọc theo alphabet
static String normalizeForAlphabet(String s, Alphabet alpha) {
    String norm = s
        .replace('\u00A0', ' ')   // NBSP -> space
        .replace('\u2013', '-')   // – -> -
        .replace('\u2014', '-')   // — -> -
        .replace('\u2018', '\'')  // ‘ -> '
        .replace('\u2019', '\'')  // ’ -> '
        .replace('\u201C', '"')   // “ -> "
        .replace('\u201D', '"')   // ” -> "
        .replace('\t', ' ')
        .replace('\r', ' ')
        .replace('\n', ' ');

    StringBuilder out = new StringBuilder(norm.length());
    for (int i = 0; i < norm.length(); i++) {
        char c = norm.charAt(i);
        if (alpha.contains(c)) out.append(c); // giữ
        // else: bỏ qua hoặc out.append(' ') nếu muốn giữ vị trí
    }
    // gọn khoảng trắng
    return out.toString().replaceAll(" +", " ").trim();
}
}
