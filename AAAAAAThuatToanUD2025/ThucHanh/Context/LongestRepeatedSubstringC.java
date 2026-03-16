import java.io.*;
import java.nio.file.*;

public class LongestRepeatedSubstringC {

    public static String lrs(String text) {
        int n = text.length();
        SuffixArray sa = new SuffixArray(text);
        
        int maxLen = 0;
        int maxIndex = 0;

        for (int i = 1; i < n; i++) {
            int length = sa.lcp(i);
            
            // Lấy vị trí thực tế của 2 hậu tố đang so sánh trong văn bản gốc
            int pos1 = sa.index(i);
            int pos2 = sa.index(i - 1);
            
            // Tính khoảng cách giữa 2 lần xuất hiện
            int distance = Math.abs(pos1 - pos2);

            // ĐIỀU KIỆN MỚI: 
            // 1. Độ dài phải lớn hơn kỷ lục cũ
            // 2. Khoảng cách giữa 2 lần lặp phải >= độ dài chuỗi lặp
            //    (Nghĩa là đuôi của chuỗi trước không được chạm vào đầu chuỗi sau)
            if (length > maxLen && distance >= length) {
                maxLen = length;
                maxIndex = pos1;
            }
        }
        
        if (maxLen > 0) {
            return text.substring(maxIndex, maxIndex + maxLen).trim();
        }
        return "";
    }

    public static void main(String[] args) {
        try {
            if (args.length < 1) {
                System.out.println("Usage: java LongestRepeatedSubstringC <file>");
                return;
            }

            String content = new String(Files.readAllBytes(Paths.get(args[0])), "UTF-8");
            
            // Pre-processing
            String code = content.replaceAll("\r\n", "\n")
                                 .replaceAll("[ \t]+", " ")
                                 .replaceAll(" ;", ";")
                                 .replaceAll("; ", "; ");

            String repeated = lrs(code);

            if (repeated.isEmpty()) {
                System.out.println("Không tìm thấy đoạn code lặp (non-overlapping).");
            } else {
                System.out.println("=== KẾT QUẢ PHÂN TÍCH (NON-OVERLAPPING) ===");
                System.out.println("Độ dài đoạn lặp: " + repeated.length() + " ký tự");
                System.out.println("-----------------------------------");
                System.out.println(repeated);
                System.out.println("-----------------------------------");

                System.out.println("\n[Gợi ý Refactor]");
                System.out.println("private void extractedMethod() {");
                String[] lines = repeated.split("\n");
                for(String line : lines) {
                    if(!line.trim().isEmpty())
                        System.out.println("    " + line.trim()); 
                }
                System.out.println("}");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}